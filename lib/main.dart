import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

void main() {
  runApp(const AudioBookApp());
}

class AudioBookApp extends StatelessWidget {
  const AudioBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const FileListPage(),
    );
  }
}

class FileListPage extends StatefulWidget {
  const FileListPage({super.key});

  @override
  State<FileListPage> createState() => _FileListPageState();
}

class _FileListPageState extends State<FileListPage> {
  final List<XFile> _files = [];

  static const _audioTypes = XTypeGroup(
    label: 'Audio',
    extensions: ['mp3', 'm4a', 'm4b', 'aac', 'wav', 'flac', 'ogg'],
  );

  Future<void> _addFiles() async {
    final picked = await openFiles(acceptedTypeGroups: [_audioTypes]);
    if (picked.isEmpty) return;
    setState(() => _files.addAll(picked));
  }

  Set<String> get _duplicatePaths {
    final seen = <String>{};
    return {for (final f in _files) if (!seen.add(f.path)) f.path};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final duplicates = _duplicatePaths;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: _files.isEmpty
          ? Center(child: Text(l10n.emptyHint))
          : ReorderableListView.builder(
              itemCount: _files.length,
              onReorderItem: (oldIndex, newIndex) => setState(
                () => _files.insert(newIndex, _files.removeAt(oldIndex)),
              ),
              itemBuilder: (context, i) => ListTile(
                // ObjectKey statt Pfad: dieselbe Datei darf mehrfach in der Liste stehen
                key: ObjectKey(_files[i]),
                tileColor: duplicates.contains(_files[i].path)
                    ? Theme.of(context).colorScheme.errorContainer
                    : null,
                leading: Text('${i + 1}'),
                title: Text(_files[i].name),
                subtitle: Text(
                  duplicates.contains(_files[i].path)
                      ? l10n.duplicateSubtitle(_files[i].path)
                      : _files[i].path,
                ),
                trailing: Padding(
                  // Abstand zum Zieh-Griff, den ReorderableListView rechts einblendet
                  padding: const EdgeInsets.only(right: 32),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.remove,
                    onPressed: () => setState(() => _files.removeAt(i)),
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFiles,
        icon: const Icon(Icons.add),
        label: Text(l10n.addFiles),
      ),
    );
  }
}
