import '../specs/block_spec.dart';
import '../specs/spec_registry.dart';
import '../tree/node.dart';
import '../tree/program.dart';
import 'allowed_blocks.dart';

enum IssueKind {
  emptyProgram,
  emptyCondition,
  notAllowed,

  // Editing cannot cause these. They mean that a saved program is damaged.
  unknownBlock,
  badField,
  wrongKind,
}

/// Something that must be fixed before the program can run.
final class ProgramIssue {
  const ProgramIssue(this.kind, [this.nodeId]);

  final IssueKind kind;

  /// The block with the problem. Null when the program is empty.
  final String? nodeId;

  @override
  bool operator ==(Object other) => other is ProgramIssue && other.kind == kind && other.nodeId == nodeId;

  @override
  int get hashCode => Object.hash(kind, nodeId);

  @override
  String toString() => 'ProgramIssue(${kind.name}, $nodeId)';
}

/// Everything that stops [program] from running, in reading order.
List<ProgramIssue> validateProgram(Program program, SpecRegistry specs, {AllowedBlocks? allowed}) {
  if (program.body.isEmpty) return const [ProgramIssue(IssueKind.emptyProgram)];
  final validator = _Validator(specs, allowed);
  return [for (final node in program.body) ...validator.issuesOf(node, _isStatement)];
}

typedef _Fits = bool Function(BlockSpec spec);

bool _isStatement(BlockSpec spec) => spec.kind == BlockKind.statement;

class _Validator {
  const _Validator(this.specs, this.allowed);

  final SpecRegistry specs;
  final AllowedBlocks? allowed;

  /// The issues of [node] and everything inside it. [fits] says which blocks
  /// belong in this place.
  Iterable<ProgramIssue> issuesOf(Node node, _Fits fits) sync* {
    final spec = specs[node.type];
    if (spec == null) {
      yield ProgramIssue(IssueKind.unknownBlock, node.id);
      return;
    }
    for (final kind in _ownIssues(node, spec, fits)) {
      yield ProgramIssue(kind, node.id);
    }
    for (final slot in spec.inputs) {
      final value = node.inputs[slot.name];
      if (value != null) {
        yield* issuesOf(value, (spec) => spec.kind == BlockKind.value && spec.gives == slot.accepts);
      }
    }
    for (final body in spec.bodies) {
      for (final child in node.bodies[body.name] ?? const <Node>[]) {
        yield* issuesOf(child, _isStatement);
      }
    }
  }

  Iterable<IssueKind> _ownIssues(Node node, BlockSpec spec, _Fits fits) sync* {
    if (!fits(spec) || !_hasOnlyKnownParts(node, spec)) yield IssueKind.wrongKind;
    if (allowed?.allows(node) == false) yield IssueKind.notAllowed;
    final fieldsAreGood = spec.fields.every((field) {
      final value = node.fields[field.name];
      return value != null && field.accepts(value);
    });
    if (!fieldsAreGood) yield IssueKind.badField;
    if (spec.inputs.any((slot) => node.inputs[slot.name] == null)) yield IssueKind.emptyCondition;
  }

  /// Unknown slots and bodies would be hidden from the player but still count.
  bool _hasOnlyKnownParts(Node node, BlockSpec spec) =>
      node.inputs.keys.every((name) => spec.inputs.any((slot) => slot.name == name)) &&
      node.bodies.keys.every((name) => spec.bodies.any((body) => body.name == name));
}
