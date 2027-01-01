import 'dart:io';

import 'package:audio_book_compiler/chapter_entry.dart';
import 'package:audio_book_compiler/sidebar.dart';
import 'package:audio_book_compiler/theme/app_text_styles.dart';
import 'package:desktop_drop/desktop_drop.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';

import 'models/cover.dart';
import 'utils.dart';
import 'models/chapter.dart';

import 'l10n/app_localizations.dart';

class FileListAlternativePage extends StatefulWidget {
  const FileListAlternativePage({super.key});

  @override
  State<StatefulWidget> createState() => _FileListAlternativePageState();
}

class _FileListAlternativePageState extends State<FileListAlternativePage> {
  final Set<Chapter> _selected = {};
  final ScrollController _scChapters = ScrollController();

  final ValueNotifier<Cover?> _cover = ValueNotifier(null);
  final FocusNode _listFocus = FocusNode();

  List<Chapter> _chapterFiles = [];
  Iterable<Chapter> _duplicates = [];
  bool _draggingChapterListArea = false;
  bool _loadingChapters = false;
  Chapter? _editingChapter;

  @override
  void dispose() {
    _cover.dispose();
    _listFocus.dispose();
    super.dispose();
  }

  // Set<String> get _chapterAlbums => _chapterFiles
  //     .map((c) => c.album)
  //     .whereType<String>()
  //     .where((t) => t.isNotEmpty)
  //     .toSet();

