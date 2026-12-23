import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/complete/level_complete.dart';
import 'package:robofix/screens/complete/world_complete.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/run_controller.dart';
import 'package:robofix/screens/level/story_sheet.dart';
import 'package:robofix/screens/level_picker/level_picker.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// From one level to the next, in the whole app.
void main() {
  late FakeStorage storage;
  setUp(() => storage = FakeStorage());
  Progress saved() => progressFromText(storage.save!);

  /// Every level is done, but not [open] or [skipped]. The [open] ones have
  /// their solution ready to run.
  void prepare({List<int> open = const [], List<int> skipped = const []}) {
    var progress = Progress(
      levels: {
        for (var n = 1; n <= 10; n++)
          if (!open.contains(n) && !skipped.contains(n)) idOf(n): const LevelProgress(isDone: true),
        for (final n in skipped) idOf(n): const LevelProgress(isSkipped: true),
      },
    );
    for (final n in open) {
      progress = withSolution(progress, n);
    }
    storage.texts[FakeStorage.saveKey] = progressToText(progress);
  }

  Future<void> runToEnd(WidgetTester tester) async {
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(Player(tester).run.state, RunState.solved);
  }

  group('the story', () {
    testWidgets('opens a new level, and any way closes it', (tester) async {
      await openApp(tester, storage: storage);
      for (final close in [
        () => tester.tap(find.text('Start')),
        () => tester.binding.handlePopRoute(),
        () => tester.tapAt(const Offset(180, 60)),
      ]) {
        await openLevelNumber(tester, 1, closeStory: false);
        expect(find.byType(StorySheet), findsOneWidget);
        expect(find.descendant(of: find.byType(StorySheet), matching: find.text('Wake up, Bolt!')), findsOneWidget);
        await close();
        await tester.pumpAndSettle();
        expect(find.byType(StorySheet), findsNothing);
        expect(find.byType(LevelScreen), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('two quick taps on Start only close it', (tester) async {
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 1, closeStory: false);
      final start = tester.getCenter(find.text('Start'));
      await tester.tapAt(start);
      await tester.tapAt(start);
      await tester.pumpAndSettle();
      expect(find.byType(LevelScreen), findsOneWidget);
      expect(Player(tester).run.state, RunState.editing);
    });

    testWidgets('is not told again when there is unfinished work', (tester) async {
      prepare(open: [5]);
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 5, closeStory: false);
      expect(find.byType(StorySheet), findsNothing);
    });

    testWidgets('changes its language while it is open', (tester) async {
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 1, closeStory: false);
      tester.platformDispatcher.localesTestValue = [const Locale('ar')];
      await tester.pumpAndSettle();
      expect(find.text('لنبدأ'), findsOneWidget);
      expect(find.byType(StorySheet), findsOneWidget);
    });
  });

  group('a solved level', () {
    testWidgets('is saved before its page opens', (tester) async {
      prepare(open: [5, 7, 8, 9, 10]);
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 5);
      await runToEnd(tester);
      expect(find.byType(LevelComplete), findsNothing);
      expect((saved().level('w1_l05').isDone, saved().level('w1_l05').isTidy), (true, true));
      expect(saved().level('w1_l05').draft, isNull);

      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      expect(find.byType(LevelComplete), findsOneWidget);
      expect(find.byType(LevelScreen), findsNothing);
      expect(find.text('Tidy code: 2 blocks'), findsOneWidget);
      expect(find.textContaining('loop'), findsOneWidget, reason: 'what was learned');
    });

    testWidgets('has no badge with more blocks than needed', (tester) async {
      prepare(open: [5]);
      final progress = saved().withLevel(
        'w1_l05',
        const LevelProgress().withDraft(
          draftOf([
            repeat('a', 5, [move('b')]),
            move('c'),
          ]),
        ),
      );
      storage.texts[FakeStorage.saveKey] = progressToText(progress);
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 5);
      await runToEnd(tester);
      await waitForPage(tester);
      expect(find.textContaining('Tidy code'), findsNothing);
      expect(saved().level('w1_l05').isTidy, isFalse);
    });

    testWidgets('has no badge when its blocks were given', (tester) async {
      prepare(open: [7]);
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 7);
      await runToEnd(tester);
      await waitForPage(tester);
      expect(find.byType(LevelComplete), findsOneWidget);
      expect(find.textContaining('Tidy code'), findsNothing);
    });

    testWidgets('Back or Reset at once keeps its page away', (tester) async {
      prepare(open: [5]);
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 5);
      await runToEnd(tester);
      await tester.tap(find.text('Reset'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(LevelScreen), findsOneWidget);

      await runToEnd(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(LevelPicker), findsOneWidget);
      expect(find.byType(LevelComplete), findsNothing);
    });
  });

  group('after a solved level', () {
    Future<void> complete(WidgetTester tester, int number) async {
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, number);
      await runToEnd(tester);
      await waitForPage(tester);
    }

    int shownLevel(WidgetTester tester) => tester.widget<LevelScreen>(find.byType(LevelScreen)).number;

    testWidgets('quick taps on Next open one level', (tester) async {
      prepare(open: [1, 2, 3]);
      await complete(tester, 1);
      final next = tester.getCenter(find.text('Next level'));
      await tester.runAsync(() async {
        await tester.tapAt(next);
        await tester.tapAt(next);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(shownLevel(tester), 2);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(LevelPicker), findsOneWidget);
    });

    testWidgets('Next and then Station map does only one of them', (tester) async {
      prepare(open: [1, 2]);
      await complete(tester, 1);
      final (next, map) = (tester.getCenter(find.text('Next level')), tester.getCenter(find.text('Station map')));
      await tester.runAsync(() async {
        await tester.tapAt(next);
        await tester.tapAt(map);
        await tester.tapAt(map);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.byType(LevelComplete), findsNothing);
      final isOnList = find.byType(LevelPicker).evaluate().isNotEmpty;
      final isInLevel = find.byType(LevelScreen).evaluate().isNotEmpty;
      expect(isOnList, isNot(isInLevel));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Replay starts fresh and without the story', (tester) async {
      prepare(open: [1]);
      await complete(tester, 1);
      await tapAndLoad(tester, find.text('Replay'));
      expect(shownLevel(tester), 1);
      expect(find.byType(StorySheet), findsNothing);
      expect(Player(tester).editor.program, loadLevel(1).starter);
    });

    testWidgets('level 10 completes the world', (tester) async {
      prepare(open: [10]);
      await complete(tester, 10);
      expect(find.text('Next level'), findsNothing);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(WorldComplete), findsOneWidget);
      await tester.tap(find.text('Station map'));
      await tester.pumpAndSettle();
      expect(find.byType(LevelPicker), findsOneWidget);
    });

    testWidgets('level 10 does not complete a world with a skipped level', (tester) async {
      prepare(open: [10], skipped: [8]);
      await complete(tester, 10);
      expect(find.text('Continue'), findsNothing);
      expect(find.text('Next level'), findsNothing);
      expect(find.text('Station map'), findsOneWidget);
    });

    testWidgets('the last missing level completes the world', (tester) async {
      prepare(open: [8]);
      await complete(tester, 8);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(WorldComplete), findsOneWidget);
    });

    testWidgets('a level that is solved again leads to the next one', (tester) async {
      prepare();
      final progress = withSolution(saved(), 8, done: true);
      storage.texts[FakeStorage.saveKey] = progressToText(progress);
      await complete(tester, 8);
      expect(find.text('Next level'), findsOneWidget);
    });

    testWidgets('the page changes its language', (tester) async {
      prepare(open: [1, 2]);
      await complete(tester, 1);
      tester.platformDispatcher.localesTestValue = [const Locale('ar')];
      await tester.pumpAndSettle();
      expect(find.byType(LevelComplete), findsOneWidget);
      expect(find.text('المستوى التالي'), findsOneWidget);
    });
  });
}
