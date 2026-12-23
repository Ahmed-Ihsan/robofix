import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:execution_engine/execution_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/screens/level/bolt_speed.dart';
import 'package:robofix/screens/level/run_controller.dart';

import 'support/art.dart';
import 'support/levels.dart';

/// A level with everything that takes part in a run.
class Table {
  Table(this.level, {Program? program, Map<String, BlockExecutor>? executors})
    : editor = editorFor(level, program),
      workshop = WorkshopController() {
    run = RunController(level: level, editor: editor, workshop: workshop, executors: executors);
    editor.addListener(() {
      final id = editor.activeId;
      if (editor.activeSerial == _serial) return;
      _serial = editor.activeSerial;
      if (id != null) active.add(id);
    });
    addTearDown(() {
      if (!isDisposed) run.dispose();
      workshop.dispose();
      editor.dispose();
    });
  }

  final Level level;
  final EditorController editor;
  final WorkshopController workshop;
  late final RunController run;
  bool isDisposed = false;
  int _serial = 0;

  /// Every block that was shown as running, in order.
  final active = <String>[];

  ({int x, int y}) get bolt => workshop.scene!.bolt;
  ({int x, int y}) get start => level.rooms.first.start;

  /// Lets a run without a view go on until it stops by itself.
  Future<void> finish() async {
    for (var i = 0; i < 5000 && run.state == RunState.running; i++) {
      await Future<void>.value();
    }
    await pumpEventQueue();
  }
}

LevelRunner runnerFor(Level level, Program program) =>
    LevelRunner(level: level, program: program, executors: mvpLibrary.executors);

class _Broken implements BlockExecutor {
  const _Broken();

  @override
  Outcome resume(Frame frame) => throw StateError('broken on purpose');
}

