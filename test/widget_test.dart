import 'package:macos_ui/macos_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:audio_book_compiler/chapter_entry.dart';
import 'package:audio_book_compiler/filelist_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audio_book_compiler/main.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const AudioBookApp());
  await tester.pumpAndSettle();
}

final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('folgt dem Dark Mode des Systems', variant: macOS, (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.byType(FileListAlternativePage));
    expect(MacosTheme.of(context).brightness, Brightness.dark);
  });

  testWidgets('zeigt Player-Leiste mit Compile-Button', variant: macOS, (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Compile'), findsOneWidget);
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

  test('Dauer formatieren', () {
    expect(formatDuration(null), '–');
    expect(formatDuration(const Duration(seconds: 65)), '1:05');
    expect(
      formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });
}
