import 'package:flutter/cupertino.dart';

/// All text styles of the app in one place. Named by role, colors come from [AppColors].
abstract final class AppTextStyles {
  static const double _listFontSize = 12;
  static const FontWeight _listFontWeight = FontWeight.w600;

  // Chapter list: chapter name
  static TextStyle chapterName(BuildContext context) => TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: CupertinoDynamicColor.resolve(CupertinoColors.label, context),
  );

  static TextStyle audiobookTitleTextStyle(BuildContext context) => TextStyle(
    color: CupertinoDynamicColor.resolve(CupertinoColors.label, context),
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  static TextStyle chapterNameEdited(BuildContext context) => TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: CupertinoDynamicColor.resolve(CupertinoColors.systemOrange, context),
  );

  static TextStyle chapterNameDuplicate(BuildContext context) => TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: CupertinoDynamicColor.resolve(CupertinoColors.systemRed, context),
  );

  static TextStyle chapterNameEditing(BuildContext context) => TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: CupertinoDynamicColor.resolve(CupertinoColors.label, context),
  );

  static TextStyle secondaryText(BuildContext context) => TextStyle(
    fontSize: _listFontSize - 1,
    color: CupertinoDynamicColor.resolve(
      CupertinoColors.secondaryLabel,
      context,
    ),
  );

  static TextStyle tetriaryText(BuildContext context) => TextStyle(
    fontSize: _listFontSize * 0.9,
    color: CupertinoDynamicColor.resolve(
      CupertinoColors.tertiaryLabel,
      context,
    ),
  );
}
