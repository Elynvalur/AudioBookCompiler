import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:desktop_drop/desktop_drop.dart';

import 'l10n/app_localizations.dart';
import 'models/cover.dart';
import 'title_area.dart';

import 'utils.dart';


class SidebarArea extends StatefulWidget {

  const SidebarArea({super.key, this.cover, this.onCoverChanged});

  final Future<Cover>? cover;
  final void Function(Future<Cover>? newCover)? onCoverChanged;

  @override
  State<SidebarArea> createState() => _SidebarAreaState();
}

class _SidebarAreaState extends State<SidebarArea> {
  final ScrollController _sc = ScrollController();

  bool _draggingCoverArea = false;
  Future<Cover>? _cover;

  @override
  void initState() {
    super.initState();
    _cover = widget.cover;
  }

  @override
  void didUpdateWidget(covariant SidebarArea oldWidget) {
    // TODO: implement didUpdateWidget
    super.didUpdateWidget(oldWidget);
    if (widget.cover != oldWidget.cover) {
      _cover = widget.cover;
    }
  }

  Widget _buildSidebarArea() {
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
          (e) => hasExtension(e.path, coverFileTypes),
        );

        if (validFiles.isNotEmpty) {
          // TODO: Add cover selector popup, if multiple covers are dropped.
          setState(() {
            _cover = Cover.fromPath(validFiles.first.path);
            widget.onCoverChanged?.call(_cover);
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildSidebarArea();
  }
}


// Title Area

// Drop

// MetadataArea