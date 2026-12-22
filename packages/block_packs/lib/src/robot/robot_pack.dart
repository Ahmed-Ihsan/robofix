import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';

import '../block_pack.dart';
import 'robot_blocks.dart';

/// Bolt's commands and questions.
const robotPack = BlockPack('robot', [
  BlockDefinition(
    spec: BlockSpec(type: 'robot.move', kind: BlockKind.statement, category: 'motion'),
    executor: CommandExecutor(_move),
    emitter: CommandEmitter(_moveCode),
  ),
  BlockDefinition(
    spec: BlockSpec(
      type: 'robot.turn',
      kind: BlockKind.statement,
      category: 'motion',
      fields: [
        ChoiceField('direction', ['left', 'right'], defaultValue: 'right'),
      ],
    ),
    executor: CommandExecutor(_turn),
    emitter: CommandEmitter(_turnCode),
  ),
  BlockDefinition(
    spec: BlockSpec(type: 'robot.repair', kind: BlockKind.statement, category: 'action'),
    executor: CommandExecutor(_repair),
    emitter: CommandEmitter(_repairCode),
  ),
  BlockDefinition(
    spec: BlockSpec(
      type: 'robot.path_clear',
      kind: BlockKind.value,
      category: 'decision',
      gives: ValueType.boolean,
      fields: [
        ChoiceField('direction', ['ahead', 'left', 'right'], defaultValue: 'ahead'),
      ],
    ),
    executor: QuestionExecutor(_isPathClear),
    emitter: QuestionEmitter(_isPathClearCode),
  ),
  BlockDefinition(
    spec: BlockSpec(type: 'robot.on_broken', kind: BlockKind.value, category: 'decision', gives: ValueType.boolean),
    executor: QuestionExecutor(_isOnBroken),
    emitter: QuestionEmitter(_isOnBrokenCode),
  ),
]);

String _direction(Node node) => node.fields['direction']! as String;

/// The Python panel also shows programs that are not complete.
Object _directionCode(Node node) => node.fields['direction'] ?? '___';

MoveForward _move(Node node) => const MoveForward();
String _moveCode(Node node) => 'robot.move()';

Turn _turn(Node node) => Turn(TurnDirection.values.byName(_direction(node)));
String _turnCode(Node node) => 'robot.turn_${_directionCode(node)}()';

Repair _repair(Node node) => const Repair();
String _repairCode(Node node) => 'robot.repair()';

IsPathClear _isPathClear(Node node) => IsPathClear(PathDirection.values.byName(_direction(node)));
String _isPathClearCode(Node node) => 'robot.path_${_directionCode(node)}()';

IsOnBroken _isOnBroken(Node node) => const IsOnBroken();
String _isOnBrokenCode(Node node) => 'robot.on_broken()';
