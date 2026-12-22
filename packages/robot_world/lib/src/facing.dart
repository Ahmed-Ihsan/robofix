/// A square on the floor. The top left tile is (0, 0).
typedef Tile = ({int x, int y});

/// Where Bolt looks. North is up on the screen, in every language.
enum Facing {
  north(0, -1),
  east(1, 0),
  south(0, 1),
  west(-1, 0);

  const Facing(this._dx, this._dy);

  final int _dx;
  final int _dy;

  Facing get toRight => values[(index + 1) % values.length];
  Facing get toLeft => values[(index - 1) % values.length];

  /// The next tile in this direction.
  Tile from(Tile tile) => (x: tile.x + _dx, y: tile.y + _dy);
}
