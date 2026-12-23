import 'package:game_scene/game_scene.dart';
import 'package:robot_world/robot_world.dart';

import '../../l10n/app_text.dart';
import '../../theme/number_style.dart';

/// The room in words, for a screen reader. Columns count from the left in
/// every language, because the map never mirrors.
String describeRoom(AppText text, NumberStyle style, WorkshopScene scene) {
  String at(String words, Tile tile, [Map<String, Object> more = const {}]) =>
      fill(words, {'n': tile.x + 1, 'row': tile.y + 1, ...more}, style);

  final direction = switch (scene.facing) {
    Facing.north => text.dirNorth,
    Facing.east => text.dirEast,
    Facing.south => text.dirSouth,
    Facing.west => text.dirWest,
  };
  return [
    at(text.a11yBolt, scene.bolt, {'direction': direction}),
    for (final tile in scene.broken) at(text.a11yBroken, tile),
    for (final tile in scene.fixed) at(text.a11yFixed, tile),
    if (scene.map.dock case final dock?) at(text.a11yDock, dock),
  ].join('. ');
}
