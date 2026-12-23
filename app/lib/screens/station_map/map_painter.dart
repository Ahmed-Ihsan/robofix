import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import 'map_layout.dart';

/// The corridor between the levels. It is lit as far as the player has come.
class MapPainter extends CustomPainter {
  const MapPainter(this.layout, {required this.lit});

  static const _wall = Color(0xFF17307F);
  static const _dark = Color(0xFF3A62DA);

  final MapLayout layout;

  /// How many levels the light reaches.
  final int lit;

  @override
  void paint(Canvas canvas, Size size) {
    void draw(int levels, Color color, double width) {
      final path = Path()..moveTo(layout.centreOf(0).dx, layout.centreOf(0).dy);
      for (var index = 1; index < levels; index++) {
        path.lineTo(layout.centreOf(index).dx, layout.centreOf(index).dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width * layout.scale
          ..color = color,
      );
    }

    draw(MapLayout.count, _wall, 30);
    draw(MapLayout.count, _dark, 18);
    draw(lit, AppColors.floor, 18);
  }

  @override
  bool shouldRepaint(MapPainter oldDelegate) =>
      oldDelegate.lit != lit ||
      oldDelegate.layout.width != layout.width ||
      oldDelegate.layout.rowGap != layout.rowGap ||
      oldDelegate.layout.isMirrored != layout.isMirrored;
}
