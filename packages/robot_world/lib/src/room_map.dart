import 'facing.dart';

/// One room as it is before the program runs.
final class RoomMap {
  RoomMap._({
    required this.width,
    required this.height,
    required this.start,
    required this.facing,
    required this.dock,
    required Set<Tile> broken,
    required this._walls,
  }) : broken = Set.unmodifiable(broken);

  /// Reads rows of `S` start, `.` floor, `#` wall, `B` broken machine and
  /// `D` dock. Throws [FormatException] when the map makes no sense.
  factory RoomMap.parse(List<String> rows, Facing facing) {
    if (rows.isEmpty || rows.first.isEmpty) throw const FormatException('The map is empty');
    final width = rows.first.length;
    if (rows.any((row) => row.length != width)) throw FormatException('The rows have different lengths: $rows');

    final tiles = <String, List<Tile>>{};
    for (final (y, row) in rows.indexed) {
      for (final (x, letter) in row.split('').indexed) {
        tiles.putIfAbsent(letter, () => []).add((x: x, y: y));
      }
    }
    final unknown = tiles.keys.where((letter) => !'S.#BD'.contains(letter));
    if (unknown.isNotEmpty) throw FormatException('Unknown letters in the map: ${unknown.join(' ')}');
    final starts = tiles['S'] ?? const [];
    final docks = tiles['D'] ?? const [];
    if (starts.length != 1) throw FormatException('The map needs one start, found ${starts.length}');
    if (docks.length > 1) throw FormatException('The map can have one dock, found ${docks.length}');

    return RoomMap._(
      width: width,
      height: rows.length,
      start: starts.single,
      facing: facing,
      dock: docks.firstOrNull,
      broken: {...?tiles['B']},
      walls: {...?tiles['#']},
    );
  }

  final int width;
  final int height;
  final Tile start;
  final Facing facing;

  /// Some rooms, such as those for predicting, have no dock.
  final Tile? dock;
  final Set<Tile> broken;
  final Set<Tile> _walls;

  bool contains(Tile tile) => tile.x >= 0 && tile.x < width && tile.y >= 0 && tile.y < height;

  /// Everything outside the map is wall too.
  bool isWall(Tile tile) => !contains(tile) || _walls.contains(tile);
}
