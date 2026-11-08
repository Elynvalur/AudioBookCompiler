import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
// Only for ReorderableListView; macos_ui has no reorderable list
import 'package:flutter/material.dart' show ReorderableListView, ThemeMode;
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

Future<void> main() async {
  await const MacosWindowUtilsConfig(
    toolbarStyle: NSWindowToolbarStyle.unified,
  ).apply();
  runApp(const AudioBookApp());
}

/// Mac list selection: click selects one, ⌘/Ctrl toggles, Shift selects the range from the anchor.
/// Compares by identity (XFile has no ==), so duplicates can be selected individually.
(Set<T>, T?) nextSelection<T>(
  List<T> items,
  Set<T> selected,
  T? anchor,
  int index, {
  bool shift = false,
  bool toggle = false,
}) {
  final item = items[index];
  final from = anchor == null ? -1 : items.indexOf(anchor);
  if (shift && from >= 0) {
    final range = items.sublist(min(from, index), max(from, index) + 1);
    return ({if (toggle) ...selected, ...range}, anchor);
  }
  if (toggle) {
    return (
      selected.contains(item)
          ? ({...selected}..remove(item))
          : {...selected, item},
      item,
    );
  }
  return ({item}, item);
}

/// Sorts like Finder: numbers by value, so "Track 2" comes before "Track 10".
int naturalCompare(String a, String b) {
  final re = RegExp(r'(\d+)|(\D+)');
  final x = re.allMatches(a.toLowerCase()).toList();
  final y = re.allMatches(b.toLowerCase()).toList();
  for (var i = 0; i < min(x.length, y.length); i++) {
    final p = x[i][0]!, q = y[i][0]!;
    final c = x[i][1] != null && y[i][1] != null
        ? BigInt.parse(p).compareTo(BigInt.parse(q))
        : p.compareTo(q);
    if (c != 0) return c;
  }
  return x.length.compareTo(y.length);
}

/// m:ss or h:mm:ss; "–" when unknown.
String formatDuration(Duration? d) {
  if (d == null) return '–';
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

class AudioBookApp extends StatelessWidget {
  const AudioBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MacosApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: MacosThemeData.light(),
      darkTheme: MacosThemeData.dark(),
      themeMode: ThemeMode.system,
      home: const FileListPage(),
    );
  }
}

class FileListPage extends StatefulWidget {
  const FileListPage({super.key});

  @override
  State<FileListPage> createState() => _FileListPageState();
}

class _FileListPageState extends State<FileListPage> {
  final List<XFile> _files = [];
  String? _coverPath;
  bool _coverDragging = false;
  bool _listDragging = false;
  // Custom chapter names; the file on disk is never renamed
  final Map<XFile, String> _titles = {};
  XFile? _editing;
  final _editController = TextEditingController();
  late final FocusNode _editFocus = FocusNode()
    ..addListener(() {
      // Clicking elsewhere commits the name, like in Finder
      if (!_editFocus.hasFocus) _commitRename();
    });

  final _contextMenu = ContextMenuController();

  // Audiobook metadata: 'title', 'author', 'narrator'
  final Map<String, String> _meta = {};
  String? _editingMeta;
  final _metaController = TextEditingController();
  late final FocusNode _metaFocus = FocusNode()
    ..addListener(() {
      if (!_metaFocus.hasFocus) _commitMeta();
    });

  bool get _isTextEditing => _editing != null || _editingMeta != null;

