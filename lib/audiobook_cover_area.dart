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
  bool _draggingCoverArea = false;

  Future<void> _loadCoverFromPath(String path) async {
    widget.coverValueNotifier.value = await Cover.fromPath(path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Expanded(
      child: DropTarget(
        child: ValueListenableBuilder(
          valueListenable: widget.coverValueNotifier,
          builder: (context, cov, _) {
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
                    color: _draggingCoverArea
                        ? MacosColors.windowFrameColor
                        : (cov == null)
                        ? MacosColors.systemGrayColor.withValues(alpha: 0.1)
                        : MacosColors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: (cov == null)
                      ? _draggingCoverArea
                            ? Text(l10n.coverDropHint)
                            : Text(l10n.noCoverHint)
                      : Stack(
                          children: [
                            Image.memory(cov.bytes),
                            if (kDebugMode)
                            if (cov.size != null)
                              Text(
                                '${cov.size!.width.toInt()} × ${cov.size!.height.toInt()}',
                                style: TextStyle(
                                  color: MacosColors.appleMagenta,
                                  backgroundColor: MacosColors.black,
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            );
          },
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
            _loadCoverFromPath(validFiles.first.path);
          }
        },
      ),
    );
  }
}
