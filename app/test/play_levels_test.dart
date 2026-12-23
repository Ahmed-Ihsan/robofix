import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/main.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level_picker/level_picker.dart';

import 'support/levels.dart';
import 'support/play.dart';

/// The whole app, played with real taps.
Future<void> openApp(WidgetTester tester, {String language = 'en'}) async {
  tester.platformDispatcher.localesTestValue = [Locale(language)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view
    ..physicalSize = const Size(360, 740)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(const RoboFixApp());
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

/// Taps, and gives the level's file time to load.
Future<void> tapAndLoad(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('levels 1 to 5 are played one after the other in $language', (tester) async {
      await openApp(tester, language: language);
      await tapAndLoad(tester, find.byKey(const ValueKey('level 1')));
      for (var number = 1; number <= 5; number++) {
        final player = Player(tester);
        expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, number);
        await player.solve(loadLevel(number));
        expect(tester.takeException(), isNull);
        await tapAndLoad(tester, find.text(player.text.nextLevel));
      }
      expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 7, reason: 'level 6 comes in Task 26');
    });
  }

  testWidgets('levels 8 to 10 can be solved too', (tester) async {
    await openApp(tester);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('level 8')), 100);
    await tapAndLoad(tester, find.byKey(const ValueKey('level 8')));
    for (var number = 8; number <= 10; number++) {
      final player = Player(tester);
      await player.solve(loadLevel(number));
      final next = find.text(player.text.nextLevel);
      expect(next, number == 10 ? findsNothing : findsOneWidget);
      if (number < 10) await tapAndLoad(tester, next);
    }
  });

  testWidgets('quick taps on Next open one level, and Back leads to the list', (tester) async {
    await openApp(tester);
    await tapAndLoad(tester, find.byKey(const ValueKey('level 1')));
    final player = Player(tester);
    await player.solve(loadLevel(1));
    await tester.runAsync(() async {
      final next = tester.getCenter(find.text('Next level'));
      await tester.tapAt(next);
      await tester.tapAt(next);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 2);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsNothing);
    expect(find.byType(LevelPicker), findsOneWidget);
  });

  testWidgets('Android Back closes a picker, then Python, then the level', (tester) async {
    await openApp(tester);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('level 8')), 100);
    await tapAndLoad(tester, find.byKey(const ValueKey('level 8')));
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
    await tapAndLoad(tester, find.byKey(const ValueKey('level 1')));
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

  testWidgets('the language button changes every title', (tester) async {
    await openApp(tester);
    expect(find.text('Wake up, Bolt!'), findsOneWidget);
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    expect(find.text('Wake up, Bolt!'), findsNothing);
    expect(find.text('المستوى 1'), findsOneWidget);
  });

  testWidgets('the clock and battery are light on the blue background', (tester) async {
    await openApp(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    await tapAndLoad(tester, find.byKey(const ValueKey('level 1')));
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });
}
