import 'package:flutter/widgets.dart';

import 'vector_art.dart';

/// Icons that point along the reading direction. Turn icons and Run never
/// mirror, because the workshop does not mirror either.
const _mirroredIcons = {'back', 'next', 'out', 'undo', 'redo', 'sound', 'calm'};

class VectorIcon extends StatelessWidget {
  VectorIcon(this.art, this.name, {required this.color, this.size = 24, super.key}) : _icon = art.icon(name);

  final VectorArt art;
  final String name;
  final Color color;
  final double size;
  final ArtIcon _icon;

  @override
  Widget build(BuildContext context) {
    final isMirrored = _mirroredIcons.contains(name) && Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      size: Size.square(size),
      painter: _ArtPainter(art.iconBox, isMirrored: isMirrored, [
        _icon.isFilled
            ? ArtShape(_icon.path, fill: color, stroke: color, width: _icon.width, cap: .round, join: .round)
            : ArtShape(_icon.path, stroke: color, width: _icon.width, cap: .round, join: .round),
      ]),
    );
  }
}

class VectorPicture extends StatelessWidget {
  VectorPicture(this.art, this.name, {required this.size, super.key}) : _picture = art.picture(name);

  final VectorArt art;
  final String name;

  /// The width. The height follows the shape of the picture.
  final double size;
  final ArtPicture _picture;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * _picture.box.height / _picture.box.width),
    painter: _ArtPainter(_picture.box, _picture.shapes),
  );
}

/// Draws [shapes] in the units of their own box.
void drawShapes(Canvas canvas, List<ArtShape> shapes) {
  for (final shape in shapes) {
    if (shape.fill case final fill?) canvas.drawPath(shape.path, Paint()..color = fill);
    if (shape.stroke case final stroke?) {
      canvas.drawPath(
        shape.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = stroke
          ..strokeWidth = shape.width
          ..strokeCap = shape.cap
          ..strokeJoin = shape.join,
      );
    }
  }
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.box, this.shapes, {this.isMirrored = false});

  final Rect box;
  final List<ArtShape> shapes;
  final bool isMirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (isMirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..scale(size.width / box.width, size.height / box.height)
      ..translate(-box.left, -box.top);
    drawShapes(canvas, shapes);
  }

  @override
  bool shouldRepaint(_ArtPainter oldDelegate) =>
      oldDelegate.isMirrored != isMirrored ||
      oldDelegate.box != box ||
      oldDelegate.shapes.length != shapes.length ||
      Iterable<int>.generate(shapes.length).any((i) {
        final (old, now) = (oldDelegate.shapes[i], shapes[i]);
        return !identical(old.path, now.path) || old.fill != now.fill || old.stroke != now.stroke;
      });
}
