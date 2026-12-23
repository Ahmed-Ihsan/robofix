import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';

/// The unfinished program of [level], or null if there is none or it cannot
/// be used. An empty program and an If without a condition are normal
/// unfinished work.
Program? readDraft(Level level, Map<String, Object?>? draft) {
  if (draft == null || level.task == TaskType.predict) return null;
  final Program program;
  try {
    program = programFromJson(draft);
  } on FormatException {
    return null;
  }
  return _isPossible(program, level) ? program : null;
}

/// Whether the player could have built [program] in this level.
bool _isPossible(Program program, Level level) {
  final specs = mvpLibrary.specs;
  final blocks = program.allNodes.where((node) => specs[node.type]?.kind == BlockKind.statement).length;
  return program.definitions.isEmpty &&
      validateProgram(program, specs, allowed: level.allowed).every((issue) => _isUnfinished(issue.kind)) &&
      program.body.every((node) => fitsAtDepth(node, 1, specs, defaultMaxDepth)) &&
      blocks <= (level.maxBlocks ?? blocks) &&
      (level.canDelete || _hasSameBlocks(program, level.starter));
}

bool _isUnfinished(IssueKind kind) => switch (kind) {
  IssueKind.emptyProgram || IssueKind.emptyCondition => true,
  IssueKind.notAllowed || IssueKind.unknownBlock || IssueKind.badField || IssueKind.wrongKind => false,
};

bool _hasSameBlocks(Program program, Program starter) {
  Set<(String, String)> blocksOf(Program program) => {for (final node in program.allNodes) (node.id, node.type)};
  final (now, before) = (blocksOf(program), blocksOf(starter));
  return now.length == before.length && now.containsAll(before);
}
