import 'dart:async';
import 'dart:convert';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/screens/level/level_header.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/message_card.dart';
import 'package:robofix/screens/level/room_tabs.dart';
import 'package:robofix/screens/level/run_bar.dart';
import 'package:robofix/screens/level/run_controller.dart';
import 'package:robofix/screens/level_picker/level_picker.dart';
import 'package:robofix/theme/number_style.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/app.dart';
import 'support/art.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// The app's files, with one damaged level.
class _DamagedBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => key.endsWith('w1_l03.json')
      ? ByteData.sublistView(utf8.encode('{"schemaVersion": 1, "rooms": 5}'))
      : rootBundle.load(key);
}

/// Holds back the second level until the test lets it go.
class _SlowBundle extends CachingAssetBundle {
  _SlowBundle({required this.isDamaged});

  final bool isDamaged;
  final gate = Completer<void>();

  @override
  Future<ByteData> load(String key) async {
    if (!key.endsWith('w1_l02.json')) return rootBundle.load(key);
    await gate.future;
    return isDamaged ? ByteData.sublistView(utf8.encode('{')) : rootBundle.load(key);
  }
}

void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  var backs = 0;
  setUp(() => backs = 0);

  Future<Player> open(
    WidgetTester tester,
    int number, {
    Program? program,
    String language = 'en',
    NumberStyle style = NumberStyle.western,
    Size size = const Size(360, 740),
    double textScale = 1,
    VoidCallback? onNext,
  }) async {
    tester.view.padding = FakeViewPadding(top: 24, bottom: size.width > size.height ? 24 : 48);
    await pumpPhone(
      tester,
      LevelScreen(
        content: content,
        level: loadLevel(number),
        number: number,
        program: program,
        onBack: () => backs++,
        onNext: onNext,
      ),
      language: language,
      style: style,
      size: size,
      textScale: textScale,
    );
    return Player(tester);
  }

  void expectInside(WidgetTester tester, Finder finder, Finder parent) {
    final (inner, outer) = (tester.getRect(finder), tester.getRect(parent));
    expect(outer.inflate(0.5).contains(inner.topLeft), isTrue, reason: '$inner is outside $outer');
    expect(outer.inflate(0.5).contains(inner.bottomRight), isTrue, reason: '$inner is outside $outer');
  }

  final longProgram = Program(
    body: [
      repeat('l1', 2, [move('a1'), move('a2'), move('a3')]),
      repeat('l2', 2, [move('b1'), move('b2'), move('b3')]),
      move('c1'),
      move('c2'),
    ],
  );

  group('room for everything', () {
    for (final size in const [Size(360, 640), Size(360, 740)]) {
      for (final number in [1, 2, 3, 4, 5, 7, 8, 9, 10]) {
        testWidgets('level $number on ${size.width} by ${size.height}', (tester) async {
          await open(tester, number, size: size);
          final shop = tester.getRect(find.byType(WorkshopView)).bottom;
          expect(shop, lessThanOrEqualTo(size.height * 0.4));
          expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(120));
          expect(tester.getSize(find.byType(BlockPalette)).width, size.width);
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final language in ['en', 'ar']) {
      testWidgets('a turned phone in $language has two columns', (tester) async {
        await open(tester, 10, language: language, size: const Size(740, 360));
        final map = tester.getRect(find.byType(WorkshopView));
        final program = tester.getRect(find.byType(ProgramView));
        expect(map.right < program.left, language == 'en');
        expect(map.left > program.right, language == 'ar');
        expect(map.height, greaterThanOrEqualTo(120));
        expect(program.height, greaterThanOrEqualTo(120));
        expect(tester.takeException(), isNull);
      });

      testWidgets('large text on the smallest phone in $language', (tester) async {
        final player = await open(
          tester,
          10,
          language: language,
          size: const Size(320, 640),
          textScale: 2,
          program: Program(body: [for (var i = 0; i < 8; i++) move('m$i')]),
        );
        await player.add('robot.move');
        expect(find.byType(MessageCard), findsOneWidget);
        expect(find.text(player.text.run).hitTestable(), findsOneWidget);
        expect(find.text(player.text.step).hitTestable(), findsOneWidget);
        expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(96));
        await tester.tap(find.text(player.text.run));
        await tester.pumpAndSettle();
        expect(player.run.state, RunState.failed);
        expect(find.byType(MessageCard), findsOneWidget);
        expect(find.text(player.text.reset).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Python on the smallest phone', (tester) async {
      final player = await open(tester, 10, size: const Size(320, 640), textScale: 2, program: longProgram);
      await tester.tap(find.byTooltip(player.text.showPython));
      await tester.pumpAndSettle();
      expect(find.byType(WorkshopView), findsNothing);
      expect(find.byType(RunBar), findsNothing);
      expect(find.byType(BlockPalette), findsNothing);
      expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(120));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(player.text.backToBlocks));
      await tester.pumpAndSettle();
      expect(find.byType(WorkshopView), findsOneWidget);
      expect(find.byType(RunBar), findsOneWidget);
    });
  });

  group('short windows', () {
    for (final size in const [Size(360, 480), Size(360, 400), Size(540, 360), Size(360, 320), Size(480, 320)]) {
      testWidgets('${size.width} by ${size.height} scrolls', (tester) async {
        final player = await open(tester, 10, size: size, program: loadLevel(10).solution);
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(WorkshopView)).height, greaterThanOrEqualTo(80));
        expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(120));
        expect(find.text('Run').hitTestable(), findsOneWidget);
        await player.add('robot.repair');
        expect(player.editor.program.allNodes.length, loadLevel(10).solution!.allNodes.length + 1);
        await tester.tap(find.byTooltip('Undo'));
        await tester.tap(find.text('Run'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Reset'));
        expect(player.run.state, RunState.solved);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Next is never hidden inside the message', (tester) async {
      final player = await open(tester, 1, size: const Size(360, 400), program: loadLevel(1).solution, onNext: () {});
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.solved);
      expectInside(tester, find.text('Next level'), find.byType(MessageCard));
    });

    for (final size in const [Size(640, 360), Size(568, 320), Size(740, 300)]) {
      for (final language in ['en', 'ar']) {
        testWidgets('Python with large text in $language at ${size.width} by ${size.height}', (tester) async {
          final player = await open(
            tester,
            10,
            size: size,
            textScale: 2,
            language: language,
            program: loadLevel(10).solution,
          );
          await tester.tap(find.byTooltip(player.text.showPython));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.byType(ProgramView)).height, greaterThanOrEqualTo(48));
          await tester.tap(find.text(player.text.backToBlocks));
          await tester.pumpAndSettle();
          expect(find.byType(CodePanel), findsNothing);
        });
      }
    }
  });

  group('messages', () {
    testWidgets('a full level says so until something else happens', (tester) async {
      final player = await open(tester, 5);
      for (var i = 0; i < 3; i++) {
        await player.add('robot.move');
      }
      expect(find.byType(MessageCard), findsNothing);
      await player.add('robot.move');
      expect(find.text('This level has room for 3 blocks.'), findsOneWidget);
      await player.select(player.editor.program.body.first.id);
      expect(find.byType(MessageCard), findsNothing);
    });

    testWidgets('the message counts in the chosen digits', (tester) async {
      final player = await open(
        tester,
        5,
        language: 'ar',
        style: NumberStyle.arabic,
        program: Program(body: [move('a'), move('b'), move('c')]),
      );
      await player.add('robot.move');
      expect(find.textContaining('٣'), findsOneWidget);
    });

    testWidgets('an If without a condition is shown and marked', (tester) async {
      final program = Program(
        body: [for (var i = 0; i < 5; i++) move('m$i'), mvpLibrary.specs['core.if']!.create('if')],
      );
      final player = await open(tester, 10, program: program, size: const Size(360, 640));
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(find.text('This If needs a condition.'), findsOneWidget);
      expect(player.editor.problemId, 'if');
      expectInside(tester, player.header('if'), find.byType(ProgramView));
      expect(player.run.state, RunState.editing);
    });

    testWidgets('a failure takes the place of the tools, and Reset brings them back', (tester) async {
      final player = await open(tester, 8, program: onlyRoomOneOfLevel8);
      final program = player.editor.program;
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(find.text('It works in room 1. Now make it work in room 2 too.'), findsOneWidget);
      expect(find.byType(BlockToolbar), findsNothing);
      expect(find.byType(BlockPalette), findsNothing);
      expect(tester.widget<RoomTabs>(find.byType(RoomTabs)).run.room, 1);
      expectInside(tester, player.header(player.editor.problemId!), find.byType(ProgramView));
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.byType(MessageCard), findsNothing);
      expect(find.byType(BlockToolbar), findsOneWidget);
      expect(find.byType(BlockPalette), findsOneWidget);
      expect(player.editor.program, program);
    });

    testWidgets('a screen reader hears each message, and a repeated one again', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = await open(tester, 5, program: Program(body: [move('a'), move('b'), move('c')]));
      tester.takeAnnouncements();
      await player.add('robot.move');
      const message = 'This level has room for 3 blocks.';
      expect(tester.getSemantics(find.text(message)), isSemantics(label: message, isLiveRegion: true));
      expect(tester.takeAnnouncements(), isEmpty, reason: 'the live region already speaks');
      await player.add('robot.move');
      expect(tester.takeAnnouncements().map((heard) => heard.message), [message]);
      semantics.dispose();
    });

    testWidgets('between two rooms, the player reads that the first works', (tester) async {
      final player = await open(tester, 8, program: loadLevel(8).solution);
      await tester.tap(find.text('Run'));
      while (player.run.passedRoom == null) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump();
      expect(find.text('Room 1 works. Now room 2.'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Fixed!'), findsOneWidget);
    });
  });

  group('running', () {
    testWidgets('the running block is always in view', (tester) async {
      final player = await open(tester, 10, program: longProgram, size: const Size(360, 640));
      // Everything but the walls matters here: three moves at a time fit.
      await tester.tap(find.text('Step'));
      final seen = <String>{};
      for (var i = 0; i < 12 && player.run.state != RunState.failed; i++) {
        await tester.pumpAndSettle();
        if (player.editor.activeId case final id?) {
          seen.add(id);
          expectInside(tester, player.header(id), find.byType(ProgramView));
        }
        if (player.run.state == RunState.paused) await tester.tap(find.text('Step'));
      }
      await tester.pumpAndSettle();
      expect(seen.length, greaterThan(2));
    });

    testWidgets('a double tap on Run starts one run', (tester) async {
      final player = await open(tester, 5, program: loadLevel(5).solution);
      final button = tester.getCenter(find.text('Run'));
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 100));
      expect(player.run.state, RunState.running);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tapAt(button);
      await tester.pump();
      expect(player.run.state, RunState.editing, reason: 'later, the same button is Reset');
      await tester.pumpAndSettle();
    });

    testWidgets('Step, Run and Reset while paused', (tester) async {
      final player = await open(tester, 5, program: loadLevel(5).solution);
      await tester.tap(find.text('Step'));
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.paused);
      expect(find.byTooltip('Undo'), findsNothing);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.editing);
      expect(find.byTooltip('Undo'), findsOneWidget);
      await tester.tap(find.text('Step'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.solved);
    });

    testWidgets('a double tap on Reset while paused does not undo or redo', (tester) async {
      for (final side in [-20.0, 20.0]) {
        final player = await open(tester, 5);
        for (var i = 0; i < 3; i++) {
          await player.add('robot.move');
        }
        await tester.tap(find.byTooltip('Undo'));
        await tester.pump();
        await tester.tap(find.text('Step'));
        await tester.pumpAndSettle();
        final place = tester.getCenter(find.text('Reset')) + Offset(side, 0);
        await tester.tapAt(place);
        await tester.pump(const Duration(milliseconds: 120));
        await tester.tapAt(place);
        await tester.pumpAndSettle();
        expect(player.run.state, RunState.editing);
        expect(player.editor.program.body, hasLength(2));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tapAt(place);
        await tester.pumpAndSettle();
        expect(player.editor.program.body, isNot(hasLength(2)), reason: 'later, it is Undo or Redo again');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('hiding the app ends the run and keeps the program', (tester) async {
      final player = await open(tester, 5, program: loadLevel(5).solution);
      final program = player.editor.program;
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 300));
      void become(AppLifecycleState state) => tester.binding.handleAppLifecycleStateChanged(state);
      become(AppLifecycleState.inactive);
      expect(player.run.state, RunState.running, reason: 'a notification does not hide the app');
      become(AppLifecycleState.hidden);
      become(AppLifecycleState.paused);
      become(AppLifecycleState.hidden);
      become(AppLifecycleState.inactive);
      become(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect((player.run.state, player.editor.program), (RunState.editing, program));
    });

    testWidgets('start over, Python and other rooms wait for Reset', (tester) async {
      final player = await open(tester, 8, program: loadLevel(8).solution);
      await tester.tap(find.text('Room 2'));
      await tester.pumpAndSettle();
      expect(player.run.room, 1);
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(player.run.room, 0);
      await tester.tap(find.text('Room 2'));
      await tester.tap(find.byTooltip('Start over'), warnIfMissed: false);
      await tester.tap(find.byTooltip('Show Python'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect((player.run.room, player.run.state), (0, RunState.running));
      expect(find.byType(CodePanel), findsNothing);
      expect(player.editor.program, loadLevel(8).solution);
      await tester.pumpAndSettle();
    });
  });

  group('changes around the level', () {
    for (final isRunning in [false, true]) {
      testWidgets('turning the phone ${isRunning ? 'while running' : 'while editing'} keeps everything', (
        tester,
      ) async {
        final player = await open(tester, 8, program: loadLevel(8).solution);
        await player.select('n2');
        if (isRunning) {
          await tester.tap(find.text('Step'));
          await tester.pumpAndSettle();
        } else {
          await tester.tap(find.text('Room 2'));
          await tester.pumpAndSettle();
        }
        Object state() => (
          player.editor,
          player.editor.program,
          player.editor.selectedId,
          player.run.state,
          player.run.room,
          player.workshop.scene!.bolt,
        );
        final before = state();
        for (final size in const [Size(740, 360), Size(360, 740)]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(state(), before);
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('turning the phone in the middle of a run does not disturb it', (tester) async {
      final player = await open(tester, 8, program: loadLevel(8).solution);
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 300));
      tester.view.physicalSize = const Size(740, 360);
      await tester.pump(const Duration(milliseconds: 50));
      expect(player.run.state, RunState.running);
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.solved);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the phone asks for less movement', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final player = await open(tester, 1);
      expect(player.workshop.lessMovement, isTrue);
    });
  });

  group('screen readers and fingers', () {
    testWidgets('every state has large, named buttons', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      final player = await open(tester, 8, program: onlyRoomOneOfLevel8);
      await check();
      await tester.tap(find.text('Step'));
      await tester.pumpAndSettle();
      await check();
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 300));
      await check();
      await tester.pumpAndSettle();
      expect(player.run.state, RunState.failed);
      await check();
      semantics.dispose();
    });

    testWidgets('the map of level 4 in words', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, 4);
      final map = loadLevel(4).rooms.single;
      String at(({int x, int y}) tile) => 'column ${tile.x + 1}, row ${tile.y + 1}';
      final label = tester.getSemantics(find.bySemanticsLabel(RegExp('Bolt is in'))).label;
      expect(label, contains('Bolt is in ${at(map.start)}'));
      for (final tile in map.broken) {
        expect(label, contains('Broken machine in ${at(tile)}'));
      }
      expect(label, contains('Charging dock in ${at(map.dock!)}'));
      semantics.dispose();
    });

    testWidgets('the header says the number, and a screen reader the title too', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, 1);
      expect(find.descendant(of: find.byType(LevelHeader), matching: find.text('Level 1')), findsOneWidget);
      expect(find.bySemanticsLabel('Level 1: Wake up, Bolt!'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('what a screen reader hears about blocks', () {
    testWidgets('the running block when stepping, but not in a full run', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = await open(tester, 5, program: loadLevel(5).solution);
      tester.takeAnnouncements();
      await tester.tap(find.text('Step'));
      await tester.pumpAndSettle();
      final id = player.editor.activeId!;
      expect(tester.takeAnnouncements().map((heard) => heard.message), ['Repeat 6 times. Block 1 of 1, level 1']);
      expect(tester.getSemantics(player.header(id)).label, endsWith('Running now'));
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty);
      semantics.dispose();
    });

    testWidgets('the block that failed', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = await open(tester, 8, program: onlyRoomOneOfLevel8);
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(player.editor.problemId, 'r1');
      expect(tester.getSemantics(player.header('r1')).label, 'Repair. Block 2 of 5, level 1. Look at this block');
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('It works in room 1. Now make it work in room 2 too. Repair. Block 2 of 5, level 1'),
        ),
        isSemantics(isLiveRegion: true),
      );
      expect(find.bySemanticsLabel('Room 1, done'), findsOneWidget);
      expect(find.bySemanticsLabel('Room 2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('an old issue is not repeated by looking at another room', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, 8);
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 500));
      tester.takeAnnouncements();
      await tester.tap(find.text('Room 2'));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty);
      await tester.tap(find.text('Run'));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements().map((heard) => heard.message), ['Add a block first.']);
      semantics.dispose();
    });
  });

  testWidgets('Back in the header closes Python first', (tester) async {
    await open(tester, 8);
    await tester.tap(find.byTooltip('Show Python'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect((find.byType(CodePanel).evaluate().length, backs), (0, 0));
    await tester.tap(find.byTooltip('Back'));
    expect(backs, 1);
  });

  testWidgets('quick taps on Next ask for it once', (tester) async {
    var nexts = 0;
    await open(tester, 1, program: loadLevel(1).solution, onNext: () => nexts++);
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    final next = tester.getCenter(find.text('Next level'));
    await tester.tapAt(next);
    await tester.tapAt(next);
    await tester.pumpAndSettle();
    expect(nexts, 1);
  });

  testWidgets('a damaged level stays on the list and says so', (tester) async {
    final damaged = (await tester.runAsync(() => GameContent.load(_DamagedBundle())))!;
    await pumpPhone(tester, LevelPicker(content: damaged, progress: newProgress(), onLanguage: () {}));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('level 3')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsNothing);
    expect(find.text("This level can't open."), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final isDamaged in [false, true]) {
    testWidgets('Back while a ${isDamaged ? 'damaged' : 'good'} next level loads stays on the list', (tester) async {
      final bundle = _SlowBundle(isDamaged: isDamaged);
      final slow = (await tester.runAsync(() => GameContent.load(bundle)))!;
      await pumpPhone(tester, LevelPicker(content: slow, progress: newProgress(), onLanguage: () {}));
      Future<void> letLoad() async {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const ValueKey('level 1')));
      await letLoad();
      final player = Player(tester);
      await player.solve(loadLevel(1));
      await tester.tap(find.text('Next level'));
      await tester.pump();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      bundle.gate.complete();
      await letLoad();
      expect(find.byType(LevelScreen), findsNothing);
      expect(find.byType(LevelPicker), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
