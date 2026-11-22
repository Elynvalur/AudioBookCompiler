// ignore: implementation_imports
import 'package:flutter/cupertino.dart';
// Only for ReorderableListView; macos_ui has no reorderable list
import 'package:flutter/material.dart' show ThemeMode;
import 'package:macos_ui/macos_ui.dart';


import 'l10n/app_localizations.dart';
import 'filelist_page.dart';

Future<void> main() async {
  await const MacosWindowUtilsConfig(
    toolbarStyle: NSWindowToolbarStyle.expanded,
  ).apply();
  runApp(const AudioBookApp());
}

class AudioBookApp extends StatelessWidget {
  const AudioBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MacosApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: MacosThemeData.light(),
      darkTheme: MacosThemeData.dark(),
      themeMode: ThemeMode.system,
      home: const FileListAlternativePage(),
    );
  }
}