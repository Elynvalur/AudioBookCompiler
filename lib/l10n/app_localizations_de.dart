// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'AudioBook Compiler';

  @override
  String get emptyHint => 'Noch keine Dateien. Füge Audiodateien hinzu.';

  @override
  String get addFiles => 'Dateien hinzufügen';

  @override
  String get remove => 'Entfernen';

  @override
  String duplicateSubtitle(String path) {
    return 'Mehrfach in der Liste · $path';
  }
}
