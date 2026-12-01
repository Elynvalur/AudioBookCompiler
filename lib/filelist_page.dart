import 'dart:io';

import 'package:audio_book_compiler/chapter_entry.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:super_context_menu/super_context_menu.dart';

import 'models/chapter.dart';
import 'ffprobe.dart';
import 'l10n/app_localizations.dart';

bool _hasExtension(String path, XTypeGroup types) =>
    types.extensions!.contains(path.split('.').last.toLowerCase());

class FileListAlternativePage extends StatefulWidget {
  const FileListAlternativePage({super.key});

  @override
  State<StatefulWidget> createState() => _FileListAlternativePageState();
}

class _FileListAlternativePageState extends State<FileListAlternativePage> {
  bool _draggingCoverArea = false;
  bool _draggingChapterListArea = false;

  final Set<Chapter> _selected = {};
  Chapter? _editingChapter;

  final FocusNode _listFocus = FocusNode();

  @override
  void dispose() {
    _listFocus.dispose();
    super.dispose();
  }

  final ScrollController _sc = ScrollController();
  final ScrollController _scChapters = ScrollController();
  final List<Chapter> _chapterFiles = [];

  ({String path, Size? size})? _cover;

  final XTypeGroup _coverFileTypes = XTypeGroup(
    label: 'images',
    extensions: <String>['png', 'jpg', 'jpeg'],
  );

  final XTypeGroup audioBookFileTypes = XTypeGroup(
    label: 'audio files',
    extensions: <String>['m4a', 'm4b', 'mp3'],
  );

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
            child: _buildMetaDataArea(),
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

  Future<void> _scrollToChapter(Chapter c) async {
    final i = _chapterFiles.indexOf(c);

    // FIXME: at the end of the scroll list, ugly scroll animation
    // FIXME: calulate height of the list elements.
    return await _scChapters.animateTo(
      i * 45,
      duration: const Duration(milliseconds: 150),
      curve: Curves.linear,
    );
  }

