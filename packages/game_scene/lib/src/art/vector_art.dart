import 'dart:convert';

import 'package:flutter/widgets.dart';

/// One line or area of a drawing.
final class ArtShape {
  const ArtShape(this.path, {this.fill, this.stroke, this.width = 0, this.cap = .butt, this.join = .miter});

  final Path path;
  final Color? fill;
  final Color? stroke;
  final double width;
  final StrokeCap cap;
  final StrokeJoin join;
}

/// An icon has no colour of its own. The place where it is used gives one.
final class ArtIcon {
  const ArtIcon(this.path, {required this.isFilled, required this.width});

  final Path path;
  final bool isFilled;
  final double width;
}

final class ArtPicture {
  const ArtPicture(this.box, this.shapes);

  final Rect box;
  final List<ArtShape> shapes;
}

/// The approved icons and pictures, stored as drawing commands.
final class VectorArt {
  VectorArt._(this._icons, this._pictures, this.iconBox);

  static const _folder = 'packages/game_scene/assets/art';

  static Future<VectorArt> load(AssetBundle bundle) async {
    final icons = jsonDecode(await bundle.loadString('$_folder/icons.json')) as Map<String, Object?>;
    final pictures = jsonDecode(await bundle.loadString('$_folder/pictures.json')) as Map<String, Object?>;
    return VectorArt._(
      (icons['icons']! as Map<String, Object?>).map((name, json) => MapEntry(name, _readIcon(json))),
      pictures.map((name, json) => MapEntry(name, _readPicture(json))),
      _readBox(icons['box']),
    );
  }

  final Map<String, ArtIcon> _icons;
  final Map<String, ArtPicture> _pictures;
  final Rect iconBox;

  Set<String> get iconNames => _icons.keys.toSet();
  Set<String> get pictureNames => _pictures.keys.toSet();

  ArtIcon icon(String name) => _icons[name] ?? (throw ArgumentError('There is no icon "$name"'));

  ArtPicture picture(String name) => _pictures[name] ?? (throw ArgumentError('There is no picture "$name"'));
}

ArtIcon _readIcon(Object? json) {
  final icon = json! as Map<String, Object?>;
  return ArtIcon(_readPath(icon['path']), isFilled: icon['filled']! as bool, width: _number(icon['width']));
}

ArtPicture _readPicture(Object? json) {
  final picture = json! as Map<String, Object?>;
  final shapes = (picture['shapes']! as List<Object?>).cast<Map<String, Object?>>();
  return ArtPicture(_readBox(picture['box']), [
    for (final shape in shapes)
      ArtShape(
        _readPath(shape['path']),
        fill: _readColor(shape['fill']),
        stroke: _readColor(shape['stroke']),
        width: _number(shape['width'] ?? 0),
        cap: StrokeCap.values.byName(shape['cap'] as String? ?? 'butt'),
        join: StrokeJoin.values.byName(shape['join'] as String? ?? 'miter'),
      ),
  ]);
}

Rect _readBox(Object? json) {
  final [left, top, width, height] = [for (final number in json! as List<Object?>) _number(number)];
  return Rect.fromLTWH(left, top, width, height);
}

/// Reads `#2fc7a0`, and the short form `#fff`.
Color? _readColor(Object? json) {
  if (json is! String) return null;
  final digits = json.substring(1);
  final full = digits.length == 3 ? digits.split('').map((digit) => digit * 2).join() : digits;
  return Color(0xFF000000 | int.parse(full, radix: 16));
}

double _number(Object? json) => (json! as num).toDouble();

Path _readPath(Object? json) {
  final path = Path();
  for (final command in (json! as List<Object?>).cast<List<Object?>>()) {
    final n = [for (final number in command.skip(1)) _number(number)];
    switch (command.first) {
      case 'M':
        path.moveTo(n[0], n[1]);
      case 'L':
        path.lineTo(n[0], n[1]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case 'Z':
        path.close();
      default:
        throw FormatException('Unknown drawing command ${command.first}');
    }
  }
  return path;
}
