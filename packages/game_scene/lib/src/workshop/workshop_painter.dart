import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:robot_world/robot_world.dart';

import '../art/vector_art.dart';
import '../art/vector_painter.dart';
import 'workshop_motion.dart';
import 'workshop_scene.dart';

const _floor = Color(0xFFDCE6FB);
const _floorEdge = Color(0xFFB3C5EF);
const _wall = Color(0xFF3A62DA);
const _wallEdge = Color(0xFF17307F);
const _wallLine = Color(0xFF2A4DBA);
const _problemFloor = Color(0xFFFFD2CA);
const _problemBorder = Color(0xFFEF5A43);
const _pickedFloor = Color(0xFFFFE3A6);
const _pickedBorder = Color(0xFFFFB31F);

typedef _Mark = ({Color floor, Color border});
const _Mark _problem = (floor: _problemFloor, border: _problemBorder);
const _Mark _picked = (floor: _pickedFloor, border: _pickedBorder);

/// The size of a tile in the approved drawing. All other numbers here are in
/// the same units.
const _tile = 48.0;
const _gap = 1.5;
const _square = 45.0;
const _corner = Radius.circular(9);
const _boltScale = 0.9;

/// The middle of a tile's surface. The thick lower edge moves it up a little.
const _middle = Offset(_tile / 2, 22.5);

/// One moment of the workshop: what is where, also in the middle of a move.
@immutable
final class WorkshopFrame {
  /// The moment [progress], from 0 to 1, of [motion]. Without a motion,
  /// [scene] is at rest.
  factory WorkshopFrame.of(
    WorkshopScene scene, {
    WorkshopMotion? motion,
    double progress = 1,
    bool lessMovement = false,
  }) {
    final rest = WorkshopFrame._(scene, bolt: _offsetOf(scene.bolt), quarterTurns: _turnsOf(scene.facing));
    switch (motion) {
      case MoveMotion() when progress == 1:
        return rest;
      case MoveMotion(:final before) when lessMovement:
        return rest._with(fadesFrom: before, progress: progress);
      case MoveMotion(:final before):
        final eased = Curves.easeInOut.transform(progress);
        final start = _turnsOf(before.facing);
        return WorkshopFrame._(
          scene,
          bolt: Offset.lerp(_offsetOf(before.bolt), rest.bolt, eased)!,
          quarterTurns: start + _shortWay(rest.quarterTurns - start) * eased,
          repairing: before.broken.intersection(scene.fixed),
          progress: progress,
        );
      case BumpMotion() when !lessMovement:
        final ahead = _offsetOf(scene.facing.from(scene.bolt)) - rest.bolt;
        return rest._with(bolt: rest.bolt + ahead * _bumpDepth * math.sin(progress * math.pi));
      case BumpMotion() || WaitMotion() || null:
        return rest;
    }
  }

  const WorkshopFrame._(
    this.scene, {
    required this.bolt,
    required this.quarterTurns,
    this.repairing = const {},
    this.fadesFrom,
    this.progress = 1,
  });

  static const _bumpDepth = 0.25;

  final WorkshopScene scene;

  /// In tiles, from the top left tile.
  final Offset bolt;

  /// Clockwise. Zero looks to the right.
  final double quarterTurns;

  /// Machines that are changing from broken to fixed.
  final Set<Tile> repairing;

  /// The scene that disappears while this one appears.
  final WorkshopScene? fadesFrom;

  /// How far [repairing] and [fadesFrom] are.
  final double progress;

  WorkshopFrame _with({Offset? bolt, WorkshopScene? fadesFrom, double? progress}) => WorkshopFrame._(
    scene,
    bolt: bolt ?? this.bolt,
    quarterTurns: quarterTurns,
    fadesFrom: fadesFrom,
    progress: progress ?? this.progress,
  );

  static Offset _offsetOf(Tile tile) => Offset(tile.x.toDouble(), tile.y.toDouble());

  static double _turnsOf(Facing facing) => (facing.index - Facing.east.index).toDouble();

