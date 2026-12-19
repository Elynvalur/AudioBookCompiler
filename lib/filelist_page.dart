import 'package:audio_book_compiler/chapter_entry.dart';
import 'package:audio_book_compiler/title_area.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';

import 'models/chapter.dart';
import 'models/cover.dart';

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
  bool _editingTitle = false;
  String? _audiobookTitle;

  final FocusNode _listFocus = FocusNode();

  @override
  void dispose() {
    _listFocus.dispose();
    super.dispose();
  }

  final ScrollController _sc = ScrollController();
  final ScrollController _scChapters = ScrollController();
  final List<Chapter> _chapterFiles = [];

  Set<String> get _chapterAlbums => _chapterFiles
      .map((c) => c.album)
      .whereType<String>()
      .where((t) => t.isNotEmpty)
      .toSet();

  Future<Cover>? _cover;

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
    return Container(
      padding: EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        children: [
          TitleArea(),
          Expanded(child: _dropAudiobookCoverArea()),
          Divider(),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 300),
            child: MacosScrollbar(
              controller: _sc,
              child: SingleChildScrollView(
                controller: _sc,
                clipBehavior: Clip.antiAlias,
                child: Container(
                  //decoration: BoxDecoration(border: Border.all()),
                  padding: EdgeInsets.all(8),
                  // clipBehavior: Clip.antiAlias,
                  child: Table(
                    columnWidths: const {
                      0: IntrinsicColumnWidth(flex: .5),
                      1: FlexColumnWidth(),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    //border: TableBorder.all(borderRadius: BorderRadius.all(Radius.circular(8))),
                    children: [
                      TableRow(
                        children: [Text('Title'), MacosTextField.borderless()],
                      ),
                      TableRow(
                        children: [Text('Author'), MacosTextField.borderless()],
                      ),
                      TableRow(
                        children: [Text('Genre'), MacosTextField.borderless()],
                      ),
                      TableRow(
                        children: [Text('Tracks'), MacosTextField.borderless()],
                      ),
                    ],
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
      ),
    );
  }

  Widget _dropAudiobookCoverArea() {
    final typography = MacosTheme.of(context).typography;
    final grayColor = typography.body.copyWith(
      color: MacosColors.systemGrayColor,
    );

    final l10n = AppLocalizations.of(context)!;

    return DropTarget(
      child: Container(
        padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
        alignment: AlignmentGeometry.center,
        //decoration: BoxDecoration(border: BoxBorder.all()),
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
                  : (_cover == null)
                  ? MacosColors.systemGrayColor.withValues(alpha: 0.1)
                  : MacosColors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: FutureBuilder(
              future: _cover,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return _draggingCoverArea
                      ? Text(l10n.coverDropHint)
                      : Text(l10n.noCoverHint, style: grayColor);
                } else {
                  final cover = snapshot.data!;
                  final size = cover.size;

                  return Stack(
                    children: [
                      Image.memory(cover.bytes),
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
              },
            ),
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
          setState(() {
            _cover = Cover.fromPath(validFiles.first.path);
          });
        }
      },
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
      final Chapter chapter = await Chapter.fromFfprobe(file.path);

      if (!mounted) return;

      setState(() {
        _chapterFiles.add(chapter);
        // final album = chapter.album;
        // if (album != null && album.isNotEmpty) _chapterTitles.add(album);
      });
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
                            onFetchCoverMenuItemCall: () => setState(() {
                              _cover = Cover.fromMetaData(e);
                            }),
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
