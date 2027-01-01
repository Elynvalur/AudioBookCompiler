import 'package:macos_ui/macos_ui.dart';
import 'package:flutter/cupertino.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_text_styles.dart';

class TitleArea extends StatefulWidget {
  const TitleArea({super.key});

  @override
  State<StatefulWidget> createState() => _TitleAreaState();
}

class _TitleAreaState extends State<TitleArea> {

  // static const TextStyle titleEditingTextStyle = TextStyle(
  //   color: MacosColors.black,
  //   backgroundColor: CupertinoColors.inactiveGray,
  //   fontWeight: FontWeight.bold,
  //   fontSize: 16,
  // );

  bool _editingTitle = false;
  String? _audiobookTitle;

  final FocusNode titleEditFocusNode = FocusNode();
  final TextEditingController textEditingController = TextEditingController();

  @override
  void dispose() {
    textEditingController.dispose();
    titleEditFocusNode.dispose();
    super.dispose();
  }

  void _submitNewTitle(TextEditingController textEditingController) {
    String newTitle = textEditingController.value.text.replaceAll(RegExp(r'\s+'), ' ').trim();

    setState(() {
      if (newTitle.isNotEmpty) {
        _audiobookTitle = newTitle;
      } else {
        _audiobookTitle = null;
      }

      _editingTitle = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    textEditingController.value = TextEditingValue(
      text: _audiobookTitle ?? l10n.newAudioBook,
    );

    

    return GestureDetector(
      onTap: () => setState(() {
        _editingTitle = true;
        titleEditFocusNode.requestFocus();
      }),
      child: _editingTitle
          ? EditableText(
              controller: textEditingController,
              onSubmitted: (_) => _submitNewTitle(textEditingController),
              onTapOutside: (_) => _submitNewTitle(textEditingController),
              showCursor: true,
              maxLines: 1, // required in order to enable selectAllOnFocus
              textAlign: TextAlign.center,
              focusNode: titleEditFocusNode,
              style: AppTextStyles.audiobookTitleTextStyle(context),
              selectionColor: CupertinoDynamicColor.resolve(CupertinoColors.secondarySystemFill, context),
              cursorColor: CupertinoDynamicColor.resolve(MacosColors.systemBlueColor, context),
              backgroundCursorColor: CupertinoColors.transparent,
              selectAllOnFocus: true,
            )
          : Text(
              _audiobookTitle ?? l10n.newAudioBook,
              style: AppTextStyles.audiobookTitleTextStyle(context),
              textAlign: TextAlign.center,
            ),
    );
  }
}
