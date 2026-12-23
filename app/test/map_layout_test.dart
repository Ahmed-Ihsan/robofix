import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/screens/station_map/map_layout.dart';

void main() {
  MapLayout layout({required bool isMirrored}) => MapLayout(width: 360, rowGap: 120, isMirrored: isMirrored);
  const right = 0.0;
  const down = pi / 2;
  const left = pi;

  test('Bolt looks along the path', () {
    final angles = [for (var i = 0; i < 10; i++) layout(isMirrored: false).angleAt(i)];
    expect(angles, [right, right, down, left, left, down, right, right, down, down].map((a) => closeTo(a, 1e-9)));
  });

  test('the path is mirrored in Arabic', () {
    final mirrored = layout(isMirrored: true);
    final angles = [for (var i = 0; i < 10; i++) mirrored.angleAt(i)];
    // -pi and pi both look left.
    expect(
      angles.map(cos),
      [left, left, down, right, right, down, left, left, down, down].map((a) => closeTo(cos(a), 1e-9)),
    );
    for (var i = 0; i < 10; i++) {
      final place = layout(isMirrored: false).centreOf(i);
      expect(mirrored.centreOf(i), Offset(360 - place.dx, place.dy));
    }
  });

  test('level 1 is where reading starts', () {
    expect(layout(isMirrored: false).centreOf(0).dx, lessThan(180));
    expect(layout(isMirrored: true).centreOf(0).dx, greaterThan(180));
  });
}
