import 'package:execution_engine/execution_engine.dart';

enum TurnDirection { left, right }

enum PathDirection { ahead, left, right }

final class MoveForward extends WorldCommand {
  const MoveForward();
}

final class Turn extends WorldCommand {
  const Turn(this.direction);

  final TurnDirection direction;
}

final class Repair extends WorldCommand {
  const Repair();
}

final class IsPathClear extends WorldQuery {
  const IsPathClear(this.direction);

  final PathDirection direction;
}

final class IsOnBroken extends WorldQuery {
  const IsOnBroken();
}

/// Why a command could not be done.
abstract final class RobotFailure {
  static const bumped = 'bumped';
  static const nothingToRepair = 'nothing_to_repair';
}
