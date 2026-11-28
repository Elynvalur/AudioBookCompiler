import 'models/chapter.dart';
import 'package:flutter/widgets.dart';
import 'package:macos_ui/macos_ui.dart';

String formatDuration(Duration? d) {
  if (d == null) return '–';
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

// MouseRegion -> Chapter Entry

class ChapterEntry extends StatefulWidget {
  const ChapterEntry({
    super.key,
    required this.chapter,
    this.highlighted = false,
    this.editMode = false,
    this.onEditDone
  });

  final Chapter chapter;
  final bool highlighted;
  final bool editMode;

  final void Function(String newTitle)? onEditDone;

  @override
  State<ChapterEntry> createState() => _ChapterEntryState();
}

class _ChapterEntryState extends State<ChapterEntry> {
  bool _hovering = false;
  final TextEditingController _chapterTitleController = TextEditingController();

  bool _isEdited() {
    return widget.chapter.title != widget.chapter.initialTitle;
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.chapter.duration;
    bool editMode = widget.editMode;

    final textStyleChapterName = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: _isEdited()
          ? MacosColors.systemOrangeColor
          : MacosColors.controlTextColor,
    );

    final textStyleChapterNumber = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: MacosColors.controlTextColor,
    );

    final textStyleEditing = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: MacosColors.appleRed,
    );

    final textStyleFilePath = TextStyle(
      fontSize: 12,
      color: MacosColors.textBackgroundColor,
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Container(
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.fromLTRB(0, 5, 5, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: widget.highlighted
              ? MacosColors.tickBackgroundColor
              : MacosColors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              alignment: Alignment.center,
              child: Text(
                // FIXME: Change to Listnumber, not the actual tracknumber stored in the meta data
                widget.chapter.tracknumber.toString(),
                style: textStyleChapterNumber,
              ),
            ),
            Expanded(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  editMode
                      ? MacosTextField.borderless(
                          controller: _chapterTitleController,
                          padding: EdgeInsets.all(0),
                          placeholder: 'Chapter Title',
                          autofocus: true,
                          style: textStyleEditing,
                          onSubmitted: (value) => setState(() {
                            widget.chapter.title = value;
                            widget.onEditDone?.call(value);
                          }),
                        )
                      : Text(
                          widget.chapter.title ?? '',
                          softWrap: false,
                          style: textStyleChapterName,
                          overflow: TextOverflow.ellipsis,
                        ),
                  // _editTitle
                  //     ? MacosTextField.borderless(
                  //         controller: _chapterTitleController,
                  //         autofocus: true,
                  //         style: textStyleEditing,
                  //         onSubmitted: (value) => setState(() {
                  //           widget.chapter.title = value;
                  //           _editTitle = false;
                  //         }),
                  //       ) :
                  //     GestureDetector(
                  //       onDoubleTap: () => setState(() {
                  //         _chapterTitleController.text =
                  //               widget.chapter.title ?? '';
                  //           _editTitle = true;
                  //       }),
                  //         onLongPress: () => setState(() {
                  //           _chapterTitleController.text =
                  //               widget.chapter.title ?? '';
                  //           _editTitle = true;
                  //         }),
                  //         child: Text(
                  //           widget.chapter.title ?? '',
                  //           softWrap: false,
                  //           style: textStyleChapterName,
                  //           overflow: TextOverflow.ellipsis,
                  //         ),
                  //       ),
                  Text(
                    _hovering
                        ? widget.chapter.filePath.split('/').last
                        : widget.chapter.filePath,
                    softWrap: false,
                    style: textStyleFilePath,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDuration(duration),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                //Text('01:34:32', style: TextStyle(fontSize: 12)),
              ],
            ),
            SizedBox(width: 50),
          ],
        ),
      ),
    );
  }
}
