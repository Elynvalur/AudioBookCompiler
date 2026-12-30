import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// All text styles of the app in one place. Named by role, colors come from [AppColors].
abstract final class AppTextStyles {
  static const double _listFontSize = 12;
  static const FontWeight _listFontWeight = FontWeight.w600;

  // Chapter list: chapter name
  static const TextStyle chapterName = TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: AppColors.chapterTitle,
  );

  static const TextStyle chapterNameEdited = TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: AppColors.edited,
  );

  static const TextStyle chapterNameDuplicate = TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: AppColors.duplicate,
  );

  static const TextStyle chapterNameEditing = TextStyle(
    fontSize: _listFontSize,
    fontWeight: _listFontWeight,
    color: AppColors.editing,
  );

  // Chapter list: file path below the name
  static const TextStyle filePath = TextStyle(
    fontSize: _listFontSize,
    color: AppColors.filePath,
  );
}
