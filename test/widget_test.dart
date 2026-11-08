import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:audio_book_compiler/main.dart';

void main() {
  testWidgets('zeigt leeren Zustand auf Deutsch', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const AudioBookApp());
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Dateien. Füge Audiodateien hinzu.'), findsOneWidget);
    expect(find.text('Dateien hinzufügen'), findsOneWidget);
  });

  testWidgets('zeigt leeren Zustand auf Englisch', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const AudioBookApp());
    await tester.pumpAndSettle();

    expect(find.text('No files yet. Add some audio files.'), findsOneWidget);
    expect(find.text('Add files'), findsOneWidget);
  });
}
