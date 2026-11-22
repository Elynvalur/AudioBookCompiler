import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/cupertino.dart';
import 'package:macos_ui/macos_ui.dart';

import 'l10n/app_localizations.dart';

class FileListAlternativePage extends StatefulWidget {
  const FileListAlternativePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FileListAlternativePageState();
  }
}

class _FileListAlternativePageState extends State<FileListAlternativePage> {
  bool _dragging = false;
  bool _actualDropArea = false;
  DropDoneDetails? _dragDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MacosWindow(
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              child: MacosScaffold(
                toolBar: ToolBar(
                  actions: [
                    ToolBarIconButton(
                      label: "Add",
                      icon: const MacosIcon(CupertinoIcons.add_circled),
                      onPressed: () => debugPrint("Add..."),
                      showLabel: false,
                    ),
                  ],
                ),
                children: [
                  ResizablePane(
                    builder: (buildContext, scrollContainer) {
                      return _dropAudiobookCoverArea();
                    },
                    minSize: 200,
                    resizableSide: ResizableSide.right,
                    startSize: 250,
                    maxSize: 350,
                  ),
                  ContentArea(
                    builder: (_, _) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            _dragDetails?.files.first.name ?? '-',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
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
      child: Center(
        child: SizedBox(
          width: 150,
          height: 150,
          // Actual Album Cover Drop Area
          child: Expanded(
            child: DropTarget(
              onDragEntered: (details) => setState(() {
                _actualDropArea = true;
              }),
              onDragExited: (details) => setState(() {
                _actualDropArea = false;
              }),
              onDragDone: (details) => setState(() {
                _actualDropArea = false;
                _dragDetails = details;
              }),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _dragging
                      ? MacosColors.windowFrameColor
                      : MacosColors.systemGrayColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _dragging ? l10n.coverDropHint : '',
                  style: grayColor,
                ),
              ),
            ),
          ),
        ),
      ),
      onDragEntered: (details) => setState(() {
        _dragging = true;
      }),
      onDragExited: (details) => setState(() {
        _dragging = false;
      }),
      onDragUpdated: (details) => setState(() {
        _dragging = true;
      }),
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
                semanticLabel: l10n.skipBack,
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              MacosIconButton(
                icon: MacosIcon(CupertinoIcons.forward_fill, size: 22),
                semanticLabel: l10n.skipBack,
                onPressed: () {},
              ),
            ],
          ),
          Positioned(
            right: 16,
            child: PushButton(
              controlSize: ControlSize.large,
              child: Text('Compile'),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
