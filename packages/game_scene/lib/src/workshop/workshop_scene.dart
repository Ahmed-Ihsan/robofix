import 'package:flutter/foundation.dart';
import 'package:robot_world/robot_world.dart';

/// What the player sees. A copy, because a [RobotWorld] changes while it runs.
@immutable
final class WorkshopScene {
  const WorkshopScene({
    required this.map,
    required this.bolt,
    required this.facing,
    this.broken = const {},
    this.fixed = const {},
    this.problem,
  });

  WorkshopScene.of(RobotWorld world, {this.problem})
    : map = world.map,
      bolt = world.position,
      facing = world.facing,
      broken = Set.unmodifiable({...world.broken}),
      fixed = Set.unmodifiable({...world.fixed});

  final RoomMap map;
  final Tile bolt;
  final Facing facing;
  final Set<Tile> broken;
  final Set<Tile> fixed;

  /// The tile where something went wrong.
  final Tile? problem;
}
