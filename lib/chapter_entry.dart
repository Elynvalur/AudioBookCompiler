import 'package:audio_book_compiler/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'models/chapter.dart';
import 'models/cover.dart';
import 'package:flutter/widgets.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:super_context_menu/super_context_menu.dart';
import 'cover_thumbnail.dart';

import 'utils.dart';
import 'theme/app_text_styles.dart';
import 'theme/app_colors.dart';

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
    required this.isDuplicate,
    this.highlighted = false,
    this.editMode = false,

    this.onEditDone,
    this.onContextMenu,
    this.onRenameCall,
    this.onFetchandUseFileCover,
    this.onFetchAndApplyMetaData,
    this.onSortRequest,
  });

  final Chapter chapter;
  final bool highlighted;
  final bool editMode;
  final bool isDuplicate;

  final void Function(String newTitle)? onEditDone;

  final void Function()? onContextMenu;
  final void Function()? onRenameCall;
  final void Function()? onFetchandUseFileCover;
  final void Function()? onFetchAndApplyMetaData;

  final void Function(ChapterListSort sortOrder)? onSortRequest;

  @override
  State<ChapterEntry> createState() => _ChapterEntryState();
}

class _ChapterEntryState extends State<ChapterEntry> {
  bool _hovering = false;
  final TextEditingController _chapterTitleController = TextEditingController();
  final FocusNode _textboxFocus = FocusNode();

  @override
  void dispose() {
    _textboxFocus.dispose();
    _chapterTitleController.dispose();
    super.dispose();
  }

  bool _isEdited() {
    return widget.chapter.title != widget.chapter.initialTitle;
  }

  void _startEditing() {
    _chapterTitleController.text = widget.chapter.title ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _textboxFocus.requestFocus();
    });
  }

  @override
  void initState() {
    super.initState();
    // The list builds entries lazily: an entry scrolled into view can be created
    // already in edit mode, so didUpdateWidget never sees the switch.
    if (widget.editMode) _startEditing();
  }

  @override
  void didUpdateWidget(ChapterEntry oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.editMode && !oldWidget.editMode) _startEditing();
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.chapter.duration;
    final Cover? cover = widget.chapter.cover;
    bool editMode = widget.editMode;

    TextStyle chapterNameStyle() {
    if (widget.isDuplicate) return AppTextStyles.chapterNameDuplicate(context);
    if (_isEdited()) return AppTextStyles.chapterNameEdited(context);
    return AppTextStyles.chapterName(context);
  }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: ContextMenuWidget(
        contextMenuIsAllowed: (_) => !widget.editMode,
        menuProvider: (_) {
          widget.onContextMenu?.call();
          return _buildChapterEntryContextMenu();
        },
        child: AnimatedContainer(
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.fromLTRB(0, 5, 5, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: widget.highlighted
                ? MacosTheme.of(context).primaryColor.withValues(alpha: 0.25)
                : _hovering
                ? CupertinoDynamicColor.resolve(
                        CupertinoColors.quaternarySystemFill,
                        context,
                      )
                : MacosColors.transparent,
          ),
          duration: Duration(milliseconds: 150),
          curve: Curves.easeInOut,

          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsetsGeometry.only(right: 5, left: 5),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.coverPlaceholder.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                              border: BoxBorder.all(
                                color: AppColors.coverPlaceholderBorder
                                    .withValues(alpha: 0.2),
                              ),
                            ),
                            child: cover != null
                                ? LayoutBuilder(
                                  builder: (context, boxConstrainsts) {
                                    return CoverThumbnail(cover: cover, width: boxConstrainsts.maxWidth);
                                  })
                                : null,
                          ),
                        ),
                      ],
                      // child: Image.memory(widget.chapter.cover!.bytes),
                      // child: Text(
                      //   // Tracknumber
                      //   widget.chapter.tracknumber.toString(),
                      //   style: textStyleChapterNumber,
                      // ),
                    ),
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
                              focusNode: _textboxFocus,
                              style: AppTextStyles.chapterNameEditing(context),
                              onSubmitted: (value) => setState(() {
                                widget.chapter.title = value;
                                widget.onEditDone?.call(value);
                              }),
                            )
                          : Text(
                              widget.chapter.title ?? '',
                              softWrap: false,
                              style: chapterNameStyle(),
                              overflow: TextOverflow.ellipsis,
                            ),
                      Text(
                        _hovering
                            ? widget.chapter.file.path.split('/').last
                            : widget.chapter.file.path,
                        softWrap: false,
                        style: AppTextStyles.filePath(context),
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
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    //Text('01:34:32', style: TextStyle(fontSize: 12)),
                  ],
                ),
                SizedBox(width: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Menu _buildChapterEntryContextMenu() {
    final l10n = AppLocalizations.of(context)!;

    return Menu(
      children: [
        MenuAction(
          title: l10n.renameChapter,
          callback: () => widget.onRenameCall?.call(),
        ),

        MenuAction(
          title: l10n.fetchAndUseCover,
          callback: () => widget.onFetchandUseFileCover?.call(),
        ),

        MenuAction(
          state: MenuActionState.checkOff,
          title: l10n.applyMetaData,
          callback: () => widget.onFetchAndApplyMetaData?.call(),
        ),

        MenuSeparator(),

        Menu(
          title: 'Sort list...',
          children: [
            MenuAction(
              title: 'by chapter title',
              callback: () =>
                  widget.onSortRequest?.call(ChapterListSort.byTitleName),
            ),
            MenuAction(
              title: 'by track number',
              callback: () =>
                  widget.onSortRequest?.call(ChapterListSort.byTrackNumber),
            ),
          ],
        ),
      ],
    );
  }
}