void main() {
  group('without a view', () {
    for (final number in [1, 2, 3, 4, 5, 7, 8, 9, 10]) {
      test('the solution of level $number solves it', () async {
        final level = loadLevel(number);
        final table = Table(level, program: level.solution)..run.run();
        await table.finish();
        expect(table.run.state, RunState.solved);
        expect(table.run.room, level.rooms.length - 1);
        expect(table.editor.isLocked, isTrue);
        expect(table.editor.activeId, isNull);
        expect(table.bolt, level.rooms.last.dock);
      });
    }

    for (final number in [4, 7]) {
      test('the starter of level $number fails like the level itself says', () async {
        final level = loadLevel(number);
        final runner = runnerFor(level, level.starter);
        LevelEvent? last;
        while (!runner.isOver) {
          last = runner.step().last;
        }
        final wanted = (last! as LevelFailed).failure;
        final table = Table(level)..run.run();
        await table.finish();
        expect(table.run.state, RunState.failed);
        expect(table.run.failure!.message, wanted.message);
        expect(table.run.failure!.room, wanted.room);
        expect(table.editor.problemId, wanted.nodeId);
      });
    }

    test('an empty program does not start', () {
      final table = Table(loadLevel(1))..run.run();
      expect(table.run.state, RunState.editing);
      expect(table.run.issue!.kind, IssueKind.emptyProgram);
      expect(table.editor.isLocked, isFalse);
      table.editor.addFromPalette('robot.move');
      expect(table.run.issue, isNull);
    });

    test('an If without a condition is marked, also for Step', () {
      final table = Table(loadLevel(8));
      table.editor
        ..addFromPalette('robot.move')
        ..addFromPalette('core.if');
      final id = table.editor.selectedId;
      for (final start in [table.run.run, table.run.step]) {
        table.editor.select(null);
        start();
        expect(table.run.state, RunState.editing);
        expect(table.run.issue, ProgramIssue(IssueKind.emptyCondition, id));
        expect(table.editor.problemId, id);
      }
      table.editor.select(id);
      expect(table.run.issue, isNotNull, reason: 'looking at the block does not solve it');
      table.editor.deleteSelected();
      expect(table.run.issue, isNull);
    });

    test('Step runs one block at a time', () async {
      final table = Table(loadLevel(1), program: Program(body: [move('a'), move('b')]))..run.step();
      await pumpEventQueue();
      expect((table.run.state, table.active.join(), table.bolt.x), (RunState.paused, 'a', 1));
      expect(table.editor.activeId, 'a', reason: 'the player sees which block has just run');
      table.run.step();
      await pumpEventQueue();
      expect(table.active, ['a', 'b']);
    });

    test('a bump marks the block and the tile', () async {
      final table = Table(loadLevel(1), program: Program(body: [for (final id in 'abcd'.split('')) move(id)]))
        ..run.run();
      await table.finish();
      expect(table.run.failure!.message, FailureMessage.bumped);
      final wanted = table.run.failure!.nodeId;
      expect((table.editor.problemId, table.editor.activeId), (wanted, null));
      expect(table.workshop.scene!.problem, table.bolt);
    });

    test('unfinished work marks no tile', () async {
      final table = Table(loadLevel(2), program: Program(body: [move('a')]))..run.run();
      await table.finish();
      expect(table.run.failure!.message, FailureMessage.repairsLeft);
      expect(table.workshop.scene!.problem, isNull);
    });

    test('a program for room 1 only fails in room 2', () async {
      final table = Table(loadLevel(8), program: onlyRoomOneOfLevel8)..run.run();
      await table.finish();
      expect(table.run.state, RunState.failed);
      expect((table.run.room, table.run.failure!.message), (1, FailureMessage.otherRoom));
      expect(table.run.passedRoom, isNull);
      table.run.reset();
      expect((table.run.room, table.run.failure), (0, null));
      expect(table.workshop.scene!.map, table.level.rooms.first);
    });

    test('stepping stops at the end of a room, then opens the next', () async {
      final table = Table(loadLevel(8), program: loadLevel(8).solution);
      while (table.run.passedRoom == null) {
        table.run.step();
        await pumpEventQueue();
      }
      expect((table.run.state, table.run.room, table.run.passedRoom), (RunState.paused, 0, 0));
      table.run.step();
      await pumpEventQueue();
      expect((table.run.room, table.run.passedRoom), (1, null));
      expect(table.bolt, table.level.rooms[1].start);
    });

    test('another room can be looked at while editing only', () async {
      final level = loadLevel(8);
      final table = Table(level, program: level.solution)..run.previewRoom(1);
      expect((table.run.room, table.workshop.scene!.map), (1, level.rooms[1]));
      table.run.previewRoom(7);
      expect(table.run.room, 1);
      table.run.step();
      expect((table.run.room, table.workshop.scene!.map), (0, level.rooms[0]));
      table.run.previewRoom(1);
      expect(table.run.room, 0);
    });

    test('an interruption stops only what is going on', () async {
      final level = loadLevel(1);
      final table = Table(level, program: level.solution)..run.interrupt();
      expect(table.run.state, RunState.editing);
      table.run.step();
      await pumpEventQueue();
      table.run.interrupt();
      expect((table.run.state, table.bolt, table.editor.isLocked), (RunState.editing, table.start, false));
      table.run
        ..run()
        ..interrupt();
      expect(table.run.state, RunState.editing);
      table.run.run();
      await table.finish();
      table.run.interrupt();
      expect(table.run.state, RunState.solved);
      table.run.reset();
      expect((table.run.state, table.editor.program), (RunState.editing, level.solution));
    });

    test('Run, Step and a finished level', () async {
      final level = loadLevel(1);
      final table = Table(level, program: level.solution)..run.run();
      await table.finish();
      final active = table.active.length;
      table.run
        ..run()
        ..step();
      await table.finish();
      expect((table.run.state, table.active.length), (RunState.solved, active));
    });

    test('a block that breaks ends the run and keeps the program', () async {
      final level = loadLevel(1);
      final table = Table(
        level,
        program: level.solution,
        executors: {...mvpLibrary.executors, 'robot.move': const _Broken()},
      )..run.run();
      await table.finish();
      expect(table.run.failure!.message, FailureMessage.internalError);
      expect(table.editor.program, level.solution);
    });
  });

  group('with a view', () {
    late VectorArt art;
    setUpAll(() async => art = await loadArt());

    Future<Table> open(WidgetTester tester, Level level, Program program) async {
      final table = Table(level, program: program);
      await pumpPhone(
        tester,
        Center(
          child: WorkshopView(controller: table.workshop, art: art, describe: (_, _) => ''),
        ),
      );
      return table;
    }

    Program moves(int count) => Program(body: [for (var i = 0; i < count; i++) move('m$i')]);

    /// The first pump starts the animation, the second lets it go on.
    Future<void> pass(WidgetTester tester, int milliseconds) async {
      await tester.pump();
      await tester.pump(Duration(milliseconds: milliseconds));
      await tester.pump();
    }

    testWidgets('tapping Run twice runs once', (tester) async {
      final level = loadLevel(1);
      final table = await open(tester, level, level.solution!);
      table.run
        ..run()
        ..run();
      await pass(tester, 200);
      table.run.run();
      await tester.pumpAndSettle();
      expect(table.active, [for (final node in level.solution!.allNodes) node.id]);
      expect(table.run.state, RunState.solved);
    });

    for (final (speed, move, highlight) in [
      (BoltSpeed.slow, 700, 350),
      (BoltSpeed.normal, 400, 200),
      (BoltSpeed.fast, 180, 90),
    ]) {
      testWidgets('${speed.name}: a move takes $move ms and a highlight $highlight ms', (tester) async {
        final table = await open(tester, loadLevel(5), Program(body: [repeat('l', 2, moves(1).body)]));
        table.run
          ..speed = speed
          ..run();
        await tester.pump();
        expect(table.active, ['l']);
        await tester.pump(Duration(milliseconds: highlight - 5));
        expect(table.active, ['l']);
        await tester.pump(const Duration(milliseconds: 6));
        expect(table.active, ['l', 'm0']);
        await tester.pump();
        await tester.pump(Duration(milliseconds: move - 5));
        expect(table.active, hasLength(2));
        await tester.pump(const Duration(milliseconds: 6));
        expect(table.active, hasLength(3));
        table.run.reset();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('Step during a run pauses after the move, and Run goes on', (tester) async {
      final table = await open(tester, loadLevel(5), moves(6));
      table.run.run();
      await pass(tester, 100);
      table.run.step();
      expect(table.run.state, RunState.paused);
      await tester.pumpAndSettle();
      expect((table.active.join(), table.bolt.x), ('m0', 1));
      table.run.run();
      await tester.pumpAndSettle();
      expect(table.run.state, RunState.solved);
      expect(table.active, hasLength(6));
    });

    testWidgets('Step then Run before the move ends keeps one run', (tester) async {
      final table = await open(tester, loadLevel(5), moves(6));
      table.run.step();
      await pass(tester, 100);
      table.run
        ..step()
        ..run();
      expect(table.active, hasLength(1));
      await tester.pumpAndSettle();
      expect((table.run.state, table.active.length), (RunState.solved, 6));
    });

    testWidgets('Reset in the middle of a move stops everything', (tester) async {
      final table = await open(tester, loadLevel(5), moves(6));
      table.run.run();
      await pass(tester, 220);
      table.run.reset();
      expect((table.run.state, table.bolt, table.editor.activeId), (RunState.editing, table.start, null));
      expect(table.editor.isLocked, isFalse);
      final active = table.active.length;
      await tester.pump(const Duration(seconds: 3));
      expect((table.bolt, table.active.length), (table.start, active));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('Reset and Run at once start again from the beginning', (tester) async {
      final table = await open(tester, loadLevel(5), moves(6));
      table.run.run();
      await pass(tester, 220);
      table.active.clear();
      table.run
        ..reset()
        ..run();
      await tester.pumpAndSettle();
      expect(table.active, [for (var i = 0; i < 6; i++) 'm$i']);
      expect(table.run.state, RunState.solved);
    });

    testWidgets('the message about a finished room stays long enough to read', (tester) async {
      final table = await open(tester, loadLevel(8), loadLevel(8).solution!);
      table.run
        ..speed = BoltSpeed.fast
        ..run();
      while (table.run.passedRoom == null) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(milliseconds: 1400));
      expect((table.run.room, table.run.passedRoom), (0, 0));
      await tester.pump(const Duration(milliseconds: 200));
      expect((table.run.room, table.run.passedRoom), (1, null));
      await tester.pumpAndSettle();
      expect(table.run.state, RunState.solved);
    });

    for (final isRunning in [false, true]) {
      testWidgets('Step does not wait for the message ${isRunning ? 'in a run' : 'when stepping'}', (tester) async {
        final table = await open(tester, loadLevel(8), loadLevel(8).solution!);
        if (isRunning) table.run.run();
        while (table.run.passedRoom == null) {
          if (!isRunning) table.run.step();
          await tester.pump(const Duration(milliseconds: 50));
          await tester.pump(const Duration(milliseconds: 450));
        }
        if (isRunning) table.run.step();
        await tester.pump(const Duration(milliseconds: 50));
        expect((table.run.state, table.run.room), (RunState.paused, 0));
        table.run.step();
        await tester.pump(const Duration(milliseconds: 50));
        expect((table.run.state, table.run.room, table.run.passedRoom), (RunState.paused, 1, null));
      });
    }

    testWidgets('leaving in the middle of a move', (tester) async {
      final table = await open(tester, loadLevel(5), moves(6));
      table.run.run();
      await pass(tester, 100);
      table.run.dispose();
      table.isDisposed = true;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect((table.active.join(), tester.takeException()), ('m0', null));
    });
  });
}
