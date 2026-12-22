import 'package:robot_world/robot_world.dart';
import 'package:test/test.dart';

void main() {
  test('reads a map', () {
    final map = RoomMap.parse(['S.#', '#B#', '#D#'], Facing.east);

    expect((map.width, map.height), (3, 3));
    expect(map.start, (x: 0, y: 0));
    expect(map.dock, (x: 1, y: 2));
    expect(map.broken, {(x: 1, y: 1)});
    expect(map.facing, Facing.east);
    expect(map.isWall((x: 2, y: 0)), isTrue);
    expect(map.isWall((x: 1, y: 0)), isFalse);
  });

  test('everything outside the map is wall', () {
    final map = RoomMap.parse(['S'], Facing.north);

    for (final tile in [(x: -1, y: 0), (x: 1, y: 0), (x: 0, y: -1), (x: 0, y: 1)]) {
      expect(map.isWall(tile), isTrue, reason: '$tile');
    }
  });

  test('a map may have no dock', () => expect(RoomMap.parse(['S.'], Facing.east).dock, isNull));

  test('broken machines cannot be changed from outside', () {
    expect(() => RoomMap.parse(['SB'], Facing.east).broken.clear(), throwsUnsupportedError);
  });

  group('refuses', () {
    const maps = {
      'no rows': <String>[],
      'an empty row': [''],
      'uneven rows': ['S.', '.'],
      'no start': ['..'],
      'two starts': ['SS'],
      'two docks': ['SDD'],
      'an unknown letter': ['SX'],
    };
    for (final MapEntry(key: name, value: rows) in maps.entries) {
      test(name, () => expect(() => RoomMap.parse(rows, Facing.east), throwsFormatException));
    }
  });

  test('facings turn and point the right way', () {
    expect(Facing.values.map((f) => f.toRight), [Facing.east, Facing.south, Facing.west, Facing.north]);
    expect(Facing.values.map((f) => f.toLeft), [Facing.west, Facing.north, Facing.east, Facing.south]);
    expect(Facing.values.map((f) => f.from((x: 5, y: 5))), [(x: 5, y: 4), (x: 6, y: 5), (x: 5, y: 6), (x: 4, y: 5)]);
  });
}
