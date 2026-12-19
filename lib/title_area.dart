import 'package:macos_ui/macos_ui.dart';
import 'package:flutter/cupertino.dart';

class TitleArea extends StatefulWidget {
  const TitleArea({super.key});

  @override
  State<StatefulWidget> createState() => _TitleAreaState();
}

class _TitleAreaState extends State<TitleArea> {
  static const TextStyle titleTextStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  bool _editingTitle = false;
  String? _audiobookTitle;

  final FocusNode _titleFocus = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: AlignmentGeometry.center,

      //decoration: BoxDecoration(border: BoxBorder.all()),
      child: GestureDetector(
        onTap: () => setState(() {
          _editingTitle = true;
          _titleFocus.requestFocus();
        }),
        child: _editingTitle
            ? textField2()
            // ? MacosTextField.borderless(
            //     focusNode: _titleFocus,
            //     placeholder: _audiobookTitle,
            //     onSubmitted: (value) => setState(() {
            //       _audiobookTitle = value;
            //       _editingTitle = false;
            //     }),
            //     textAlign: TextAlign.center,
            //     style: titleTextStyle,
            //   )
            : Text(
                _audiobookTitle ?? 'New Audiobook',
                style: titleTextStyle,
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}

Widget textField2() {
  final TextEditingController tec = TextEditingController(text: 'Hello World');
  final FocusNode focusNode = FocusNode();

  final TextStyle titleTextStyle = TextStyle(
    color: MacosColors.black,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  final et = EditableText(
    controller: tec,
    showCursor: true,
    textAlign: TextAlign.center,
    focusNode: focusNode,
    style: titleTextStyle,
    cursorColor: MacosColors.transparent,
    backgroundCursorColor: const Color.fromARGB(173, 8, 8, 254),
  );

  return et;
}