  void _startMetaEdit(String key) {
    _commitMeta();
    final text = _meta[key] ?? '';
    setState(() {
      _editingMeta = key;
      _metaController.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
  }

  void _commitMeta() {
    final key = _editingMeta;
    if (key == null) return;
    final text = _metaController.text.trim();
    setState(() {
      _editingMeta = null;
      if (text.isEmpty) {
        _meta.remove(key);
      } else {
        _meta[key] = text;
      }
    });
  }

  /// Duration and tags (lower-case keys) from one ffprobe call.
  Future<(Duration?, Map<String, String>)> _probe(String path) async {
    final r = await Process.run(_tool('ffprobe'), [
      '-v',
      'error',
      '-show_entries',
      'format=duration:format_tags',
      '-of',
      'json',
      path,
    ]);
    final format = (jsonDecode(r.stdout as String)['format'] ?? {}) as Map;
    final secs = double.tryParse('${format['duration']}');
    // mp3/ID3 sometimes reports upper-case keys
    final tags = {
      for (final e in ((format['tags'] ?? {}) as Map).entries)
        '${e.key}'.toLowerCase(): '${e.value}',
    };
    return (
      secs == null ? null : Duration(microseconds: (secs * 1e6).round()),
      tags,
    );
  }

  Future<void> _importMetadata(Set<XFile> targets) async {
    final ordered = _files.where(targets.contains).toList();
    if (ordered.isEmpty) return;
    try {
      final tagsList = [
        for (final (_, tags) in await Future.wait(
          ordered.map((f) => _probe(f.path)),
        ))
          tags,
      ];
      final first = tagsList.first;
      // shortcut: covers go to Application Support and are never cleaned up; fine until Finalize has its own storage
      final dir = Directory(
        '${Platform.environment['HOME']}/Library/Application Support/AudioBookCompiler/covers',
      )..createSync(recursive: true);
      final cover = '${dir.path}/${DateTime.now().microsecondsSinceEpoch}.jpg';
      final extracted = await Process.run(_tool('ffmpeg'), [
        '-v',
        'error',
        '-y',
        '-i',
        ordered.first.path,
        '-an',
        '-frames:v',
        '1',
        cover,
      ]);
      _pushUndo();
      setState(() {
        for (var i = 0; i < ordered.length; i++) {
          if (tagsList[i]['title'] case final t?) _titles[ordered[i]] = t;
        }
        // Audible and others store the narrator in the composer tag
        for (final (key, tag) in [
          ('title', 'album'),
          ('author', 'artist'),
          ('narrator', 'composer'),
        ]) {
          if (first[tag] case final v?) _meta[key] = v;
        }
        // Exit code != 0: the file has no embedded cover
        if (extracted.exitCode == 0) _coverPath = cover;
      });
    } catch (e) {
      if (!mounted) return;
      await _showAlert(
        AppLocalizations.of(context)!.importMetadataFailed,
        '${ordered.first.path}\n\n$e',
      );
    }
  }

  // Focus for list keyboard control (arrow keys, Ctrl+A)
  final _listFocus = FocusNode();
  // Row last moved to by click/arrow; Shift+arrow extends from _anchor
  XFile? _lead;
  // Set when the _lead row should be scrolled into view after the next frame
  ScrollPositionAlignmentPolicy? _revealPolicy;

  // Snapshots of the list before each change, for ⌘Z
  final List<(List<XFile>, Map<XFile, String>)> _undoStack = [];

  void _pushUndo() {
    _undoStack.add(([..._files], {..._titles}));
    if (_undoStack.length > 50) _undoStack.removeAt(0);
  }

  void _undo() {
    // ⌘Z arrives via the native menu; while renaming it belongs to the text field
    if (_isTextEditing) {
      final ctx = primaryFocus?.context;
      if (ctx != null) {
        Actions.maybeInvoke(
          ctx,
          const UndoTextIntent(SelectionChangedCause.keyboard),
        );
      }
      return;
    }
    if (_undoStack.isEmpty) return;
    final (files, titles) = _undoStack.removeLast();
    final current = _files.toSet();
    setState(() {
      _files
        ..clear()
        ..addAll(files);
      _undoStack.clear();
      _titles
        ..clear()
        ..addAll(titles);
      // Select the restored entries
      _selected = {
        for (final f in files)
          if (!current.contains(f)) f,
      };
    });
  }

  KeyEventResult _onListKey(KeyEvent event) {
    // While renaming, arrow keys belong to the text field
    if (_isTextEditing || event is KeyUpEvent || _files.isEmpty) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete) {
      if (_selected.isEmpty) return KeyEventResult.ignored;
      _removeFiles({..._selected});
      return KeyEventResult.handled;
    }
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    final lead = _lead == null ? -1 : _files.indexOf(_lead!);
    // Without a selection: ↓ selects the first row, ↑ the last
    final i = _selected.isEmpty || lead < 0
        ? (delta > 0 ? 0 : _files.length - 1)
        : (lead + delta).clamp(0, _files.length - 1);
    final (selected, anchor) = nextSelection(
      _files,
      _selected,
      _anchor,
      i,
      shift: HardwareKeyboard.instance.isShiftPressed,
    );
    setState(() {
      _selected = selected;
      _anchor = anchor;
      _lead = _files[i];
      _revealPolicy = delta > 0
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart;
    });
    // If the row is outside the built area, don't scroll unexpectedly later
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealPolicy = null);
    return KeyEventResult.handled;
  }

