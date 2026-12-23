import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/story_sheet.dart';
import 'package:robofix/screens/start/start_screen.dart';
import 'package:robofix/screens/station_map/station_map.dart';
import 'package:robofix/theme/main_button.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';

void main() {
  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('a new player goes to level 1, then back to the map and to Start', (tester) async {
    await openApp(tester);
    await tapAndLoad(tester, find.text('Play'));
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 1);
    expect(find.byType(StorySheet), findsOneWidget);
    await back(tester); // Closes the story.
    await back(tester);
    expect(find.byType(LevelScreen), findsNothing);
    expect(find.byType(StationMap), findsOneWidget);
    await back(tester);
    expect(find.byType(StationMap), findsNothing);
    expect(find.byType(StartScreen), findsOneWidget);
  });

  testWidgets('a returning player goes to the map', (tester) async {
    await openApp(tester, storage: FakeStorage(progressToText(fixedUpTo(1))));
    await tapAndLoad(tester, find.text('Play'));
    expect(find.byType(StationMap), findsOneWidget);
    expect(find.byType(LevelScreen), findsNothing);
  });

  for (final isNew in [true, false]) {
    testWidgets('two quick taps on Play open one page (${isNew ? 'new' : 'returning'} player)', (tester) async {
      await openApp(tester, storage: isNew ? null : FakeStorage(progressToText(fixedUpTo(1))));
      final play = tester.getCenter(find.text('Play'));
      await tester.runAsync(() async {
        await tester.tapAt(play);
        await tester.tapAt(play);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      if (isNew) {
        await back(tester);
        await back(tester);
      }
      expect(find.byType(StationMap), findsOneWidget);
      await back(tester);
      expect(find.byType(StationMap), findsNothing);
      expect(find.byType(StartScreen), findsOneWidget);
    });
  }

  testWidgets('damaged progress is mentioned once', (tester) async {
    const words = 'progress could not be read';
    await openApp(tester, storage: FakeStorage('{damaged'));
    expect(find.textContaining(words), findsOneWidget);
    await tapAndLoad(tester, find.text('Play'));
    await back(tester);
    await back(tester);
    await back(tester);
    expect(find.byType(StartScreen), findsOneWidget);
    expect(find.textContaining(words), findsNothing);
  });

  testWidgets('good and missing progress are not mentioned', (tester) async {
    for (final storage in [FakeStorage(), FakeStorage(progressToText(fixedUpTo(1)))]) {
      await openApp(tester, storage: storage);
      expect(tester.widget<StartScreen>(find.byType(StartScreen)).wasReset, isFalse);
    }
  });

  for (final (size, scale) in const [(Size(360, 740), 1.0), (Size(320, 640), 2.0), (Size(740, 360), 1.0)]) {
    testWidgets('the name stays on one line at $size and $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final (language, name) in [('en', 'RoboFix'), ('ar', 'روبوفيكس')]) {
        await openApp(tester, language: language, size: size);
        expect(tester.takeException(), isNull);
        final title = tester.renderObject<RenderParagraph>(find.text(name));
        final lines = title.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: name.length));
        expect(lines.map((box) => box.top).toSet(), hasLength(1), reason: language);
        expect(find.byType(MainButton).hitTestable(), findsOneWidget);
      }
    });
  }
}
