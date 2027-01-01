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
  String get fileMenu => 'Ablage';

  @override
  String get addFilesMenu => 'Dateien hinzufügen…';

  @override
  String get overviewTitle => 'Titel';

  @override
  String get overviewChapters => 'Kapitel';

  @override
  String get overviewDuration => 'Gesamtdauer';

  @override
  String get coverDropHint => 'Cover hierher ziehen';

  @override
  String get noCoverHint => 'Kein Cover';

  @override
  String get removeCover => 'Cover entfernen';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get skipBack => 'Zurück';

  @override
  String get skipForward => 'Vor';

  @override
  String get newProjectMenu => 'Neues Projekt';

  @override
  String get openProjectMenu => 'Projekt öffnen…';

  @override
  String get recentMenu => 'Zuletzt geöffnet';

  @override
  String get clearRecentMenu => 'Liste löschen';

  @override
  String get saveMenu => 'Sichern';

  @override
  String get saveAsMenu => 'Sichern unter…';

  @override
  String get untitled => 'Hörbuch';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get discard => 'Verwerfen';

  @override
  String get unsavedTitle => 'Ungesicherte Änderungen';

  @override
  String get unsavedMessage =>
      'Das aktuelle Projekt hat ungesicherte Änderungen. Möchtest du sie verwerfen?';

  @override
  String get openFailed => 'Projekt konnte nicht geöffnet werden';

  @override
  String get saveFailed => 'Projekt konnte nicht gesichert werden';

  @override
  String get editMenu => 'Bearbeiten';

  @override
  String get selectAllMenu => 'Alles auswählen';

  @override
  String get addFolder => 'Ordner hinzufügen';

  @override
  String get addFolderMenu => 'Ordner hinzufügen…';

  @override
  String get renameChapter => 'Kapitel Umbenennen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get applyMetaData => 'Metadaten übernehmen';

  @override
  String get showInFinder => 'Im Finder zeigen';

  @override
  String get newProject => 'Neues Projekt';

  @override
  String get newAudioBook => 'Neues Hörbuch';

  @override
  String get fetchAndUseCover => 'Dateicover für Projekt übernehmen';

  @override
  String removeCount(int count) {
    return '$count Einträge entfernen';
  }

  @override
  String get undoMenu => 'Widerrufen';

  @override
  String get finalize => 'Fertigstellen';

  @override
  String get playFailed => 'Datei kann nicht abgespielt werden';

  @override
  String get overviewAuthor => 'Autor';

  @override
  String get overviewNarrator => 'Sprecher';

  @override
  String get importMetadata => 'Metadaten übernehmen';

  @override
  String get importMetadataFailed => 'Metadaten konnten nicht gelesen werden';
}
