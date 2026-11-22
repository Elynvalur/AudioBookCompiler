import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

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

  final ScrollController _sc = ScrollController();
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
                  color: Colors.red.withValues(alpha: .3),
                  // clipBehavior: Clip.antiAlias,
                  child: Text('--'),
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
        PushButton(
          controlSize: ControlSize.large,
          child: Text('Refresh'),
          onPressed: () => setState(() => {}),
        ),
      ],
    );
  }

  TableRow _detailRow({required String name}) {
    return TableRow(
      children: [
        Text(name),
        MacosTextField(placeholder: 'Input'),
      ],
    );

    //   return Row(
    //     mainAxisAlignment: MainAxisAlignment.center,
    //     children: [
    //       SizedBox(child: Text(name, softWrap: false, overflow: TextOverflow.fade)),
    //       const SizedBox(width: 8),
    //       SizedBox(width: 75, child: MacosTextField(placeholder: 'Input')),
    //     ],
    //   );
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

  Future<void> _loadMetadata() async {
    // Loads the Metadata for all chapters in _chapterFiles where the duration is not null (= not maintained yet)

    for (final chapter in _chapterFiles.where((c) => c.duration == null)) {
      chapter.tags = await readMetadata(filePath: chapter.filePath);

      try {
        final d = double.parse(chapter.tags!['format']['duration']);
        final duration = Duration(microseconds: (d * 1000000).round());
        final title = (chapter.tags!['format']['tags']['title'] as String);
        final tracknumber = int.parse(
          (chapter.tags!['format']['tags']['track'] as String).split('/').first,
        );

        if (!mounted) return;
        setState(() {
          chapter.duration = duration;
          chapter.title = title;
          chapter.tracknumber = tracknumber;
        });
      } catch (e) {
        debugPrint(e.toString());
      }
    }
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
      onDragDone: (details) => {
        setState(() {
          Iterable<DropItem> validFiles = details.files.where(
            (e) => _hasExtension(e.path, audioBookFileTypes),
          );
          _chapterFiles.addAll(validFiles.map((e) => Chapter(e.path)));
        }),

        _loadMetadata(),
      },
      child: _chapterFiles.isEmpty
          ? Center(
              child: _draggingChapterListArea
                  ? Text('Drag Chapter Files here')
                  : Text(l10n.emptyHint),
            )
          : ReorderableListView(
              // controller: scrollController,
              onReorderItem: (_, _) {},
              buildDefaultDragHandles: true,

              padding: EdgeInsets.all(4),
              children: _chapterFiles
                  .map((e) => _buildChapterEntry(chapter: e))
                  .toList(),
            ),
    );
  }

  Widget _buildChapterEntry({required Chapter chapter}) {
    final textStyleChapterName = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    final textStyleFilePath = TextStyle(
      fontSize: 12,
      color: MacosColors.placeholderTextColor,
    );

    final title = chapter.title ?? '';
    final tracknumber = chapter.tracknumber;

    return Container(
      key: ObjectKey(chapter),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(0, 0, 5, 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),

      child: Row(
        children: [
          Container(
            width: 40,
            alignment: Alignment.center,
            child: Text('$tracknumber', style: textStyleChapterName),
          ),
          Expanded(
            child: Column(
              spacing: 2,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  softWrap: false,
                  style: textStyleChapterName,
                  overflow: TextOverflow.ellipsis,
                ),
                MouseRegion(

                  onHover: (_) {},
                  onExit:(event) => {},
                  child: Text(
                    chapter.filePath,
                    softWrap: false,
                    style: textStyleFilePath,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '34:32',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text('01:34:32', style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(width: 50),
        ],
      ),
    );
  }
}
