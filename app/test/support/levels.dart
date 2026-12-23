import 'dart:convert';
import 'dart:io';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';

/// The real files that ship with the app.
Level loadLevel(int number) {
  final file = File('assets/levels/world_1/w1_l${'$number'.padLeft(2, '0')}.json');
  return levelFromJson(jsonDecode(file.readAsStringSync()) as Map<String, Object?>, mvpLibrary.specs);
}

EditorController editorFor(Level level, [Program? program]) => EditorController(
  specs: mvpLibrary.specs,
  starter: level.starter,
  program: program,
  allowed: level.allowed,
  palette: [for (final entry in level.palette) entry.type],
  maxBlocks: level.maxBlocks,
  canDelete: level.canDelete,
  canDuplicate: level.canDuplicate,
);

Node move(String id) => Node(id: id, type: 'robot.move');
Node repair(String id) => Node(id: id, type: 'robot.repair');
Node repeat(String id, int count, List<Node> body) =>
    Node(id: id, type: 'core.repeat', fields: {'count': count}, bodies: {'body': body});

/// Solves room 1 of level 8. In room 2 it repairs where nothing is broken.
Program get onlyRoomOneOfLevel8 => Program(
  body: [
    move('m1'),
    repair('r1'),
    repeat('l1', 2, [move('m2')]),
    repair('r2'),
    repeat('l2', 3, [move('m3')]),
  ],
);

/// The level's solution. Where no block can be added, it is made of the blocks
/// that the level gives.
Program solutionOf(Level level) {
  final solution = level.solution!;
  if (level.canDelete) return solution;
  final given = [...level.starter.allNodes];
  Node useGiven(Node wanted) {
    final block = given.firstWhere((node) => node.type == wanted.type && '${node.fields}' == '${wanted.fields}');
    given.remove(block);
    return Node(
      id: block.id,
      type: block.type,
      fields: block.fields,
      bodies: {for (final MapEntry(:key, :value) in wanted.bodies.entries) key: value.map(useGiven).toList()},
    );
  }

  return Program(body: solution.body.map(useGiven).toList());
}
