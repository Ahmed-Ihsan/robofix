import 'dart:convert';
import 'dart:io';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';

/// The real files that ship with the app.
Level loadLevel(int number) {
  final file = File('../../app/assets/levels/world_1/w1_l${'$number'.padLeft(2, '0')}.json');
  return levelFromJson(jsonDecode(file.readAsStringSync()) as Map<String, Object?>, mvpLibrary.specs);
}

EditorController controllerFor(Level level) => EditorController(
  specs: mvpLibrary.specs,
  starter: level.starter,
  allowed: level.allowed,
  palette: [for (final entry in level.palette) entry.type],
  maxBlocks: level.maxBlocks,
  canDelete: level.canDelete,
  canDuplicate: level.canDuplicate,
);

/// Compares programs without their ids.
String python(Program program) => codeText(codeView(program, mvpLibrary.emitters));