  Future<void> _loadCoverFromChapterMetaData(Chapter chapter) async {
    _cover.value = await Cover.fromMetaData(chapter);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MacosWindow(
      child: MacosScaffold(
        toolBar: ToolBar(
          actions: [
            ToolBarIconButton(
              label: "Add",
              tooltipMessage: l10n.addFilesMenu,
              icon: const MacosIcon(CupertinoIcons.add_circled),
              onPressed: () => debugPrint("Add..."),
              showLabel: false,
            ),
          ],
        ),
        children: [
          ResizablePane.noScrollBar(
            minSize: 200,
            resizableSide: ResizableSide.right,
            startSize: 250,
            maxSize: 350,
            child: SidebarArea(coverValueNotifier: _cover),
          ),
          ContentArea(
            builder: (_, scrollController) {
              return Column(
                children: [
                  Expanded(child: _buildAudioListArea()),
                  _buildBottomBar(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // One stable key per chapter, so its widget can be located (and measured) in the list
  final Expando<GlobalKey> _entryKeys = Expando();
  GlobalKey _keyFor(Chapter c) => _entryKeys[c] ??= GlobalKey();

  /// Scrolls just far enough to make [c] visible (no-op if it already is).
  Future<void> _scrollToChapter(Chapter c) async {
    if (!_scChapters.hasClients) return;
    final key = _keyFor(c);

    // The list only builds visible entries. If [c] is far away it has no
    // widget yet, so jump close to it (using a measured entry height) first.
    if (key.currentContext == null) {
      final built = _chapterFiles
          .map((e) => _keyFor(e).currentContext)
          .nonNulls
          .firstOrNull;
      final height = built?.size?.height ?? 45;
      final pos = _scChapters.position;
      _scChapters.jumpTo(
        (_chapterFiles.indexOf(c) * height).clamp(
          pos.minScrollExtent,
          pos.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }

    // Each call only scrolls in its own direction (down / up), so together
    // they move the minimum amount and respect the scroll extents.
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      final ctx = key.currentContext;
      if (ctx == null || !ctx.mounted) return;
      await Scrollable.ensureVisible(
        ctx,
        alignmentPolicy: policy,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _buildBottomBar() {
    final l10n = AppLocalizations.of(context)!;
    final dividerColor = MacosTheme.of(context).dividerColor;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        border: BoxBorder.fromLTRB(top: BorderSide(color: dividerColor)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MacosIconButton(
                icon: MacosIcon(CupertinoIcons.backward_fill, size: 22),
                semanticLabel: l10n.skipBack,
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              MacosIconButton(
                icon: MacosIcon(CupertinoIcons.play_fill, size: 22),
                semanticLabel: l10n.play,
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              MacosIconButton(
                icon: MacosIcon(CupertinoIcons.forward_fill, size: 22),
                semanticLabel: l10n.skipForward,
                onPressed: () {},
              ),
            ],
          ),
          Positioned(
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                PushButton(
                  controlSize: ControlSize.large,
                  child: Text('Compile'),
                  onPressed: () => Navigator.pop(context),
                ),
                PushButton(
                  controlSize: ControlSize.large,
                  child: Text('Test'),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Set<String> _evalDuplicateFiles(List<Chapter> chapters) {
    final Set<String> processedFilePaths = {};
    final Set<String> duplicatePaths = {};

    for (final e in chapters) {
      // debugPrint('Processing Chapter ${e.tracknumber}...');
      if (processedFilePaths.contains(e.file.path)) {
        // debugPrint('Duplicate found! ${e.tracknumber}');
        duplicatePaths.add(e.file.path);
      }
      processedFilePaths.add(e.file.path);
    }

    return duplicatePaths;
  }

  Future<List<Chapter>> _loadChapters(
    Iterable<FileSystemEntity> files, {
    required bool recursive,
  }) async {
    final List<Chapter> validFiles = [];

    for (final file in files) {
      if (await FileSystemEntity.isFile(file.path)) {
        if (hasExtension(file.path, audioBookFileTypes)) {
          validFiles.add(await Chapter.fromFile(file.path));
        }
      } else if (recursive && await FileSystemEntity.isDirectory(file.path)) {
        final dirFiles = await Directory(file.path).list().toList();
        validFiles.addAll(await _loadChapters(dirFiles, recursive: false));
      }
    }

    return validFiles;
  }

  Widget _buildAudioListArea() {
    final l10n = AppLocalizations.of(context)!;
    Set<String> duplicatePaths = _evalDuplicateFiles(_chapterFiles);

    return DropTarget(
      onDragEntered: (details) => {
        setState(() {
          _draggingChapterListArea = true;
        }),
      },
      onDragExited: (details) => {
        setState(() {
          _draggingChapterListArea = false;
        }),
      },
      onDragDone: (details) async {
        final files = details.files.map((e) => File(e.path));

        final bool sort = _chapterFiles.isEmpty ? true : false;
        try {
          _loadingChapters = true;
          _chapterFiles.addAll(await _loadChapters(files, recursive: true));
        } finally {
          _loadingChapters = false;
        }

        setState(() {
          _duplicates = _chapterFiles.where(
            (e) => duplicatePaths.contains(e.file.path),
          );

          if (sort) {
            _chapterFiles = sortChapterList(
              sortOrder: ChapterListSort.byTrackNumber,
            );
          }
        });
      },
      child: _chapterFiles.isEmpty
          ? Center(
              child: _draggingChapterListArea
                  ? Text('Drag Chapter Files here')
                  : _loadingChapters
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 10,
                      children: [ProgressCircle(),
                       Text('Reading Files...',style: AppTextStyles.secondaryText(context))],
                    )
                  : Text(l10n.emptyHint),
            )
          : CallbackShortcuts(
              bindings: {
                // Select all entries
                const SingleActivator(
                  LogicalKeyboardKey.keyA,
                  meta: true,
                ): () => setState(() {
                  if (_editingChapter == null) {
                    _selected.clear();
                    _selected.addAll(_chapterFiles);
                  }
                }),
                // Deselect all entries
                const SingleActivator(
                  LogicalKeyboardKey.keyA,
                  meta: true,
                  shift: true,
                ): () {
                  if (_editingChapter == null) {
                    setState(() => _selected.clear());
                  }
                },
                // Rename selected entrie
                if (_editingChapter == null)
                  const SingleActivator(LogicalKeyboardKey.enter): () async {
                    if (_selected.isNotEmpty) {
                      await _scrollToChapter(_selected.first);

                      setState(() {
                        _editingChapter = _selected.first;
                      });
                    }
                  },
              },
              child: Focus(
                focusNode: _listFocus,
                autofocus: true,
                child: ReorderableListView(
                  // controller: scrollController,
                  scrollController: _scChapters,
                  onReorderItem: (oldIndex, newIndex) {
                    final movedChapter = _chapterFiles[oldIndex];

                    setState(() {
                      _chapterFiles.removeAt(oldIndex);
                      _chapterFiles.insert(newIndex, movedChapter);
                    });
                  },
                  buildDefaultDragHandles: true,
                  // Default adds a Material with elevation (shadow) while dragging; on desktop that flashes on every click
                  proxyDecorator: (child, index, animation) =>
                      Material(type: MaterialType.transparency, child: child),

                  padding: EdgeInsets.all(4),
                  children: _chapterFiles.indexed
                      .map(
                        (e) => GestureDetector(
                          key: ObjectKey(e.$2),
                          onTap: () {
                            final keys = HardwareKeyboard.instance;

                            _listFocus.requestFocus();

                            if (!keys.isMetaPressed) {
                              _selected.clear();
                            }
                            setState(() {
                              if (_selected.contains(e.$2)) {
                                _selected.remove(e.$2);
                              } else {
                                _selected.add(e.$2);
                              }

                              _editingChapter = null;
                            });
                          },

                          onLongPress: () {
                            _listFocus.requestFocus();
                            setState(() {
                              _selected.clear();
                              _selected.add(e.$2);
                              _editingChapter = e.$2;
                            });
                          },
                          child: ChapterEntry(
                            key: _keyFor(e.$2),
                            chapter: e.$2,
                            isFirst: e.$1 == 0,
                            isLast: e.$1 == _chapterFiles.length - 1,
                            highlighted: _selected.contains(e.$2),
                            editMode: identical(_editingChapter, e.$2),
                            isDuplicate: _duplicates.contains(e.$2),
                            onRenameCall: () {
                              setState(() => _editingChapter = _selected.first);
                            },
                            onFetchandUseFileCover: () => setState(() {
                              if (e.$2.cover != null) {
                                _cover.value = e.$2.cover;
                              } else {
                                _loadCoverFromChapterMetaData(e.$2);
                              }
                            }),
                            onSortRequest: (selectedSortOrder) {
                              setState(
                                () => _chapterFiles = sortChapterList(
                                  sortOrder: selectedSortOrder,
                                ),
                              );
                            },
                            onContextMenu: () {
                              if (!_selected.contains(e.$2)) {
                                setState(
                                  () => _selected
                                    ..clear()
                                    ..add(e.$2),
                                );
                              }
                            },
                            onEditDone: (_) async {
                              final next = _selected
                                  .skipWhile((c) => c != e.$2)
                                  .skip(1)
                                  .firstOrNull;

                              if (next != null) {
                                await _scrollToChapter(next);
                                if (!mounted) return;
                                _editingChapter = _selected.first;
                              }

                              setState(() => _editingChapter = next);
                              _listFocus.requestFocus();
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
    );
  }

  List<Chapter> sortChapterList({
    ChapterListSort sortOrder = ChapterListSort.byTrackNumber,
  }) {
    List<Chapter> chapters = List.of(_chapterFiles);

    chapters.sort((a, b) {
      final int comp;

      switch (sortOrder) {
        case ChapterListSort.byTitleName:
          comp = Comparable.compare(a.title ?? '', b.title ?? '');

        case ChapterListSort.byTrackNumber:
          if (a.tracknumber == null && b.tracknumber != null) {
            comp = 1;
          } else if (a.tracknumber != null && b.tracknumber == null) {
            comp = -1;
          } else if (a.tracknumber == null && b.tracknumber == null) {
            comp = 0;
          } else {
            comp = Comparable.compare(a.tracknumber!, b.tracknumber!);
          }
      }

      // In case the sort function yields identical values, the file.path is used as a tieBreaker to ensure a reliable sort order
      return comp != 0 ? comp : Comparable.compare(a.file.path, b.file.path);
    });

    return chapters;
  }
}
