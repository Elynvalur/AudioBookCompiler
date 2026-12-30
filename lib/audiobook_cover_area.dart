import 'package:audio_book_compiler/theme/app_colors.dart';
import 'package:audio_book_compiler/theme/app_text_styles.dart';
import 'package:audio_book_compiler/utils.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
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
                return Container(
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
                        color: _userIsDragging
                            ? AppColors.coverPlaceholderDragging(context)
                            : AppColors.coverPlaceholder(context),
                        borderRadius: BorderRadius.circular(8),
                        border: BoxBorder.all(color: AppColors.coverPlaceholderBorder(context))
                      ),
                      child: (cover == null)
                          ? _userIsDragging
                                ? Text(l10n.coverDropHint)
                                : Text(l10n.noCoverHint)
                          : Image.memory(cover.bytes),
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
                        style: AppTextStyles.coverSize(context),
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
