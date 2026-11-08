// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AudioBook Compiler';

  @override
  String get emptyHint => 'No files yet. Add some audio files.';

  @override
  String get addFiles => 'Add files';

  @override
  String get remove => 'Remove';

  @override
  String duplicateSubtitle(String path) {
    return 'Listed more than once · $path';
  }
}
