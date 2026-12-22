import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';

import '../hints/hint_visual.dart';

enum TaskType { build, debug, reorder, predict }

enum Goal { allRepaired, atDock }

/// A block the level offers, with the choices it allows for some settings.
final class PaletteEntry {
  const PaletteEntry(this.type, {this.allow = const {}});

  final String type;
  final Map<String, List<Object>> allow;
}

/// Bolt at a tile, looking in a direction.
final class RobotPose {
  const RobotPose(this.tile, this.facing);

  final Tile tile;
  final Facing facing;
}

/// One program to read, and the tile where Bolt will stop.
final class PredictRound {
  const PredictRound({required this.program, required this.answer, required this.hintAt});

  final Program program;
  final Tile answer;
  final RobotPose hintAt;
}

final class Level {
  const Level({
    required this.id,
    required this.task,
    required this.concept,
    required this.textKey,
    required this.rooms,
    required this.hints,
    this.goals = const [],
    this.palette = const [],
    this.maxBlocks,
    this.tidyBlocks,
    this.starter = const Program(),
    this.solution,
    this.rounds = const [],
  });

  final String id;
  final TaskType task;
  final String concept;

  /// Finds the title, story and hints in the text files.
  final String textKey;
  final List<RoomMap> rooms;

  /// In the order they are checked.
  final List<Goal> goals;
  final List<PaletteEntry> palette;
  final int? maxBlocks;

  /// The smallest number of blocks that solves the level, for the tidy badge.
  final int? tidyBlocks;
  final Program starter;
  final Program? solution;

  /// Always three. Null when a hint is only text.
  final List<HintVisual?> hints;

  /// Only for predict levels.
  final List<PredictRound> rounds;

  /// In reorder levels no block can be lost or added.
  bool get canDelete => task != TaskType.reorder;
  bool get canDuplicate => task != TaskType.reorder;

  /// The palette, and every block that is already in the starter.
  AllowedBlocks get allowed => AllowedBlocks(
    {for (final entry in palette) entry.type, for (final node in starter.allNodes) node.type},
    choices: {for (final entry in palette) entry.type: entry.allow},
  );
}
