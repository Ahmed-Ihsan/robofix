import '../tree/node.dart';
import '../tree/program.dart';
import 'block_spec.dart';

/// All known block types.
final class SpecRegistry {
  SpecRegistry(Iterable<BlockSpec> specs) {
    for (final spec in specs) {
      if (_specs.containsKey(spec.type))
        throw ArgumentError('Two blocks have the type ${spec.type}');
      _specs[spec.type] = spec;
    }
  }

  final Map<String, BlockSpec> _specs = {};

  BlockSpec? operator [](String type) => _specs[type];

  Iterable<BlockSpec> get all => _specs.values;

  /// How many blocks count toward a level's limit. Conditions do not.
  int countStatements(Program program) =>
      program.allNodes.where(isStatement).length;

  bool isStatement(Node node) => _specs[node.type]?.kind == BlockKind.statement;
}
