import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';

/// Three of the four parts of a block. The fourth, how it looks on screen,
/// belongs to the app.
final class BlockDefinition {
  const BlockDefinition({required this.spec, required this.executor, required this.emitter});

  final BlockSpec spec;
  final BlockExecutor executor;
  final CodeEmitter emitter;
}

/// A group of related blocks that is added together.
final class BlockPack {
  const BlockPack(this.name, this.blocks);

  final String name;
  final List<BlockDefinition> blocks;
}

/// All blocks the game knows, ready for the editor, the engine and the code view.
final class BlockLibrary {
  BlockLibrary(List<BlockPack> packs) : this._([for (final pack in packs) ...pack.blocks]);

  BlockLibrary._(List<BlockDefinition> blocks)
    : specs = SpecRegistry([for (final block in blocks) block.spec]),
      executors = Map.unmodifiable({for (final block in blocks) block.spec.type: block.executor}),
      emitters = Map.unmodifiable({for (final block in blocks) block.spec.type: block.emitter});

  final SpecRegistry specs;
  final Map<String, BlockExecutor> executors;
  final Map<String, CodeEmitter> emitters;
}
