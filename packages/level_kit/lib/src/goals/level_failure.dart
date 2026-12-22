import 'package:execution_engine/execution_engine.dart';
import 'package:robot_world/robot_world.dart';

import '../format/level.dart';

/// Which friendly message to show. Each one has a text in every language.
enum FailureMessage { tooManySteps, internalError, otherRoom, bumped, nothingToRepair, repairsLeft, notAtDock }

/// Why a level was not solved.
final class LevelFailure {
  const LevelFailure(this.message, {required this.room, this.nodeId, this.repairsLeft});

  final FailureMessage message;

  /// The room that failed, counting from 0. All rooms before it passed.
  final int room;

  /// The block to outline, if one block caused the problem.
  final String? nodeId;

  /// How many machines are still broken, if that is the problem.
  final int? repairsLeft;
}

/// The result of a program that stopped in the middle.
LevelFailure failureDuringRun(ProgramFailed event, int room) {
  final message = switch (event.reason) {
    EngineFailure.tooManySteps => FailureMessage.tooManySteps,
    RobotFailure.bumped => FailureMessage.bumped,
    RobotFailure.nothingToRepair => FailureMessage.nothingToRepair,
    _ => FailureMessage.internalError,
  };
  return LevelFailure(_afterEarlierRooms(message, room), room: room, nodeId: event.nodeId);
}

/// The first goal that was not reached, or null if the room is solved.
LevelFailure? unreachedGoal(List<Goal> goals, RobotWorld world, int room) {
  for (final goal in goals) {
    switch (goal) {
      case Goal.allRepaired when world.broken.isNotEmpty:
        final message = _afterEarlierRooms(FailureMessage.repairsLeft, room);
        return LevelFailure(message, room: room, repairsLeft: world.broken.length);
      case Goal.atDock when world.position != world.map.dock:
        return LevelFailure(_afterEarlierRooms(FailureMessage.notAtDock, room), room: room);
      case Goal.allRepaired || Goal.atDock:
        continue;
    }
  }
  return null;
}

/// Once a room has worked, that is the most useful thing to say. Endless loops
/// and mistakes in the game itself still need their own message.
FailureMessage _afterEarlierRooms(FailureMessage message, int room) => switch (message) {
  FailureMessage.tooManySteps || FailureMessage.internalError => message,
  _ => room > 0 ? FailureMessage.otherRoom : message,
};
