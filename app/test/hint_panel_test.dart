import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/level/hint_panel.dart';
import 'package:robofix/screens/level/level_header.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/run_controller.dart';
import 'package:robofix/screens/predict/predict_screen.dart';
import 'package:robofix/theme/main_button.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// Hints in the whole app.
void main() {
  late FakeStorage storage;
  Progress saved() => progressFromText(storage.save!);

  /// The levels before [number] are fixed, and [hints] of its hints are open.
  void prepare(int number, {int hints = 0, Map<String, Object?>? draft}) => storage = FakeStorage(
    progressToText(
      Progress(
        levels: {
          for (var n = 1; n < number; n++) idOf(n): const LevelProgress(isDone: true),
          idOf(number): LevelProgress(hintsShown: hints, draft: draft),
        },
      ),
    ),
  );

  Future<Player> open(WidgetTester tester, int number, {int hints = 0, Map<String, Object?>? draft}) async {
    prepare(number, hints: hints, draft: draft);
    await openApp(tester, storage: storage);
    await openLevelNumber(tester, number);
    return Player(tester);
  }

  bool glows(WidgetTester tester) => tester.widget<LevelHeader>(find.byType(LevelHeader)).isHintReady;

  Future<void> openHints(WidgetTester tester) async {
    await tester.tap(find.byTooltip(glows(tester) ? 'Hint. A new hint can help' : 'Hint'));
    await tester.pumpAndSettle();
    expect(find.byType(HintPanel), findsOneWidget);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // The second half of a double tap is ignored, so take a moment.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 420)));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> skip(WidgetTester tester) async {
    await tapText(tester, 'Skip for now');
    // The next level is loaded after the panel has closed.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> fail(WidgetTester tester) async {
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(Player(tester).run.state, RunState.failed);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Reset'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HintPanel), findsNothing);
  }

  testWidgets('the button is marked after two failed runs, until the next hint', (tester) async {
    await open(tester, 2, draft: draftOf([move('a')]));
    await fail(tester);
    expect(glows(tester), isFalse);
    await fail(tester);
    expect(glows(tester), isTrue);
    await openHints(tester);
    expect(find.text('Hint 1 of 3'), findsOneWidget);
    await close(tester);
    expect(glows(tester), isFalse);
    await fail(tester);
    await fail(tester);
    expect(glows(tester), isTrue);
    await openHints(tester);
    await tapText(tester, 'Bigger hint');
    await tapText(tester, 'Bigger hint');
    expect(find.text('Hint 3 of 3'), findsOneWidget);
    expect(find.text('Bigger hint'), findsNothing);
    expect(find.text('Skip for now'), findsNothing);
    await close(tester);
    await fail(tester);
    await fail(tester);
    expect(glows(tester), isFalse);
  });

  testWidgets('a program that cannot start is no failed run', (tester) async {
    await open(tester, 1);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(glows(tester), isFalse);
  });

  testWidgets('quick taps open one panel, one bigger hint, and close only the panel', (tester) async {
    await open(tester, 2);
    final bulb = tester.getCenter(find.byTooltip('Hint'));
    await tester.tapAt(bulb);
    await tester.tapAt(bulb);
    await tester.pumpAndSettle();
    // Two sheets would leave one behind.
    final bigger = tester.getCenter(find.text('Bigger hint'));
    await tester.tapAt(bigger);
    await tester.tapAt(bigger);
    await tester.pumpAndSettle();
    expect(find.text('Hint 2 of 3'), findsOneWidget);
    final tryIt = tester.getCenter(find.text('Try it'));
    await tester.tapAt(tryIt);
    await tester.tapAt(tryIt);
    await tester.pumpAndSettle();
    expect(find.byType(HintPanel), findsNothing);
    expect(find.byType(LevelScreen), findsOneWidget);
  });

  testWidgets('the last examples are shown and cannot be tapped', (tester) async {
    for (final number in [1, 2, 3, 5, 8, 9, 10]) {
      await open(tester, number, hints: 3);
      await openHints(tester);
      expect(find.byType(ProgramPicture), findsOneWidget, reason: 'level $number');
      if (number != 1 && number != 2 && number != 3) expect(find.text('?'), findsOneWidget);
      await tapText(tester, 'Try it');
      expect(Player(tester).editor.program, loadLevel(number).starter);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('level 4 marks the wrong block', (tester) async {
    final player = await open(tester, 4, hints: 3);
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    await openHints(tester);
    await tapText(tester, 'Try it');
    expect((player.run.state, player.editor.problemId), (RunState.editing, 'n4'));
    final (block, view) = (tester.getRect(player.header('n4')), tester.getRect(find.byType(ProgramView)));
    expect(view.contains(block.topLeft) && view.contains(block.bottomRight), isTrue, reason: '$block in $view');
  });

  testWidgets('level 4 without that block only shows the words', (tester) async {
    final player = await open(tester, 4, hints: 3, draft: draftOf([move('n1')]));
    await openHints(tester);
    await tapText(tester, 'Try it');
    expect(player.editor.problemId, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('level 7 places two blocks as one step', (tester) async {
    final player = await open(tester, 7, hints: 3);
    await player.select('n6');
    await player.touch(find.byTooltip('Move up'));
    final before = player.editor.program;
    await openHints(tester);
    await close(tester);
    expect(player.editor.program, before);
    await openHints(tester);
    await tapText(tester, 'Try it');
    final inside = player.editor.program.find('n1')!.bodies['body']!;
    expect(inside.take(2).map((node) => node.id).join(' '), 'n4 n5');
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(player.editor.program, before);
  });

  testWidgets('level 6 shows Bolt on its way', (tester) async {
    prepare(6, hints: 3);
    await openApp(tester, storage: storage);
    await openLevelNumber(tester, 6);
    for (final round in loadLevel(6).rounds) {
      await openHints(tester);
      await tapText(tester, 'Try it');
      final scene = tester.widget<WorkshopView>(find.byType(WorkshopView)).controller.scene!;
      expect((scene.bolt, scene.facing), (round.hintAt.tile, round.hintAt.facing));
      await tester.tap(floor(round.answer));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check my answer'));
      await tester.pump();
      expect(tester.widget<LevelHeader>(find.byType(LevelHeader)).onHint, isNull);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('wrong answers in level 6 count', (tester) async {
    prepare(6, hints: 3);
    await openApp(tester, storage: storage);
    await openLevelNumber(tester, 6);
    await tester.tap(floor((x: 4, y: 0)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();
    await openHints(tester);
    await skip(tester);
    expect(find.byType(PredictScreen), findsNothing);
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 7);
    expect(saved().level('w1_l06').isSkipped, isTrue);
  });

  testWidgets('a hint pauses a run, and closing it leaves it paused', (tester) async {
    final player = await open(tester, 5, draft: draftOf(loadLevel(5).solution!.body));
    await tester.tap(find.text('Run'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Hint'));
    await tester.pumpAndSettle();
    expect(player.run.state, RunState.paused);
    await close(tester);
    expect(player.run.state, RunState.paused);
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(player.run.state, RunState.solved);
    expect(tester.widget<LevelHeader>(find.byType(LevelHeader)).onHint, isNull);
  });

  testWidgets('skipping opens the next level and does not fix this one', (tester) async {
    await open(tester, 3, hints: 3, draft: draftOf([move('a')]));
    await openHints(tester);
    expect(find.text('Skip for now'), findsNothing);
    await close(tester);
    await fail(tester);
    await openHints(tester);
    await skip(tester);
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 4);
    expect((saved().level('w1_l03').isDone, saved().level('w1_l03').isSkipped), (false, true));
    // The work is still there when the player comes back.
    await closeTheStory(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await openLevelNumber(tester, 3);
    expect(Player(tester).editor.program.body.single.type, 'robot.move');
  });

  testWidgets('level 10 cannot be skipped', (tester) async {
    await open(tester, 10, hints: 3, draft: draftOf([move('a')]));
    await fail(tester);
    await openHints(tester);
    expect(find.text('Skip for now'), findsNothing);
  });

  testWidgets('opened hints are remembered, also when the panel is open', (tester) async {
    await open(tester, 2);
    await openHints(tester);
    await tapText(tester, 'Bigger hint');
    await tester.pump(const Duration(milliseconds: 600));
    expect(saved().level('w1_l02').hintsShown, 2);
    await openApp(tester, storage: storage);
    await openLevelNumber(tester, 2);
    await openHints(tester);
    expect(find.text('Hint 2 of 3'), findsOneWidget);
  });

  testWidgets('the panel changes its language', (tester) async {
    await open(tester, 8, hints: 3);
    await openHints(tester);
    tester.platformDispatcher.localesTestValue = [const Locale('ar')];
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(HintPanel), matching: find.text('تقدّم')), findsOneWidget);
    expect(find.byType(MainButton).hitTestable(), findsOneWidget);
  });
}
