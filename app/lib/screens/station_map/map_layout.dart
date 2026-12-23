import 'dart:math';
import 'dart:ui';

/// Where the ten levels are on the station map, and which way the path goes.
///
/// The path winds from row to row. In a right-to-left language it is
/// mirrored, so it starts on the right.
final class MapLayout {
  const MapLayout({required this.width, required this.rowGap, required this.isMirrored});

  /// The width of the approved drawing. Everything grows with the map.
  static const _drawnWidth = 360.0;
  static const _columns = [66.0, 180.0, 294.0];
  static const _drawnTop = 50.0;

  static const _places = [
    (column: 0, row: 0),
    (column: 1, row: 0),
    (column: 2, row: 0),
    (column: 2, row: 1),
    (column: 1, row: 1),
    (column: 0, row: 1),
    (column: 0, row: 2),
    (column: 1, row: 2),
    (column: 2, row: 2),
    (column: 2, row: 3),
  ];

  static int get count => _places.length;

  final double width;

  /// From one row to the next, with room for the titles.
  final double rowGap;
  final bool isMirrored;

  double get scale => width / _drawnWidth;

  /// The room for a title, which stays inside its column.
  double get titleWidth => (_columns[1] - _columns[0] - 6) * scale;

  double get height => _drawnTop * scale + (_places.last.row + 1) * rowGap - 20 * scale;

  /// The middle of a level's place. [index] counts from 0.
  Offset centreOf(int index) {
    final (:column, :row) = _places[index];
    final x = _columns[column] * scale;
    return Offset(isMirrored ? width - x : x, _drawnTop * scale + row * rowGap);
  }

  /// The angle of the path from this level to the next, clockwise from the
  /// right. The last level keeps the direction of the way to it.
  double angleAt(int index) {
    final from = min(index, count - 2);
    return (centreOf(from + 1) - centreOf(from)).direction;
  }
}
