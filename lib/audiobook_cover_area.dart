import 'dart:ui';

import 'package:audio_book_compiler/cover_thumbnail.dart';
import 'package:audio_book_compiler/theme/app_colors.dart';
import 'package:audio_book_compiler/theme/app_text_styles.dart';
import 'package:audio_book_compiler/utils.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import 'l10n/app_localizations.dart';
import 'models/cover.dart';

class AudiobookCoverArea extends StatefulWidget {
  const AudiobookCoverArea({super.key, required this.coverValueNotifier});

  final ValueNotifier<Cover?> coverValueNotifier;

  @override
  State<AudiobookCoverArea> createState() => _AudiobookCoverAreaState();
}

class _AudiobookCoverAreaState extends State<AudiobookCoverArea> {
  bool _userIsDragging = false;
  bool _hovering = false;

  Future<void> _loadCoverFromPath(String path) async {
    widget.coverValueNotifier.value = await Cover.fromPath(path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DropTarget(
            child: ValueListenableBuilder(
              valueListenable: widget.coverValueNotifier,
              builder: (context, cover, _) {
                return MouseRegion(
                  onEnter: (_) => setState(() => _hovering = true),
                  onExit: (_) => setState(() => _hovering = false),
                  child: AnimatedContainer(
                    padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
                    alignment: AlignmentGeometry.center,
                    duration: Duration(milliseconds: 250),

                    child: SizedBox(
                      width: 150,
                      height: 150,

                      // Actual Album Cover Drop Area
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        alignment: Alignment.center,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: _userIsDragging
                              ? AppColors.coverPlaceholderDragging(context)
                              : AppColors.coverPlaceholder(context),
                          borderRadius: BorderRadius.circular(8),
                          // Two layers: a wide soft one for depth, a tight one for contact
                          boxShadow: _hovering && cover != null
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 24,
                                    offset: Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : [],
                          border: BoxBorder.all(
                            color: AppColors.coverPlaceholderBorder(context),
                          ),
                        ),
                        child: (cover == null)
                            ? _userIsDragging
                                  ? Text(l10n.coverDropHint)
                                  : Text(l10n.noCoverHint)
                            : GestureDetector(
                                onTap: () {
                                  showDialogCoverFullView(context, cover);
                                },
                                child: Stack(
                                  children: [
                                    LayoutBuilder(
                                      builder: (context, boxConstrainsts) {
                                        return Hero(
                                          tag: 'mainCoverHero',
                                          child: CoverThumbnail(
                                            cover: cover,
                                            width: boxConstrainsts.maxWidth,
                                          ),
                                        );
                                      },
                                    ),
                                    // Dark scrim so the white button is readable in light and dark mode
                                    AnimatedContainer(
                                      duration: Duration(milliseconds: 200),
                                      curve: Curves.easeIn,
                                      color: _hovering
                                          ? Colors.black.withValues(alpha: 0.3)
                                          : Colors.transparent,
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: AnimatedOpacity(
                                        duration: Duration(milliseconds: 200),
                                        opacity: _hovering ? 1 : 0,
                                        child: _RemoveCoverButton(
                                          tooltip: l10n.removeCover,
                                          onPressed: () async {
                                            if (await showDeleteCoverDialog(
                                              context,
                                            )) {
                                              if (!mounted) return;
                                              widget.coverValueNotifier.value =
                                                  null;
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
            onDragEntered: (details) => setState(() {
              _userIsDragging = true;
            }),
            onDragExited: (details) => setState(() {
              _userIsDragging = false;
            }),
            onDragUpdated: (details) => setState(() {
              _userIsDragging = true;
            }),
            onDragDone: (details) {
              setState(() => _userIsDragging = false);

              // Filter the dropped files for only files with an accepted file type
              Iterable<DropItem> validFiles = details.files.where(
                (e) => hasExtension(e.path, coverFileTypes),
              );

              if (validFiles.isNotEmpty) {
                // TODO: Add cover selector popup, if multiple covers are dropped.
                _loadCoverFromPath(validFiles.first.path);
              }
            },
          ),
          ValueListenableBuilder(
            valueListenable: widget.coverValueNotifier,
            builder: (BuildContext context, Cover? cover, _) {
              return Container(
                child: (cover != null)
                    ? Text(
                        '${cover.size!.width.toInt()} × ${cover.size!.height.toInt()}',
                        style: AppTextStyles.tetriaryText(context),
                      )
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}

void showDialogCoverFullView(BuildContext context, Cover cover) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: MacosColors.black.withAlpha(100),
      pageBuilder: (context, _, _) {
        return Dialog(
          backgroundColor: MacosColors.transparent,
          elevation: 0,
          shadowColor: MacosColors.transparent,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SizedBox(
                  height: constraints.maxHeight * 0.9,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Hero(
                      curve: Curves.fastEaseInToSlowEaseOut,
                      tag: 'mainCoverHero',
                      child: Image.memory(cover.bytes),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
      transitionsBuilder: (context, transition, _, child) {
        return FadeTransition(opacity: transition, child: child);
      },
      barrierDismissible: true,
      barrierLabel: 'Cover Detail View',
    ),
  );
}

Future<bool> showDeleteCoverDialog(BuildContext context) async {
  bool deleteCover = false;

  deleteCover = await showMacosAlertDialog(
    context: context,
    builder: (_) {
      return MacosAlertDialog(
        // TODO: Swap Default Flutter Logo
        appIcon: FlutterLogo(size: 64),
        title: Text(
          'Remove Title Cover',
          style: MacosTheme.of(context).typography.headline,
        ),
        message: Text(
          'Do you want to remove the existing title cover?',
          textAlign: TextAlign.center,
          style: MacosTypography.of(context).headline,
        ),
        primaryButton: PushButton(
          // BUG: Issue in package:macos_ui/src/buttons/push_button.dart, that PushButtons are always the default color.
          // Ref. https://github.com/macosui/macos_ui/issues/486.
          color: AppColors.alertButtonColor(context),
          controlSize: ControlSize.large,
          child: Text('Remove'),
          onPressed: () => Navigator.pop(context, true),
        ),
        secondaryButton: PushButton(
          controlSize: ControlSize.large,
          secondary: true,
          child: Text('Cancel'),
          onPressed: () => Navigator.pop(context, false),
        ),
      );
    },
  );

  return deleteCover;
}

/// Small round "remove" button: dark circle, turns red on hover.
class _RemoveCoverButton extends StatefulWidget {
  const _RemoveCoverButton({required this.tooltip, this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  State<_RemoveCoverButton> createState() => _RemoveCoverButtonState();
}

class _RemoveCoverButtonState extends State<_RemoveCoverButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MacosTooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 150),
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovering
                  ? CupertinoDynamicColor.resolve(
                      CupertinoColors.systemRed,
                      context,
                    ).withValues(alpha: 0.9)
                  : Colors.black.withValues(alpha: 0.5),
            ),
            child: Icon(CupertinoIcons.trash, size: 14, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
