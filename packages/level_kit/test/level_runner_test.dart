import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/levels.dart';

const _move = Node(id: 'm', type: 'robot.move');
const _repair = Node(id: 'r', type: 'robot.repair');

Node _repeat(int count, List<Node> body) =>
    Node(id: 'loop', type: 'core.repeat', fields: {'count': count}, bodies: {'body': body});

LevelRunner _runner(Level level, Program program) =>
    LevelRunner(level: level, program: program, executors: mvpLibrary.executors);

/// Plays to the end and returns the events of every step.
List<List<LevelEvent>> _play(LevelRunner runner) {
  final steps = <List<LevelEvent>>[];
  while (!runner.isOver) {
    steps.add(runner.step());
    expect(steps.length, lessThan(5000), reason: 'the level never ended');
  }
  return steps;
}

/// Level 1 with other rooms, each a single row with Bolt facing east.
Level _withRooms(List<String> rows) => levelFromJson(
  loadLevelJson(1)
    ..['rooms'] = [
      for (final row in rows)
        {
          'map': [row],
          'facing': 'east',
        },
    ],
  mvpLibrary.specs,
);

LevelFailure _failure(LevelRunner runner) => (_play(runner).last.last as LevelFailed).failure;

void main() {
  test('plays both rooms of level 8, one step at a time', () {
    final level = loadLevel(8);
    final steps = _play(_runner(level, level.solution!));

    expect(steps, hasLength(32));
    expect(steps[14].last, isA<RoomPassed>().having((event) => event.room, 'room', 0));
    expect(steps[15], [isA<RoomOpened>().having((event) => event.room, 'room', 1)]);
    expect(steps[31].skip(steps[31].length - 2), [
      isA<RoomPassed>().having((event) => event.room, 'room', 1),
      isA<LevelSolved>(),
    ]);
  });

  test('every room starts fresh', () {
    final level = loadLevel(8);
    final runner = _runner(level, level.solution!);
    while (runner.roomIndex == 0) {
      runner.step();
    }

    expect(runner.world.position, level.rooms[1].start);
    expect(runner.world.broken, level.rooms[1].broken);
    expect(runner.world.fixed, isEmpty);
  });

  test('says so when only the first room works', () {
    final onlyRoomOne = Program(
      body: [
        _move,
        _repair,
        _repeat(2, [_move.copyWith(id: 'm2')]),
        _repair.copyWith(id: 'r2'),
        _repeat(3, [_move.copyWith(id: 'm3')]).copyWith(id: 'loop2'),
      ],
    );
    final runner = _runner(loadLevel(8), onlyRoomOne);
    final failure = _failure(runner);

    expect(failure.message, FailureMessage.otherRoom);
    expect((failure.room, failure.nodeId), (1, 'r'));
    expect(runner.roomIndex, 1);
  });

  test('says so when room 2 ends with a broken machine', () {
    final failure = _failure(_runner(_withRooms(['SD', 'SBD']), const Program(body: [_move])));

    expect((failure.message, failure.room, failure.repairsLeft), (FailureMessage.otherRoom, 1, 1));
  });

  test('says so when room 2 ends away from the dock', () {
    final failure = _failure(_runner(_withRooms(['SD', 'S.D']), const Program(body: [_move])));

    expect((failure.message, failure.room), (FailureMessage.otherRoom, 1));
  });

  test('a crash in room 2 is still a general problem', () {
    const crashIfClear = Node(
      id: 'c',
      type: 'core.if',
      inputs: {
        'condition': Node(id: 'q', type: 'robot.path_clear', fields: {'direction': 'ahead'}),
      },
      bodies: {
        'then': [Node(id: 'x', type: 'missing')],
      },
    );
    final failure = _failure(_runner(_withRooms(['SD', 'S.D']), const Program(body: [_move, crashIfClear])));

    expect((failure.message, failure.room, failure.nodeId), (FailureMessage.internalError, 1, 'x'));
  });

  test('stops in room 1 with the real reason', () {
    final runner = _runner(loadLevel(8), const Program(body: [_repair]));
    final failure = _failure(runner);

    expect((failure.message, failure.room, failure.nodeId), (FailureMessage.nothingToRepair, 0, 'r'));
    expect(runner.roomIndex, 0);
  });

  test('a bump names the block', () {
    final failure = _failure(
      _runner(
        loadLevel(1),
        Program(
          body: [
            _repeat(9, [_move]),
          ],
        ),
      ),
    );

    expect((failure.message, failure.nodeId), (FailureMessage.bumped, 'm'));
  });

  test('repairs come before the dock', () {
    final failure = _failure(_runner(loadLevel(8), const Program(body: [_move])));

    expect((failure.message, failure.repairsLeft, failure.nodeId), (FailureMessage.repairsLeft, 2, null));
  });

  test('everything repaired but not at the dock', () {
    final failure = _failure(_runner(loadLevel(1), const Program(body: [_move])));

    expect(failure.message, FailureMessage.notAtDock);
  });

  test('a crash is reported as a general problem', () {
    final failure = _failure(
      _runner(
        loadLevel(1),
        const Program(
          body: [Node(id: 'x', type: 'missing')],
        ),
      ),
    );

    expect((failure.message, failure.nodeId), (FailureMessage.internalError, 'x'));
  });

  test('too many steps wins over the other-room message', () {
    // Room 1 needs 49 engine calls and room 2 needs 52, so a limit of 50 stops only room 2.
    final level = loadLevel(8);
    final runner = LevelRunner(
      level: level,
      program: level.solution!,
      executors: mvpLibrary.executors,
      resumeLimit: 50,
    );

    expect(_failure(runner).message, FailureMessage.tooManySteps);
    expect(runner.roomIndex, 1);
  });

  test('a finished level ignores more steps', () {
    final level = loadLevel(1);
    final runner = _runner(level, level.solution!);
    _play(runner);

    expect(runner.step(), isEmpty);
  });
}
