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
  String get fileMenu => 'File';

  @override
  String get addFilesMenu => 'Add Files…';

  @override
  String get overviewTitle => 'Title';

  @override
  String get overviewChapters => 'Chapters';

  @override
  String get overviewDuration => 'Total duration';

  @override
  String get coverDropHint => 'Drop cover here';

  @override
  String get noCoverHint => 'No Cover';

  @override
  String get removeCover => 'Remove cover';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get skipBack => 'Skip back';

  @override
  String get skipForward => 'Skip forward';

  @override
  String get newProjectMenu => 'New Project';

  @override
  String get openProjectMenu => 'Open Project…';

  @override
  String get recentMenu => 'Open Recent';

  @override
  String get clearRecentMenu => 'Clear Menu';

  @override
  String get saveMenu => 'Save';

  @override
  String get saveAsMenu => 'Save As…';

  @override
  String get untitled => 'Audiobook';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get discard => 'Discard';

  @override
  String get unsavedTitle => 'Unsaved Changes';

  @override
  String get unsavedMessage =>
      'The current project has unsaved changes. Do you want to discard them?';

  @override
  String get openFailed => 'Could not open project';

  @override
  String get saveFailed => 'Could not save project';

  @override
  String get editMenu => 'Edit';

  @override
  String get selectAllMenu => 'Select All';

  @override
  String get addFolder => 'Add folder';

  @override
  String get addFolderMenu => 'Add Folder…';

  @override
  String get renameChapter => 'Rename Chapter';

  @override
  String get rename => 'Rename';

  @override
  String get applyMetaData => 'Apply metadata';

  @override
  String get showInFinder => 'Show in Finder';

  @override
  String get newProject => 'New Project';

  @override
  String get newAudioBook => 'New Audiobook';

  @override
  String get fetchAndUseCover => 'Use chapter cover for project';

  @override
  String removeCount(int count) {
    return 'Remove $count Items';
  }

  @override
  String get undoMenu => 'Undo';

  @override
  String get finalize => 'Finalize';

  @override
  String get playFailed => 'Cannot play file';

  @override
  String get overviewAuthor => 'Author';

  @override
  String get overviewNarrator => 'Narrator';

  @override
  String get importMetadata => 'Import Metadata';

  @override
  String get importMetadataFailed => 'Could not read metadata';
}