  Widget _buildMetaDataArea() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dropAudiobookCoverArea(),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),

            child: MacosScrollbar(
              controller: _sc,
              child: SingleChildScrollView(
                controller: _sc,
                clipBehavior: Clip.antiAlias,
                child: Container(
                  // color: Colors.red.withValues(alpha: .3),
                  // // clipBehavior: Clip.antiAlias,
                  // child: Text('--'),
                  // child: (_metaTags == null)
                  //     ? Text('--')
                  //     : Table(
                  //         columnWidths: const {
                  //           0: IntrinsicColumnWidth(),
                  //           1: FlexColumnWidth(),
                  //         },
                  //         defaultVerticalAlignment:
                  //             TableCellVerticalAlignment.middle,
                  //         children: (_metaTags!['format']['tags']! as Map)
                  //             .entries
                  //             .map((e) => _detailRow(name: e.key))
                  //             .toList(),
                  //       ),
                ),
              ),
            ),
          ),
        ),
        // PushButton(
        //   controlSize: ControlSize.large,
        //   child: Text('Refresh'),
        //   onPressed: () => setState(() => {}),
        // ),
      ],
    );
  }

  Widget _dropAudiobookCoverArea() {
    final typography = MacosTheme.of(context).typography;
    final grayColor = typography.body.copyWith(
      color: MacosColors.systemGrayColor,
    );

    final l10n = AppLocalizations.of(context)!;

    return DropTarget(
      child: Center(
        child: SizedBox(
          width: 150,
          height: 150,
          // Actual Album Cover Drop Area
          child: Container(
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _draggingCoverArea
                  ? MacosColors.windowFrameColor
                  : (_cover?.path == null)
                  ? MacosColors.systemGrayColor.withValues(alpha: 0.1)
                  : MacosColors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: (_cover == null)
                ? _draggingCoverArea
                      ? Text(l10n.coverDropHint)
                      : Text(l10n.noCoverHint, style: grayColor)
                : _buildCoverImage(),
          ),
        ),
      ),
      onDragEntered: (details) => setState(() {
        _draggingCoverArea = true;
      }),
      onDragExited: (details) => setState(() {
        _draggingCoverArea = false;
      }),
      onDragUpdated: (details) => setState(() {
        _draggingCoverArea = true;
      }),
      onDragDone: (details) {
        setState(() => _draggingCoverArea = false);

        // Filter the dropped files for only files with an accepted file type
        Iterable<DropItem> validFiles = details.files.where(
          (e) => _hasExtension(e.path, _coverFileTypes),
        );

        if (validFiles.isNotEmpty) {
          // TODO: Add cover selector popup, if multiple covers are dropped.
          _loadCover(path: validFiles.first.path);
        }
      },
    );
  }

  Future<void> _loadCover({required String path}) async {
    final bytes = await File(path).readAsBytes();
    final image = await decodeImageFromList(bytes);

    //final size = Size(image.width.toDouble(), image.height.toDouble());

    image.dispose();
    if (!mounted) return;

    setState(() {
      _cover = (path: path, size: null);
    });
  }

  Widget _buildCoverImage() {
    final size = _cover!.size;
    return Stack(
      children: [
        Image.file(File(_cover!.path)),
        if (size != null)
          Text(
            '${size.width.toInt()} × ${size.height.toInt()}',
            style: TextStyle(
              color: MacosColors.appleMagenta,
              backgroundColor: MacosColors.black,
            ),
          ),
      ],
    );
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

  Future<void> _loadChapters(Iterable<DropItem> files) async {
    // Loads the Metadata for all chapters in _chapterFiles where the duration is not null (= not maintained yet)

    for (final file in files) {
      final Chapter chapter = Chapter(file.path);

      chapter.tags = await readMetadata(chapter);
      if (!mounted) return;

      try {
        final d = double.parse(chapter.tags!['format']['duration']);
        final duration = Duration(microseconds: (d * 1000000).round());
        final title = (chapter.tags!['format']['tags']['title'] as String);
        final tracknumber = int.parse(
          (chapter.tags!['format']['tags']['track'] as String).split('/').first,
        );

        chapter.duration = duration;
        chapter.tracknumber = tracknumber;
        chapter.title = title;
        chapter.initialTitle = title;
      } catch (e) {
        debugPrint(e.toString());
      }

      debugPrint('Adding chapter ${chapter.filePath}');
      setState(() => _chapterFiles.add(chapter));
    }
    return;
  }

  Widget _buildAudioListArea() {
    final l10n = AppLocalizations.of(context)!;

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
      onDragDone: (details) {
        Iterable<DropItem> validFiles = details.files.where(
          (e) => _hasExtension(e.path, audioBookFileTypes),
        );

        _loadChapters(validFiles);
      },
      child: _chapterFiles.isEmpty
          ? Center(
              child: _draggingChapterListArea
                  ? Text('Drag Chapter Files here')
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
                  onReorderItem: (_, _) {},
                  buildDefaultDragHandles: true,

                  padding: EdgeInsets.all(4),
                  children: _chapterFiles
                      .map(
                        (e) => GestureDetector(
                          key: ObjectKey(e),
                          onTap: () {
                            final keys = HardwareKeyboard.instance;

                            _listFocus.requestFocus();

                            if (!keys.isMetaPressed) {
                              _selected.clear();
                            }
                            setState(() {
                              if (_selected.contains(e)) {
                                _selected.remove(e);
                              } else {
                                _selected.add(e);
                              }

                              _editingChapter = null;
                            });
                          },

                          onLongPress: () {
                            _listFocus.requestFocus();
                            setState(() {
                              _selected.clear();
                              _selected.add(e);
                              _editingChapter = e;
                            });
                          },
                          child: ChapterEntry(
                            chapter: e,
                            highlighted: _selected.contains(e),
                            editMode: identical(_editingChapter, e),
                            onRenameCall: () {
                              setState(() => _editingChapter = _selected.first);
                            },
                            onContextMenu: () {
                              if (!_selected.contains(e)) {
                                setState(
                                  () => _selected
                                    ..clear()
                                    ..add(e),
                                );
                              }
                            },
                            onEditDone: (_) async {
                              final next = _selected
                                  .skipWhile((c) => c != e)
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
}
