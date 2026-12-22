import 'dart:convert';
import 'dart:io';

import 'package:block_packs/block_packs.dart';
import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';
import 'package:test/test.dart';

String _short(ExecutionEvent event) => switch (event) {
  BlockStarted(:final nodeId) => 'start $nodeId',
  WorldChanged(:final nodeId) => 'changed $nodeId',
  ConditionChecked(:final nodeId, :final result) => 'checked $nodeId $result',
  ProgramFinished() => 'finished',
  ProgramFailed(:final reason, :final nodeId) => 'failed $nodeId $reason',
};

void main() {
  final level =
      jsonDecode(File('../../app/assets/levels/world_1/w1_l08.json').readAsStringSync()) as Map<String, Object?>;
  final solution = programFromJson(level['solution']! as Map<String, Object?>);

  (Execution, RobotWorld, List<List<String>>) play(Program program, List<String> rows) {
    final world = RobotWorld(RoomMap.parse(rows, Facing.east));
    final execution = Execution(program, executors: mvpLibrary.executors, world: world);
    final steps = <List<String>>[];
    while (execution.status == ExecutionStatus.ready || execution.status == ExecutionStatus.running) {
      steps.add(execution.step().map(_short).toList());
    }
    return (execution, world, steps);
  }

  test('level 8, room 1, runs exactly as the reference model', () {
    final (execution, world, steps) = play(solution, ['SB.B..D']);

    expect(steps, hasLength(15));
    expect(execution.resumeCount, 49);
    expect(steps.take(4), [
      ['start n1'],
      ['start n2', 'changed n2'],
      ['start n3', 'checked n3 true'],
      ['start n5', 'changed n5'],
    ]);
    expect(steps.last, ['start n3', 'checked n3 false', 'finished']);
    expect(world.position, (x: 6, y: 0));
    expect(world.broken, isEmpty);
  });

  test('level 8, room 2, runs exactly as the reference model', () {
    final (execution, _, steps) = play(solution, ['S.B.BBD']);

    expect(steps, hasLength(16));
    expect(execution.resumeCount, 52);
    expect(steps.take(4), [
      ['start n1'],
      ['start n2', 'changed n2'],
      ['start n3', 'checked n3 false'],
      ['start n2', 'changed n2'],
    ]);
  });

  test('path questions look in the direction they name', () {
    Program turnIf(String direction) => Program(
      body: [
        Node(
          id: 'n1',
          type: 'core.if_else',
          inputs: {
            'condition': Node(id: 'n2', type: 'robot.path_clear', fields: {'direction': direction}),
          },
          bodies: const {
            'then': [
              Node(id: 'n3', type: 'robot.turn', fields: {'direction': 'left'}),
            ],
            'else': [
              Node(id: 'n4', type: 'robot.turn', fields: {'direction': 'right'}),
            ],
          },
        ),
      ],
    );
    // Bolt faces east: wall ahead, open floor on the left (north), wall on the right.
    const rows = ['.', 'S'];

    expect(play(turnIf('ahead'), rows).$2.facing, Facing.south);
    expect(play(turnIf('left'), rows).$2.facing, Facing.north);
    expect(play(turnIf('right'), rows).$2.facing, Facing.south);
  });
}
