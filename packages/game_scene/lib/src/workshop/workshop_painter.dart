import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:robot_world/robot_world.dart';

import '../art/vector_art.dart';
import '../art/vector_painter.dart';
import 'workshop_scene.dart';

const _floor = Color(0xFFDCE6FB);
const _floorEdge = Color(0xFFB3C5EF);
const _wall = Color(0xFF3A62DA);
const _wallEdge = Color(0xFF17307F);
const _wallLine = Color(0xFF2A4DBA);
const _problemFloor = Color(0xFFFFD2CA);
const _problemBorder = Color(0xFFEF5A43);

/// The size of a tile in the approved drawing. All other numbers here are in
/// the same units.
const _tile = 48.0;
const _gap = 1.5;
const _square = 45.0;
const _corner = Radius.circular(9);
const _boltScale = 0.9;

class WorkshopPainter extends CustomPainter {
  const WorkshopPainter(this.scene, this.art);

  final WorkshopScene scene;
  final VectorArt art;

  @override
  void paint(Canvas canvas, Size size) {
    final RoomMap(:width, :height, :dock) = scene.map;
    canvas.scale(size.width / (width * _tile));
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        _paintTile(canvas, (x: x, y: y));
      }
    }
    if (dock != null) _paintThing(canvas, dock, 'dock');
    for (final tile in scene.broken) {
      _paintThing(canvas, tile, 'broken');
    }
    for (final tile in scene.fixed) {
      _paintThing(canvas, tile, 'fixed');
    }
    _paintBolt(canvas);
  }

  void _paintTile(Canvas canvas, Tile tile) {
    final corner = _cornerOf(tile) + const Offset(_gap, _gap);
    RRect square(double height) => RRect.fromRectAndRadius(corner & Size(_square, height), _corner);
    void fill(double height, Color color) => canvas.drawRRect(square(height), Paint()..color = color);

    if (scene.map.isWall(tile)) {
      fill(_square, _wallEdge);
      fill(38, _wall);
      canvas.drawLine(corner + const Offset(13, 19), corner + const Offset(32, 19), _line(_wallLine));
      return;
    }
    final isProblem = scene.problem == tile;
    fill(_square, _floorEdge);
    fill(42, isProblem ? _problemFloor : _floor);
    if (isProblem) {
      final border = RRect.fromRectAndRadius(corner & const Size.square(_square), _corner).deflate(1);
      canvas.drawRRect(border, _line(_problemBorder));
    }
  }

  Paint _line(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4
    ..color = color;

  void _paintThing(Canvas canvas, Tile tile, String name) => _at(canvas, _middleOf(tile), () {
    drawShapes(canvas, art.picture(name).shapes);
  });

  void _paintBolt(Canvas canvas) => _at(canvas, _middleOf(scene.bolt), () {
    // The picture looks to the right, which is east.
    canvas
      ..rotate((scene.facing.index - Facing.east.index) * math.pi / 2)
      ..translate(-1, 0)
      ..scale(_boltScale);
    drawShapes(canvas, art.picture('bolt_top').shapes);
  });

  void _at(Canvas canvas, Offset place, VoidCallback paint) {
    canvas
      ..save()
      ..translate(place.dx, place.dy);
    paint();
    canvas.restore();
  }

  Offset _cornerOf(Tile tile) => Offset(tile.x * _tile, tile.y * _tile);

  /// A little above the middle, because the lower edge of a tile is thick.
  Offset _middleOf(Tile tile) => _cornerOf(tile) + const Offset(_tile / 2, 22.5);

  @override
  bool shouldRepaint(WorkshopPainter oldDelegate) => oldDelegate.scene != scene || oldDelegate.art != art;
}
