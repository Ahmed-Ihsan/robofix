import '../specs/spec_registry.dart';
import '../tree/node.dart';
import '../tree/program.dart';
import 'allowed_blocks.dart';

enum IssueKind {
  emptyProgram,
  emptyCondition,
  notAllowed,
  unknownBlock,
  badField,
}

/// Something that must be fixed before the program can run.
final class ProgramIssue {
  const ProgramIssue(this.kind, [this.nodeId]);

  final IssueKind kind;

  /// The block with the problem. Null when the program is empty.
  final String? nodeId;

  @override
  bool operator ==(Object other) =>
      other is ProgramIssue && other.kind == kind && other.nodeId == nodeId;

  @override
  int get hashCode => Object.hash(kind, nodeId);

  @override
  String toString() => 'ProgramIssue(${kind.name}, $nodeId)';
}

/// Everything that stops [program] from running, in reading order.
List<ProgramIssue> validateProgram(
  Program program,
  SpecRegistry specs, {
  AllowedBlocks? allowed,
}) {
  if (program.body.isEmpty) return const [ProgramIssue(IssueKind.emptyProgram)];
  return [
    for (final node in program.allNodes)
      for (final kind in _issuesOf(node, specs, allowed))
        ProgramIssue(kind, node.id),
  ];
}

Iterable<IssueKind> _issuesOf(
  Node node,
  SpecRegistry specs,
  AllowedBlocks? allowed,
) sync* {
  final spec = specs[node.type];
  if (spec == null) {
    yield IssueKind.unknownBlock;
    return;
  }
  if (allowed != null && !allowed.allows(node)) yield IssueKind.notAllowed;
  final fieldsAreGood = spec.fields.every((field) {
    final value = node.fields[field.name];
    return value != null && field.accepts(value);
  });
  if (!fieldsAreGood) yield IssueKind.badField;
  if (spec.inputs.any((input) => node.inputs[input.name] == null))
    yield IssueKind.emptyCondition;
}
