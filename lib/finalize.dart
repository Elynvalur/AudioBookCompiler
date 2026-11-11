import 'package:cross_file/cross_file.dart';
import 'package:flutter/cupertino.dart';
import 'package:macos_ui/macos_ui.dart';

class FinalizePage extends StatelessWidget {
  const FinalizePage({super.key, required this.files, required this.title});

  final List<XFile> files;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return MacosWindow();
  }}
