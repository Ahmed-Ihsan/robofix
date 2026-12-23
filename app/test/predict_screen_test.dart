import 'package:block_editor/block_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/complete/level_complete.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/run_controller.dart';
import 'package:robofix/screens/predict/predict_screen.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/theme/number_style.dart';
import 'package:robofix/wiring/game_content.dart';
import 'package:robot_world/robot_world.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/art.dart';
import 'support/levels.dart';
import 'support/play.dart';

void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));
  final level = loadLevel(6);
  final first = level.rounds.first;
  const wrong = (x: 4, y: 0);

  Future<void> open(
    WidgetTester tester, {
    String language = 'en',
    Size size = const Size(360, 740),
    double textScale = 1,
    NumberStyle style = NumberStyle.western,
  }) async {
    tester.view.padding = FakeViewPadding(top: 24, bottom: size.width > size.height ? 24 : 48);
    await pumpPhone(
      tester,
      PredictScreen(content: content, level: level, number: 6, onBack: () {}),
      language: language,
      size: size,
      textScale: textScale,
      style: style,
    );
  }

  Tile boltOf(WidgetTester tester) => tester.widget<WorkshopView>(find.byType(WorkshopView)).controller.scene!.bolt;
  bool canCheck(WidgetTester tester) => tester.widget<MainButton>(find.byType(MainButton)).onPressed != null;

  testWidgets('a wrong and a right answer', (tester) async {
    await open(tester);
    expect(find.text('Round 1 of 3'), findsOneWidget);
    expect(canCheck(tester), isFalse);
    await tester.tap(floor(wrong));
    await tester.pumpAndSettle();
    expect(canCheck(tester), isTrue);
    await tester.tap(find.text('Check my answer'));
    await tester.pump();
    expect(canCheck(tester), isFalse);
    await tester.tap(floor(first.answer), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(boltOf(tester), isNot(first.answer));

    // Six commands and two loops, and then the message.
    for (var i = 0; i < 60 && find.text('Continue').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Bolt stopped somewhere else. Watch the path again.'), findsOneWidget);
    expect(boltOf(tester), first.answer);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 500));
    expect(boltOf(tester), isNot(first.answer), reason: 'the path runs again');
    await tester.pumpAndSettle();
    expect(boltOf(tester), first.answer);

    final next = tester.getCenter(find.text('Continue'));
    await tester.tapAt(next);
    await tester.tapAt(next);
    await tester.pumpAndSettle();
    expect(find.text('Round 1 of 3'), findsOneWidget);
    expect(canCheck(tester), isFalse, reason: 'nothing is picked in the new round');
    expect(tester.widget<ProgramView>(find.byType(ProgramView)).controller.program, level.rounds[1].program);
  });

  testWidgets('Continue works while the path runs again', (tester) async {
    await open(tester);
    await tester.tap(floor(wrong));
    await tester.pump();
    await tester.tap(find.text('Check my answer'));
    for (var i = 0; i < 60 && find.text('Continue').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(boltOf(tester), level.rooms.single.start);
    expect(find.text('Where will Bolt stop?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hiding the app while Bolt moves', (tester) async {
    await open(tester);
    await tester.tap(floor(first.answer));
    await tester.pump();
    await tester.tap(find.text('Check my answer'));
    await tester.pump(const Duration(milliseconds: 900));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(boltOf(tester), level.rooms.single.start);
    expect((find.text('Round 1 of 3').evaluate().length, canCheck(tester)), (1, true));
  });

  testWidgets('taps on the program change nothing', (tester) async {
    await open(tester);
    final editor = tester.widget<ProgramView>(find.byType(ProgramView)).controller;
    await tester.tap(find.byKey(const ValueKey('header n2')));
    await tester.tap(find.textContaining('2').last);
    await tester.pumpAndSettle();
    expect((editor.selectedId, editor.program), (null, first.program));
    expect(find.text('How many times?'), findsNothing);
  });

  testWidgets('Python opens, and Back closes it first', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Show Python'));
    await tester.pumpAndSettle();
    expect(find.byType(CodePanel), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(CodePanel), findsNothing);
    expect(find.byType(WorkshopView), findsOneWidget);
  });

  testWidgets('a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(find.bySemanticsLabel(RegExp(r'^Column \d, row \d$')), findsNWidgets(20));
    await tester.tap(floor(first.answer));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.bySemanticsLabel('Column 3, row 4')), isSemantics(isSelected: true));
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.bySemanticsLabel('Yes! Bolt stops here.')), isSemantics(isLiveRegion: true));
    semantics.dispose();
  });

  for (final language in ['en', 'ar']) {
    for (final (size, scale) in const [
      (Size(360, 640), 1.0),
      (Size(740, 360), 1.0),
      (Size(320, 640), 2.0),
      (Size(568, 320), 2.0),
      (Size(360, 400), 1.0),
    ]) {
      testWidgets('fits in $language at $size and $scale', (tester) async {
        await open(tester, language: language, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        final (corner, below) = (tester.getRect(floor((x: 0, y: 0))), tester.getRect(floor((x: 0, y: 1))));
        expect(corner.left, lessThan(tester.getRect(floor((x: 1, y: 0))).left), reason: 'never mirrored');
        expect(corner.top, lessThan(below.top));
        if (size.height > 320) expect(corner.width, greaterThanOrEqualTo(48));
        expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(96));

        await tester.ensureVisible(floor(wrong));
        await tester.pumpAndSettle();
        await tester.tap(floor(wrong));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(MainButton).hitTestable());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(MainButton).hitTestable(), findsOneWidget);
        await tester.tap(find.byType(MainButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('pictures in $language', (tester) async {
      await open(tester, language: language);
      Future<void> compare(String name) =>
          expectLater(find.byType(PredictScreen), matchesGoldenFile('goldens/predict_${name}_$language.png'));
      await tester.tap(floor(first.answer));
      await tester.pumpAndSettle();
      await compare('picked');
      await tester.tap(find.byType(MainButton));
      await tester.pumpAndSettle();
      await compare('right');
      await tester.tap(find.byType(MainButton));
      await tester.pumpAndSettle();
      await tester.tap(floor(wrong));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MainButton));
      await tester.pumpAndSettle();
      await compare('wrong');
      await open(tester, language: language, size: const Size(740, 360));
      await compare('wide');
    });
  }

  testWidgets('level 6 in the app is saved before Continue, and has no badge', (tester) async {
    final storage = FakeStorage(
      progressToText(Progress(levels: {for (var n = 1; n <= 5; n++) idOf(n): const LevelProgress(isDone: true)})),
    );
    await openApp(tester, storage: storage);
    await openLevelNumber(tester, 6);
    for (final round in level.rounds) {
      await tester.tap(floor(round.answer));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check my answer'));
      await tester.pumpAndSettle();
      if (round == level.rounds.last) expect(progressFromText(storage.save!).level('w1_l06').isDone, isTrue);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
    expect(find.byType(LevelComplete), findsOneWidget);
    expect(find.textContaining('Tidy'), findsNothing);
    await tapAndLoad(tester, find.text('Next level'));
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 7);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('level 4 is solved by one new direction, and level 7 by moving, in $language', (tester) async {
      Future<Player> openLevel(int number) async {
        await tester.pumpWidget(const SizedBox());
        await pumpPhone(
          tester,
          LevelScreen(content: content, level: loadLevel(number), number: number, onBack: () {}),
          language: language,
        );
        return Player(tester);
      }

      final four = await openLevel(4);
      await four.select('n4');
      await tester.tap(find.byTooltip(four.text.changeDirection));
      await tester.pumpAndSettle();
      await tester.tap(find.text(four.text.run));
      await tester.pumpAndSettle();
      expect(four.run.state, RunState.solved);

      final seven = await openLevel(7);
      expect(find.byTooltip(seven.text.copy), findsNothing);
      expect(find.byTooltip(seven.text.delete), findsNothing);
      await reorder(tester, solutionOf(loadLevel(7)));
    });
  }
}
