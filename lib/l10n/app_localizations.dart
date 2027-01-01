import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'AudioBook Compiler'**
  String get appTitle;

  /// No description provided for @emptyHint.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Dateien. Füge Audiodateien hinzu.'**
  String get emptyHint;

  /// No description provided for @addFiles.
  ///
  /// In de, this message translates to:
  /// **'Dateien hinzufügen'**
  String get addFiles;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get remove;

  /// No description provided for @fileMenu.
  ///
  /// In de, this message translates to:
  /// **'Ablage'**
  String get fileMenu;

  /// No description provided for @addFilesMenu.
  ///
  /// In de, this message translates to:
  /// **'Dateien hinzufügen…'**
  String get addFilesMenu;

  /// No description provided for @overviewTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get overviewTitle;

  /// No description provided for @overviewChapters.
  ///
  /// In de, this message translates to:
  /// **'Kapitel'**
  String get overviewChapters;

  /// No description provided for @overviewDuration.
  ///
  /// In de, this message translates to:
  /// **'Gesamtdauer'**
  String get overviewDuration;

  /// No description provided for @coverDropHint.
  ///
  /// In de, this message translates to:
  /// **'Cover hierher ziehen'**
  String get coverDropHint;

  /// No description provided for @noCoverHint.
  ///
  /// In de, this message translates to:
  /// **'Kein Cover'**
  String get noCoverHint;

  /// No description provided for @removeCover.
  ///
  /// In de, this message translates to:
  /// **'Cover entfernen'**
  String get removeCover;

  /// No description provided for @play.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @skipBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get skipBack;

  /// No description provided for @skipForward.
  ///
  /// In de, this message translates to:
  /// **'Vor'**
  String get skipForward;

  /// No description provided for @newProjectMenu.
  ///
  /// In de, this message translates to:
  /// **'Neues Projekt'**
  String get newProjectMenu;

  /// No description provided for @openProjectMenu.
  ///
  /// In de, this message translates to:
  /// **'Projekt öffnen…'**
  String get openProjectMenu;

  /// No description provided for @recentMenu.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt geöffnet'**
  String get recentMenu;

  /// No description provided for @clearRecentMenu.
  ///
  /// In de, this message translates to:
  /// **'Liste löschen'**
  String get clearRecentMenu;

  /// No description provided for @saveMenu.
  ///
  /// In de, this message translates to:
  /// **'Sichern'**
  String get saveMenu;

  /// No description provided for @saveAsMenu.
  ///
  /// In de, this message translates to:
  /// **'Sichern unter…'**
  String get saveAsMenu;

  /// No description provided for @untitled.
  ///
  /// In de, this message translates to:
  /// **'Hörbuch'**
  String get untitled;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @discard.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get discard;

  /// No description provided for @unsavedTitle.
  ///
  /// In de, this message translates to:
  /// **'Ungesicherte Änderungen'**
  String get unsavedTitle;

  /// No description provided for @unsavedMessage.
  ///
  /// In de, this message translates to:
  /// **'Das aktuelle Projekt hat ungesicherte Änderungen. Möchtest du sie verwerfen?'**
  String get unsavedMessage;

  /// No description provided for @openFailed.
  ///
  /// In de, this message translates to:
  /// **'Projekt konnte nicht geöffnet werden'**
  String get openFailed;

  /// No description provided for @saveFailed.
  ///
  /// In de, this message translates to:
  /// **'Projekt konnte nicht gesichert werden'**
  String get saveFailed;

  /// No description provided for @editMenu.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get editMenu;

  /// No description provided for @selectAllMenu.
  ///
  /// In de, this message translates to:
  /// **'Alles auswählen'**
  String get selectAllMenu;

  /// No description provided for @addFolder.
  ///
  /// In de, this message translates to:
  /// **'Ordner hinzufügen'**
  String get addFolder;

  /// No description provided for @addFolderMenu.
  ///
  /// In de, this message translates to:
  /// **'Ordner hinzufügen…'**
  String get addFolderMenu;

  /// No description provided for @renameChapter.
  ///
  /// In de, this message translates to:
  /// **'Kapitel Umbenennen'**
  String get renameChapter;

  /// No description provided for @rename.
  ///
  /// In de, this message translates to:
  /// **'Umbenennen'**
  String get rename;

  /// No description provided for @applyMetaData.
  ///
  /// In de, this message translates to:
  /// **'Metadaten übernehmen'**
  String get applyMetaData;

  /// No description provided for @showInFinder.
  ///
  /// In de, this message translates to:
  /// **'Im Finder zeigen'**
  String get showInFinder;

  /// No description provided for @newProject.
  ///
  /// In de, this message translates to:
  /// **'Neues Projekt'**
  String get newProject;

  /// No description provided for @newAudioBook.
  ///
  /// In de, this message translates to:
  /// **'Neues Hörbuch'**
  String get newAudioBook;

  /// No description provided for @fetchAndUseCover.
  ///
  /// In de, this message translates to:
  /// **'Dateicover für Projekt übernehmen'**
  String get fetchAndUseCover;

  /// No description provided for @removeCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Einträge entfernen'**
  String removeCount(int count);

  /// No description provided for @undoMenu.
  ///
  /// In de, this message translates to:
  /// **'Widerrufen'**
  String get undoMenu;

  /// No description provided for @finalize.
  ///
  /// In de, this message translates to:
  /// **'Fertigstellen'**
  String get finalize;

  /// No description provided for @playFailed.
  ///
  /// In de, this message translates to:
  /// **'Datei kann nicht abgespielt werden'**
  String get playFailed;

  /// No description provided for @overviewAuthor.
  ///
  /// In de, this message translates to:
  /// **'Autor'**
  String get overviewAuthor;

  /// No description provided for @overviewNarrator.
  ///
  /// In de, this message translates to:
  /// **'Sprecher'**
  String get overviewNarrator;

  /// No description provided for @importMetadata.
  ///
  /// In de, this message translates to:
  /// **'Metadaten übernehmen'**
  String get importMetadata;

  /// No description provided for @importMetadataFailed.
  ///
  /// In de, this message translates to:
  /// **'Metadaten konnten nicht gelesen werden'**
  String get importMetadataFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