  /// Chapter name: custom name, else title tag, else file name without extension.
  String _titleOf(XFile f) {
    if (_titles[f] case final title?) return title;
    if (_tagTitles[f.path] case final title?) return title;
    final dot = f.name.lastIndexOf('.');
    return dot > 0 ? f.name.substring(0, dot) : f.name;
  }

  void _removeFiles(Set<XFile> targets) {
    _pushUndo();
    setState(() {
      _files.removeWhere(targets.contains);
      _selected.removeAll(targets);
      _titles.removeWhere((f, _) => targets.contains(f));
    });
  }

  void _showContextMenu(int i, Offset position) {
    final f = _files[i];
    // Like Finder: right-clicking outside the selection selects only this row
    if (!_selected.contains(f)) {
      setState(() {
        _selected = {f};
        _anchor = f;
        _lead = f;
      });
    }
    final targets = {..._selected};
    final l10n = AppLocalizations.of(context)!;
    Widget item(String text, VoidCallback onPressed) =>
        CupertinoDesktopTextSelectionToolbarButton.text(
          text: text,
          onPressed: () {
            _contextMenu.remove();
            onPressed();
          },
        );
    _contextMenu.show(
      context: context,
      contextMenuBuilder: (_) => TapRegion(
        onTapOutside: (_) => _contextMenu.remove(),
        child: CupertinoDesktopTextSelectionToolbar(
          anchor: position,
          children: [
            _playing && identical(f, _current)
                ? item(l10n.pause, _player.pause)
                : item(l10n.play, () => _play(f)),
            if (targets.length == 1) item(l10n.rename, () => _startRename(f)),
            item(l10n.importMetadata, () => _importMetadata(targets)),
            item(
              l10n.showInFinder,
              () => Process.run('open', ['-R', ...targets.map((t) => t.path)]),
            ),
            item(
              targets.length == 1
                  ? l10n.remove
                  : l10n.removeCount(targets.length),
              () => _removeFiles(targets),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _contextMenu.remove();
    _listFocus.dispose();
    _player.dispose();
    _metaController.dispose();
    _metaFocus.dispose();
    _editController.dispose();
    _editFocus.dispose();
    super.dispose();
  }

  void _startRename(XFile f) {
    _commitRename();
    final text = _titleOf(f);
    setState(() {
      _editing = f;
      _editController.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
  }

  KeyEventResult _onRenameKey(KeyEvent event, int i) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      // Esc cancels: clear _editing first so the focus loss doesn't commit
      setState(() => _editing = null);
      _listFocus.requestFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      // Tab: next chapter, Shift+Tab: previous; at the ends the field stays open
      final next = HardwareKeyboard.instance.isShiftPressed ? i - 1 : i + 1;
      if (next >= 0 && next < _files.length) _startRename(_files[next]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _commitRename() {
    final f = _editing;
    if (f == null) return;
    final name = _editController.text.trim();
    final old = _titles.remove(f);
    // An empty name resets to the file name
    final title = name.isNotEmpty && name != _titleOf(f) ? name : null;
    if (old != null) _titles[f] = old;
    // Only real changes, so tabbing through doesn't fill the history
    if (title != old) _pushUndo();
    setState(() {
      _editing = null;
      if (title == null) {
        _titles.remove(f);
      } else {
        _titles[f] = title;
      }
    });
  }

  final _player = AudioPlayer();
  bool _playing = false;
  XFile? _current;
  // For double-click detection without onDoubleTap delaying single clicks
  (XFile, DateTime)? _lastTap;

  Future<void> _play(XFile f) async {
    setState(() {
      _current = f;
      _selected = {f};
      _anchor = f;
      _lead = f;
    });
    try {
      await _player.setFilePath(f.path);
      _player.play();
    } catch (e) {
      if (!mounted) return;
      await _showAlert(
        AppLocalizations.of(context)!.playFailed,
        '${f.path}\n\n$e',
      );
    }
  }

  void _togglePlay() {
    if (_player.playing) {
      _player.pause();
      return;
    }
    if (_files.isEmpty) return;
    final target = _files.firstWhere(
      _selected.contains,
      orElse: () => _files.first,
    );
    if (identical(target, _current)) {
      _player.play();
    } else {
      _play(target);
    }
  }

  void _skip(int delta) {
    final i = _current == null ? -1 : _files.indexOf(_current!);
    final next = i + delta;
    if (i >= 0 && next >= 0 && next < _files.length) {
      _play(_files[next]);
    } else if (delta > 0) {
      _player.stop();
    }
  }

  Set<XFile> _selected = {};
  XFile? _anchor;
  String? _projectPath;
  late String _savedJson = _projectJson();
  List<String> _recent = [];

  static const _projectType = XTypeGroup(
    label: 'AudioBook Project',
    extensions: ['abproj'],
  );
  static const _recentKey = 'recentProjects';

  @override
  void initState() {
    super.initState();
    _player.playingStream.listen((p) => setState(() => _playing = p));
    // Continuous playback: move on to the next chapter at the end
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _skip(1);
    });
    SharedPreferences.getInstance().then(
      (prefs) =>
          setState(() => _recent = prefs.getStringList(_recentKey) ?? []),
    );
  }

  String _projectJson() => jsonEncode({
    'files': [for (final f in _files) f.path],
    'titles': [for (final f in _files) _titles[f]],
    'cover': _coverPath,
    for (final key in ['title', 'author', 'narrator']) key: _meta[key],
  });

  Future<void> _rememberRecent(String path) async {
    setState(
      () => _recent = [
        path,
        ..._recent.where((p) => p != path),
      ].take(10).toList(),
    );
    await (await SharedPreferences.getInstance()).setStringList(
      _recentKey,
      _recent,
    );
  }

  Future<void> _clearRecent() async {
    setState(() => _recent = []);
    await (await SharedPreferences.getInstance()).remove(_recentKey);
  }

  Future<bool?> _showAlert(String title, String message, {String? confirm}) {
    final l10n = AppLocalizations.of(context)!;
    return showMacosAlertDialog<bool>(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: const MacosIcon(CupertinoIcons.music_albums, size: 56),
        title: Text(title),
        message: Text(message, textAlign: TextAlign.center),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirm ?? l10n.ok),
        ),
        secondaryButton: confirm == null
            ? null
            : PushButton(
                controlSize: ControlSize.large,
                secondary: true,
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
      ),
    );
  }

  /// true if nothing is unsaved or the user confirms discarding.
  Future<bool> _confirmDiscard() async {
    if (_projectJson() == _savedJson) return true;
    final l10n = AppLocalizations.of(context)!;
    return await _showAlert(
          l10n.unsavedTitle,
          l10n.unsavedMessage,
          confirm: l10n.discard,
        ) ??
        false;
  }

  Future<void> _newProject() async {
    if (!await _confirmDiscard()) return;
    setState(() {
      _files.clear();
      _titles.clear();
      _undoStack.clear();
      _selected = {};
      _anchor = null;
      _lead = null;
      _current = null;
      _player.stop();
      _current = null;
      _player.stop();
      _coverPath = null;
      _meta.clear();
      _projectPath = null;
      _savedJson = _projectJson();
    });
  }

  Future<void> _openProject([String? path]) async {
    if (!await _confirmDiscard()) return;
    path ??= (await openFile(acceptedTypeGroups: [_projectType]))?.path;
    if (path == null) return;
    try {
      final data =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      setState(() {
        final files = [
          for (final f in data['files'] as List) XFile(f as String),
        ];
        // 'titles' is optional; older project files don't have it
        final titles = data['titles'] as List? ?? const [];
        _files
          ..clear()
          ..addAll(files);
        _titles
          ..clear()
          ..addAll({
            for (var i = 0; i < files.length && i < titles.length; i++)
              if (titles[i] != null) files[i]: titles[i] as String,
          });
        _coverPath = data['cover'] as String?;
        _meta
          ..clear()
          ..addAll({
            for (final key in ['title', 'author', 'narrator'])
              if (data[key] case final String v) key: v,
          });
        _projectPath = path;
        _savedJson = _projectJson();
        _selected = {};
        _anchor = null;
        _lead = null;
      });
      _probeDurations();
      await _rememberRecent(path);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      await _showAlert(l10n.openFailed, '$path\n\n$e');
    }
  }

  Future<void> _saveProject({bool saveAs = false}) async {
    var path = _projectPath;
    if (saveAs || path == null) {
      path = (await getSaveLocation(
        acceptedTypeGroups: [_projectType],
        suggestedName: '${AppLocalizations.of(context)!.untitled}.abproj',
      ))?.path;
      if (path == null) return;
      if (!path.endsWith('.abproj')) path += '.abproj';
    }
    final json = _projectJson();
    try {
      await File(path).writeAsString(json);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      await _showAlert(l10n.saveFailed, '$path\n\n$e');
      return;
    }
    setState(() {
      _projectPath = path;
      _savedJson = json;
    });
    await _rememberRecent(path);
  }

  // Share of the window height for the bottom overview section
  double _split = 1 / 3;
  static const _overviewMin = 160.0, _overviewMax = 320.0;

  static const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  static const _audioTypes = XTypeGroup(
    label: 'Audio',
    extensions: ['mp3', 'm4a', 'm4b', 'aac', 'wav', 'flac', 'ogg'],
  );

  void _selectAll() {
    // ⌘A arrives via the native menu, even while a name is being edited
    if (_isTextEditing) {
      _editController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editController.text.length,
      );
      return;
    }
    setState(() {
      _selected = {..._files};
      _anchor = _files.isEmpty ? null : _files.first;
    });
  }

  bool _isAudio(String path) {
    final name = path.split('/').last;
    // "._" files are macOS metadata on foreign drives, not audio files
    return !name.startsWith('.') &&
        _audioTypes.extensions!.contains(name.split('.').last.toLowerCase());
  }

  /// Audio files from files and folders (recursive, folder contents sorted naturally).
  Future<List<XFile>> _collectAudio(Iterable<String> paths) async {
    final result = <XFile>[];
    for (final path in paths) {
      if (await FileSystemEntity.isDirectory(path)) {
        final files = await Directory(path)
            .list(recursive: true, followLinks: false)
            // shortcut: unreadable subfolders are skipped silently; report them if users miss files
            .handleError((_) {})
            .where((e) => e is File && _isAudio(e.path))
            .map((e) => e.path)
            .toList();
        files.sort(naturalCompare);
        result.addAll(files.map(XFile.new));
      } else if (_isAudio(path)) {
        result.add(XFile(path));
      }
    }
    return result;
  }

  Future<void> _addFolder() async {
    final dir = await getDirectoryPath();
    if (dir == null) return;
    final found = await _collectAudio([dir]);
    _appendFiles(found);
  }

  // shortcut: uses Homebrew's ffmpeg/ffprobe; bundle ffmpeg before distributing the app
  static String _tool(String name) => [
    '/opt/homebrew/bin/$name',
    '/usr/local/bin/$name',
  ].firstWhere((p) => File(p).existsSync(), orElse: () => name);

  // Duration per path; missing key = not probed yet, null = unreadable
  final Map<String, Duration?> _durations = {};
  // Title tag per path; default chapter name when there is no custom one
  final Map<String, String> _tagTitles = {};
  final Set<String> _probing = {};

  /// Running total per row; null once any earlier duration is unknown.
  List<Duration?> get _cumulative {
    Duration? sum = Duration.zero;
    final result = <Duration?>[];
    for (final f in _files) {
      final d = _durations[f.path];
      sum = sum == null || d == null ? null : sum + d;
      result.add(sum);
    }
    return result;
  }

  Future<void> _probeDurations() async {
    final todo = {
      for (final f in _files) f.path,
    }.difference({..._durations.keys, ..._probing}).toList();
    _probing.addAll(todo);
    // In batches of eight, so large folders don't start hundreds of processes at once
    for (var i = 0; i < todo.length; i += 8) {
      await Future.wait(
        todo.skip(i).take(8).map((path) async {
          Duration? d;
          String? title;
          try {
            final (duration, tags) = await _probe(path);
            d = duration;
            title = tags['title'];
          } catch (_) {
            // ffprobe missing or unreadable file: duration and tag title stay unknown
          }
          _probing.remove(path);
          if (!mounted) return;
          setState(() {
            _durations[path] = d;
            if (title != null && title.isNotEmpty) _tagTitles[path] = title;
          });
        }),
      );
    }
  }

  void _appendFiles(Iterable<XFile> files) {
    if (files.isEmpty) return;
    _pushUndo();
    setState(() => _files.addAll(files));
    _probeDurations();
  }

  Future<void> _addFiles() async {
    final picked = await openFiles(acceptedTypeGroups: [_audioTypes]);
    if (picked.isEmpty) return;
    _appendFiles(picked);
  }

  Set<String> get _duplicatePaths {
    final seen = <String>{};
    return {
      for (final f in _files)
        if (!seen.add(f.path)) f.path,
    };
  }

  /// Main window: native menu bar, toolbar, and the vertical layout of all sections.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: l10n.appTitle,
          menus: const [
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.about),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.quit),
          ],
        ),
        PlatformMenu(
          label: l10n.fileMenu,
          menus: [
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: l10n.newProjectMenu,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyN,
                    meta: true,
                  ),
                  onSelected: _newProject,
                ),
                PlatformMenuItem(
                  label: l10n.openProjectMenu,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyO,
                    meta: true,
                  ),
                  onSelected: _openProject,
                ),
                PlatformMenu(
                  label: l10n.recentMenu,
                  menus: [
                    if (_recent.isNotEmpty)
                      PlatformMenuItemGroup(
                        members: [
                          for (final p in _recent)
                            PlatformMenuItem(
                              label: p.split('/').last,
                              onSelected: () => _openProject(p),
                            ),
                        ],
                      ),
                    PlatformMenuItem(
                      label: l10n.clearRecentMenu,
                      onSelected: _recent.isEmpty ? null : _clearRecent,
                    ),
                  ],
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: l10n.saveMenu,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: true,
                  ),
                  onSelected: _saveProject,
                ),
                PlatformMenuItem(
                  label: l10n.saveAsMenu,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: true,
                    shift: true,
                  ),
                  onSelected: () => _saveProject(saveAs: true),
                ),
              ],
            ),
            PlatformMenuItem(
              label: l10n.addFilesMenu,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyO,
                meta: true,
                shift: true,
              ),
              onSelected: _addFiles,
            ),
            PlatformMenuItem(
              label: l10n.addFolderMenu,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyO,
                meta: true,
                alt: true,
              ),
              onSelected: _addFolder,
            ),
          ],
        ),
        PlatformMenu(
          label: l10n.editMenu,
          menus: [
            PlatformMenuItem(
              label: l10n.undoMenu,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyZ,
                meta: true,
              ),
              onSelected: _undo,
            ),
            PlatformMenuItem(
              label: l10n.selectAllMenu,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyA,
                meta: true,
              ),
              onSelected: _selectAll,
            ),
          ],
        ),
      ],
      // Ctrl+A in addition to ⌘A; a menu item can only have one shortcut
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyA, control: true):
              _selectAll,
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
        },
        child: Focus(
          focusNode: _listFocus,
          autofocus: true,
          onKeyEvent: (_, event) => _onListKey(event),
          child: MacosWindow(
            child: MacosScaffold(
              toolBar: ToolBar(
                title: Text(_projectPath?.split('/').last ?? l10n.appTitle),
                actions: [
                  ToolBarIconButton(
                    label: l10n.addFiles,
                    icon: const MacosIcon(CupertinoIcons.add),
                    onPressed: _addFiles,
                    showLabel: false,
                    tooltipMessage: l10n.addFiles,
                  ),
                  ToolBarIconButton(
                    label: l10n.addFolder,
                    icon: const MacosIcon(CupertinoIcons.folder_badge_plus),
                    onPressed: _addFolder,
                    showLabel: false,
                    tooltipMessage: l10n.addFolder,
                  ),
                ],
              ),
              children: [
                ContentArea(
                  builder: (context, scrollController) => LayoutBuilder(
                    builder: (context, constraints) => Column(
                      children: [
                        // Chapter list (top, accepts dropped files/folders)
                        Expanded(
                          child: DropTarget(
                            onDragEntered: (_) =>
                                setState(() => _listDragging = true),
                            onDragExited: (_) =>
                                setState(() => _listDragging = false),
                            onDragDone: (details) async {
                              setState(() => _listDragging = false);
                              final found = await _collectAudio(
                                details.files.map((f) => f.path),
                              );
                              _appendFiles(found);
                            },
                            child: Container(
                              color: _listDragging
                                  ? MacosTheme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.1)
                                  : null,
                              child: _buildList(scrollController),
                            ),
                          ),
                        ),
                        // Divider (draggable)
                        _buildSplitHandle(constraints.maxHeight),
                        // Overview (bottom, resizable)
                        SizedBox(
                          // Min keeps cover and info rows readable; max stops the cover from growing huge
                          height: (constraints.maxHeight * _split).clamp(
                            _overviewMin,
                            _overviewMax,
                          ),
                          child: _buildOverview(),
                        ),
                        Container(
                          height: 1,
                          color: MacosTheme.of(context).dividerColor,
                        ),
                        // Player bar (fixed height)
                        _buildPlayerBar(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Section: fixed player bar at the very bottom (skip, play/pause, Finalize).
  Widget _buildPlayerBar() {
    final l10n = AppLocalizations.of(context)!;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        MacosIconButton(
          icon: MacosIcon(icon, size: 22),
          semanticLabel: label,
          onPressed: onPressed,
        );

    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              button(
                CupertinoIcons.backward_fill,
                l10n.skipBack,
                () => _skip(-1),
              ),
              const SizedBox(width: 16),
              _playing
                  ? button(CupertinoIcons.pause_fill, l10n.pause, _togglePlay)
                  : button(CupertinoIcons.play_fill, l10n.play, _togglePlay),
              const SizedBox(width: 16),
              button(
                CupertinoIcons.forward_fill,
                l10n.skipForward,
                () => _skip(1),
              ),
            ],
          ),
          Positioned(
            right: 16,
            child: PushButton(
              controlSize: ControlSize.large,
              // shortcut: no function yet; will open a separate window later
              onPressed: () {},
              child: Text(l10n.finalize),
            ),
          ),
        ],
      ),
    );
  }

  /// Section: draggable divider between the chapter list and the overview.
  Widget _buildSplitHandle(double totalHeight) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeRow,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) => setState(
          // Stop at the max height so dragging back has no dead zone
          () => _split = (_split - d.delta.dy / totalHeight).clamp(
            0.15,
            min(0.7, _overviewMax / totalHeight),
          ),
        ),
        child: SizedBox(
          height: 7,
          child: Center(
            child: Container(
              height: 1,
              color: MacosTheme.of(context).dividerColor,
            ),
          ),
        ),
      ),
    );
  }

  /// Section: bottom overview with cover and audiobook info (title, author, narrator, chapters, duration).
  Widget _buildOverview() {
    final l10n = AppLocalizations.of(context)!;
    final typography = MacosTheme.of(context).typography;
    final gray = typography.body.copyWith(color: MacosColors.systemGrayColor);
    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: gray)),
          Expanded(child: value),
        ],
      ),
    );
    Widget text(String value) => Text(value, style: typography.body);
    Widget metaField(String key, String label) => _editingMeta == key
        ? Focus(
            onKeyEvent: (_, event) {
              if (event is! KeyDownEvent ||
                  event.logicalKey != LogicalKeyboardKey.escape) {
                return KeyEventResult.ignored;
              }
              // Esc cancels: close the field first so the focus loss doesn't commit
              setState(() => _editingMeta = null);
              _listFocus.requestFocus();
              return KeyEventResult.handled;
            },
            child: MacosTextField(
              controller: _metaController,
              focusNode: _metaFocus,
              autofocus: true,
              placeholder: label,
              onSubmitted: (_) {
                _commitMeta();
                _listFocus.requestFocus();
              },
            ),
          )
        : GestureDetector(
            onTap: () => _startMetaEdit(key),
            child: MouseRegion(
              cursor: SystemMouseCursors.text,
              child: text(_meta[key] ?? '—'),
            ),
          );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Spacer(),
          AspectRatio(aspectRatio: 1, child: _buildCover()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      row(
                        l10n.overviewTitle,
                        metaField('title', l10n.overviewTitle),
                      ),
                      row(
                        l10n.overviewAuthor,
                        metaField('author', l10n.overviewAuthor),
                      ),
                      row(
                        l10n.overviewNarrator,
                        metaField('narrator', l10n.overviewNarrator),
                      ),
                      row(l10n.overviewChapters, text('${_files.length}')),
                      row(
                        l10n.overviewDuration,
                        text(
                          _files.isEmpty
                              ? '—'
                              : formatDuration(_cumulative.last),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Section: cover preview inside the overview; accepts dropped images.
  Widget _buildCover() {
    final l10n = AppLocalizations.of(context)!;
    final theme = MacosTheme.of(context);
    return DropTarget(
      onDragEntered: (_) => setState(() => _coverDragging = true),
      onDragExited: (_) => setState(() => _coverDragging = false),
      onDragDone: (details) {
        final images = details.files.where(
          (f) =>
              _imageExtensions.contains(f.name.split('.').last.toLowerCase()),
        );
        setState(() {
          _coverDragging = false;
          if (images.isNotEmpty) _coverPath = images.first.path;
        });
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: _coverDragging
              ? theme.primaryColor.withValues(alpha: 0.15)
              : MacosColors.systemGrayColor.withValues(alpha: 0.1),
          border: Border.all(
            color: _coverDragging ? theme.primaryColor : theme.dividerColor,
          ),
        ),
        child: _coverPath != null
            ? Image.file(File(_coverPath!), fit: BoxFit.cover)
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    l10n.coverDropHint,
                    textAlign: TextAlign.center,
                    style: theme.typography.subheadline.copyWith(
                      color: MacosColors.systemGrayColor,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  /// Section: chapter list (selection, rename, context menu, reorder).
  Widget _buildList(ScrollController scrollController) {
    final l10n = AppLocalizations.of(context)!;
    final typography = MacosTheme.of(context).typography;
    final duplicates = _duplicatePaths;
    final cumulative = _cumulative;
    final tabular = [const FontFeature.tabularFigures()];
    return _files.isEmpty
        ? Center(
            child: Text(
              l10n.emptyHint,
              style: typography.body.copyWith(
                color: MacosColors.systemGrayColor,
              ),
            ),
          )
        : ReorderableListView.builder(
            scrollController: scrollController,
            itemCount: _files.length,
            onReorderItem: (oldIndex, newIndex) {
              _pushUndo();
              setState(
                () => _files.insert(newIndex, _files.removeAt(oldIndex)),
              );
            },
            itemBuilder: (context, i) {
              final isDuplicate = duplicates.contains(_files[i].path);
              return GestureDetector(
                // ObjectKey instead of path: the same file may appear more than once
                key: ObjectKey(_files[i]),
                onLongPress: () => _startRename(_files[i]),
                onSecondaryTapDown: (d) =>
                    _showContextMenu(i, d.globalPosition),
                onTap: () {
                  final f = _files[i];
                  final now = DateTime.now();
                  final last = _lastTap;
                  _lastTap = (f, now);
                  if (last != null &&
                      identical(last.$1, f) &&
                      now.difference(last.$2) < kDoubleTapTimeout) {
                    _lastTap = null;
                    _play(f);
                    return;
                  }
                  final keys = HardwareKeyboard.instance;
                  final (selected, anchor) = nextSelection(
                    _files,
                    _selected,
                    _anchor,
                    i,
                    shift: keys.isShiftPressed,
                    toggle: keys.isMetaPressed || keys.isControlPressed,
                  );
                  setState(() {
                    _selected = selected;
                    _anchor = anchor;
                    _lead = _files[i];
                  });
                  _listFocus.requestFocus();
                },
                child: Builder(
                  builder: (rowContext) {
                    if (_revealPolicy != null && identical(_files[i], _lead)) {
                      final policy = _revealPolicy!;
                      _revealPolicy = null;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (rowContext.mounted) {
                          Scrollable.ensureVisible(
                            rowContext,
                            duration: const Duration(milliseconds: 100),
                            alignmentPolicy: policy,
                          );
                        }
                      });
                    }
                    return Container(
                      color: _selected.contains(_files[i])
                          ? MacosTheme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.3)
                          : isDuplicate
                          ? MacosColors.systemRedColor.withValues(alpha: 0.15)
                          : null,
                      // Room on the right for the ReorderableListView drag handle
                      padding: const EdgeInsets.fromLTRB(12, 6, 40, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: MacosListTile(
                              leading: SizedBox(
                                width: 24,
                                child: Text('${i + 1}', style: typography.body),
                              ),
                              title: _editing == _files[i]
                                  ? Focus(
                                      onKeyEvent: (_, event) =>
                                          _onRenameKey(event, i),
                                      child: MacosTextField(
                                        controller: _editController,
                                        focusNode: _editFocus,
                                        autofocus: true,
                                        onSubmitted: (_) {
                                          _commitRename();
                                          _listFocus.requestFocus();
                                        },
                                      ),
                                    )
                                  : Text(
                                      _titleOf(_files[i]),
                                      style: typography.headline,
                                    ),
                              subtitle: Text(
                                _files[i].path,
                                style: typography.subheadline.copyWith(
                                  color: MacosColors.systemGrayColor,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 72,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatDuration(_durations[_files[i].path]),
                                  style: typography.body.copyWith(
                                    fontFeatures: tabular,
                                  ),
                                ),
                                Text(
                                  formatDuration(cumulative[i]),
                                  style: typography.subheadline.copyWith(
                                    color: MacosColors.systemGrayColor,
                                    fontFeatures: tabular,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          MacosIconButton(
                            icon: const MacosIcon(CupertinoIcons.minus_circle),
                            semanticLabel: l10n.remove,
                            onPressed: () => _removeFiles({_files[i]}),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
  }
}
