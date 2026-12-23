import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/level/level_header.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/start/start_screen.dart';
import 'package:robofix/screens/station_map/map_place.dart';
import 'package:robofix/wiring/game_content.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// The whole app, played with real taps.
void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('all levels are played one after the other in $language', (tester) async {
      await openApp(tester, language: language);
      final text = AppText.of(tester.element(find.byType(StartScreen)));
      await openLevelNumber(tester, 1);
      for (final number in GameContent.levels) {
        expect(tester.widget<LevelHeader>(find.byType(LevelHeader)).number, number);
        if (number == 6) {
          await predictAll(tester, loadLevel(6));
          await tapAndLoad(tester, find.text(text.nextLevel));
          await closeTheStory(tester);
          continue;
        }
        if (number == 7) {
          await reorder(tester, solutionOf(loadLevel(7)));
        } else {
          await Player(tester).solve(loadLevel(number));
        }
        await waitForPage(tester);
        expect(tester.takeException(), isNull);
        if (number == GameContent.levels.last) break;
        await tapAndLoad(tester, find.text(text.nextLevel));
        await closeTheStory(tester);
      }
      await tester.tap(find.text(text.continueLabel));
      await tester.pumpAndSettle();
      expect(find.text(text.worldDone), findsOneWidget);
      await tester.tap(find.text(text.stationMap));
      await tester.pumpAndSettle();
      final places = tester.widgetList<MapPlace>(find.byType(MapPlace));
      expect(places.map((place) => place.look), List.filled(10, PlaceLook.fixed));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Android Back closes a picker, then Python, then the level', (tester) async {
    await openApp(tester, storage: FakeStorage(progressToText(fixedUpTo(7))));
    await openLevelNumber(tester, 8);
    final player = Player(tester);
    await player.add('core.if');
    await tester.tap(find.text('choose one'));
    await tester.pumpAndSettle();
    expect(find.text('If what is true?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('If what is true?'), findsNothing);

    await tester.tap(find.byTooltip('Show Python'));
    await tester.pumpAndSettle();
    expect(find.text('Your program in Python'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Your program in Python'), findsNothing);
    expect(find.byType(LevelScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsNothing);
  });

  testWidgets('leaving during a run', (tester) async {
    await openApp(tester);
    await openLevelNumber(tester, 1);
    final player = Player(tester);
    await player.build(loadLevel(1).solution!);
    await tester.tap(find.text('Run'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(LevelScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the clock and battery are light on the blue background', (tester) async {
    await openApp(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    await openLevelNumber(tester, 1);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });
}
