import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audio_book_compiler/main.dart';

Finder macosIcon(IconData icon) =>
    find.byWidgetPredicate((w) => w is MacosIcon && w.icon == icon);

// Second settle: loading the recent list rebuilds the menu bar
Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const AudioBookApp());
  await tester.pumpAndSettle();
  await tester.pumpAndSettle();
}

PlatformMenuItem? findMenuItem(List<PlatformMenuItem> items, String label) {
  for (final item in items) {
    if (item.label == label) return item;
    final children = switch (item) {
      PlatformMenu m => m.menus,
      PlatformMenuItemGroup g => g.members,
      _ => const <PlatformMenuItem>[],
    };
    final found = findMenuItem(children, label);
    if (found != null) return found;
  }
  return null;
}

final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('zeigt leeren Zustand auf Deutsch', variant: macOS, (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);

    expect(
      find.text('Noch keine Dateien. Füge Audiodateien hinzu.'),
      findsOneWidget,
    );
  });

  testWidgets('zeigt leeren Zustand auf Englisch', variant: macOS, (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);

    expect(find.text('No files yet. Add some audio files.'), findsOneWidget);
  });

  testWidgets('zeigt Übersicht mit Cover-Feld', variant: macOS, (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);

    expect(find.text('Cover hierher ziehen'), findsOneWidget);
    expect(find.text('Kapitel'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('folgt dem Dark Mode des Systems', variant: macOS, (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.byType(FileListPage));
    expect(MacosTheme.of(context).brightness, Brightness.dark);
  });

  test('Listenauswahl: Klick, ⌘-Klick, Shift-Klick', () {
    final items = ['a', 'b', 'c', 'd'];
    var (sel, anchor) = nextSelection<String>(items, {}, null, 1);
    expect(sel, {'b'});
    (sel, anchor) = nextSelection(items, sel, anchor, 3, toggle: true);
    expect(sel, {'b', 'd'});
    (sel, anchor) = nextSelection(items, sel, anchor, 1, toggle: true);
    expect(sel, {'d'});
    (sel, anchor) = nextSelection(items, sel, anchor, 0, shift: true);
    // The anchor is the last clicked 'b'
    expect(sel, {'a', 'b'});
    expect(anchor, 'b');
    (sel, anchor) = nextSelection(items, sel, anchor, 3, shift: true);
    expect(sel, {'b', 'c', 'd'});
  });

  testWidgets('kein Überlauf bei kleinem Fenster', variant: macOS, (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    expect(tester.takeException(), isNull);
  });

  test('natürliche Sortierung', () {
    final names = ['Track 10.mp3', 'track 2.mp3', 'Track 1.mp3', 'Intro.mp3'];
    names.sort(naturalCompare);
    expect(names, ['Intro.mp3', 'Track 1.mp3', 'track 2.mp3', 'Track 10.mp3']);
  });

  testWidgets(
    'Projekt laden, per Long-Press umbenennen, per Kontextmenü entfernen',
    variant: macOS,
    (tester) async {
      final dir = Directory.systemTemp.createTempSync('abc_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final project = File('${dir.path}/test.abproj')
        ..writeAsStringSync(
          jsonEncode({
            'files': ['/x/a.mp3', '/x/b.mp3'],
            'titles': ['Kapitel Eins', null],
          }),
        );
      SharedPreferences.setMockInitialValues({
        'recentProjects': [project.path],
      });
      await pumpApp(tester);

      final bar = tester.widget<PlatformMenuBar>(find.byType(PlatformMenuBar));
      final recent = findMenuItem(bar.menus, 'test.abproj')!;
      recent.onSelected!();
      await tester.pumpAndSettle();

      expect(find.text('Kapitel Eins'), findsOneWidget);
      expect(find.text('b'), findsOneWidget);

      await tester.longPress(find.text('b'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Kapitel Zwei');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Kapitel Zwei'), findsOneWidget);
      expect(find.text('b'), findsNothing);

      // Tab jumps from the first to the second chapter and commits the name
      await tester.longPress(find.text('Kapitel Eins'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Eins neu');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Eins neu'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Kapitel Zwei',
      );
      // On the last chapter, Tab stays in the field
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsNothing);

      // ↓ without a selection selects the first row, ⇧↓ extends to both
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eins neu'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Remove 2 Items'), findsOneWidget);
      await tester.tapAt(const Offset(5, 300));
      await tester.pumpAndSettle();

      // ↑ moves back from the second to the first row; only that one is selected
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eins neu'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Eins neu'), findsNothing);
      expect(find.text('Kapitel Zwei'), findsOneWidget);

      // Ctrl+Z restores the removed entry and selects it
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Eins neu'), findsOneWidget);

      // ⌫ removes the selection
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(find.text('Eins neu'), findsNothing);
      expect(find.text('Kapitel Zwei'), findsOneWidget);
      // The menu bar is rebuilt after opening (recent list)
      await tester.pumpAndSettle();
    },
  );

  test('Dauer formatieren', () {
    expect(formatDuration(null), '–');
    expect(formatDuration(const Duration(seconds: 65)), '1:05');
    expect(
      formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  testWidgets('Buchtitel per Klick umbenennen', variant: macOS, (tester) async {
    await pumpApp(tester);
    expect(find.text('Finalize'), findsOneWidget);

    await tester.tap(find.text('—').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Der Stein der Weisen');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Der Stein der Weisen'), findsOneWidget);
  });
}
