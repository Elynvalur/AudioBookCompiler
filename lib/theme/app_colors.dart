import 'package:flutter/cupertino.dart';

abstract final class AppColors {
  // Cover placeholder
  static Color coverPlaceholder(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.secondarySystemBackground, context);

  static Color coverPlaceholderBorder(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.systemGrey, context).withValues(alpha: 0.1);

  static Color coverPlaceholderDragging(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.systemFill, context);

  static Color primaryButtonColor(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.activeBlue, context);

  static Color secondaryButtonColor(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.secondarySystemFill, context);

  static Color alertButtonColor(BuildContext context) =>
      CupertinoDynamicColor.resolve(CupertinoColors.destructiveRed, context);
}
