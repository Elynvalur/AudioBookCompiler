import 'package:flutter/painting.dart';
import 'package:flutter/cupertino.dart';
import 'package:macos_ui/macos_ui.dart';

/// All colors of the app in one place. Named by role, not by where they are used.
abstract final class AppColors {
  // Cover placeholder
  static const Color coverPlaceholder = MacosColors.systemGrayColor;
  static const Color coverPlaceholderBorder = MacosColors.systemGrayColor;

  // Chapter list
  static const Color chapterTitle = MacosColors.controlTextColor;
  static const Color filePath = MacosColors.textBackgroundColor;

  // States
  static const Color duplicate = MacosColors.appleRed;
  static const Color editing = MacosColors.appleRed;
  static const Color edited = MacosColors.systemOrangeColor;
}



