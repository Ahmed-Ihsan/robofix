import 'package:program_model/program_model.dart';

import '../block_pack.dart';
import 'if_block.dart';
import 'repeat_block.dart';

/// Loops and decisions. These work in any world, not only the robot's.
const corePack = BlockPack('core', [
  BlockDefinition(
    spec: BlockSpec(
      type: 'core.repeat',
      kind: BlockKind.statement,
      category: 'loop',
      fields: [IntField('count', min: 2, max: 9, defaultValue: 3)],
      bodies: [BodySpec('body')],
    ),
    executor: RepeatExecutor(),
    emitter: RepeatEmitter(),
  ),
  BlockDefinition(
    spec: BlockSpec(
      type: 'core.if',
      kind: BlockKind.statement,
      category: 'decision',
      inputs: [InputSpec('condition', ValueType.boolean)],
      bodies: [BodySpec('then')],
    ),
    executor: IfExecutor(),
    emitter: IfEmitter(),
  ),
  BlockDefinition(
    spec: BlockSpec(
      type: 'core.if_else',
      kind: BlockKind.statement,
      category: 'decision',
      inputs: [InputSpec('condition', ValueType.boolean)],
      bodies: [BodySpec('then'), BodySpec('else')],
    ),
    executor: IfExecutor(hasElse: true),
    emitter: IfEmitter(hasElse: true),
  ),
]);