  /// Three quarters to one side are one quarter to the other.
  static double _shortWay(double turns) => turns > 2 ? turns - 4 : (turns < -2 ? turns + 4 : turns);
}

class WorkshopPainter extends CustomPainter {
  const WorkshopPainter(
    this.scene,
    this.art, {
    required this.animation,
    this.motion,
    this.lessMovement = false,
    this.picked,
    this.isPickWrong = false,
  }) : super(repaint: animation);

  final WorkshopScene scene;
  final VectorArt art;
  final Animation<double> animation;
  final WorkshopMotion? motion;
  final bool lessMovement;

  /// The tile the player has chosen.
  final Tile? picked;
  final bool isPickWrong;

  WorkshopFrame get frame =>
      WorkshopFrame.of(scene, motion: motion, progress: animation.value, lessMovement: lessMovement);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / (scene.map.width * _tile));
    final now = frame;
    final before = now.fadesFrom;
    if (before == null) return _paintFrame(canvas, now);
    _paintFrame(canvas, WorkshopFrame.of(before));
    _faded(canvas, now.progress, () => _paintFrame(canvas, now));
  }

  void _paintFrame(Canvas canvas, WorkshopFrame frame) {
    final WorkshopScene(:map, :broken, :fixed, :problem) = frame.scene;
    for (var y = 0; y < map.height; y++) {
      for (var x = 0; x < map.width; x++) {
        final tile = (x: x, y: y);
        final isWrong = tile == problem || (tile == picked && isPickWrong);
        final mark = isWrong ? _problem : (tile == picked ? _picked : null);
        _paintTile(canvas, tile, isWall: map.isWall(tile), mark: mark);
      }
    }
    if (map.dock case final dock?) _paintThing(canvas, dock, 'dock');
    for (final tile in broken.union(frame.repairing)) {
      _paintThing(canvas, tile, 'broken');
    }
    for (final tile in fixed) {
      final isRepairing = frame.repairing.contains(tile);
      _faded(canvas, isRepairing ? frame.progress : 1, () => _paintThing(canvas, tile, 'fixed'));
    }
    _paintBolt(canvas, frame);
  }

  void _paintTile(Canvas canvas, Tile tile, {required bool isWall, required _Mark? mark}) {
    final corner = _cornerOf(tile) + const Offset(_gap, _gap);
    RRect square(double height) => RRect.fromRectAndRadius(corner & Size(_square, height), _corner);
    void fill(double height, Color color) => canvas.drawRRect(square(height), Paint()..color = color);

    if (isWall) {
      fill(_square, _wallEdge);
      fill(38, _wall);
      canvas.drawLine(corner + const Offset(13, 19), corner + const Offset(32, 19), _line(_wallLine));
      return;
    }
    fill(_square, _floorEdge);
    fill(42, mark?.floor ?? _floor);
    if (mark != null) {
      final border = RRect.fromRectAndRadius(corner & const Size.square(_square), _corner).deflate(1);
      canvas.drawRRect(border, _line(mark.border));
    }
  }

  Paint _line(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4
    ..color = color;

  void _paintThing(Canvas canvas, Tile tile, String name) => _at(canvas, _cornerOf(tile) + _middle, () {
    drawShapes(canvas, art.picture(name).shapes);
  });

  void _paintBolt(Canvas canvas, WorkshopFrame frame) => _at(canvas, frame.bolt * _tile + _middle, () {
    // The picture looks to the right, which is east.
    canvas
      ..rotate(frame.quarterTurns * math.pi / 2)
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

  /// Draws with [opacity] as one picture, so that overlapping parts don't
  /// show through each other.
  void _faded(Canvas canvas, double opacity, VoidCallback paint) {
    if (opacity == 1) return paint();
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    paint();
    canvas.restore();
  }

  @override
  bool shouldRepaint(WorkshopPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.art != art ||
      oldDelegate.motion != motion ||
      oldDelegate.lessMovement != lessMovement ||
      oldDelegate.picked != picked ||
      oldDelegate.isPickWrong != isPickWrong;
}
