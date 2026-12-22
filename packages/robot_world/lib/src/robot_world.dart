import 'package:execution_engine/execution_engine.dart';

import 'facing.dart';
import 'robot_language.dart';
import 'room_map.dart';

/// A room while a program runs in it.
final class RobotWorld implements WorldPort {
  RobotWorld(this.map) : _position = map.start, _facing = map.facing, _broken = {...map.broken};

  final RoomMap map;
  final Set<Tile> _broken;
  final Set<Tile> _fixed = {};
  Tile _position;
  Facing _facing;

  Tile get position => _position;
  Facing get facing => _facing;
  Set<Tile> get broken => Set.unmodifiable(_broken);
  Set<Tile> get fixed => Set.unmodifiable(_fixed);

  @override
  CommandResult perform(WorldCommand command) {
    switch (command) {
      case MoveForward():
        final ahead = _facing.from(_position);
        if (map.isWall(ahead)) return const CommandFailed(RobotFailure.bumped);
        _position = ahead;
      case Turn(:final direction):
        _facing = switch (direction) {
          TurnDirection.left => _facing.toLeft,
          TurnDirection.right => _facing.toRight,
        };
      case Repair():
        if (!_broken.remove(_position)) return const CommandFailed(RobotFailure.nothingToRepair);
        _fixed.add(_position);
      default:
        throw ArgumentError('Bolt does not know this command: $command');
    }
    return const CommandOk();
  }

  @override
  Value query(WorldQuery question) => switch (question) {
    IsPathClear(:final direction) => BoolValue(!map.isWall(_towards(direction).from(_position))),
    IsOnBroken() => BoolValue(_broken.contains(_position)),
    _ => throw ArgumentError('Bolt does not know this question: $question'),
  };

  Facing _towards(PathDirection direction) => switch (direction) {
    PathDirection.ahead => _facing,
    PathDirection.left => _facing.toLeft,
    PathDirection.right => _facing.toRight,
  };
}
