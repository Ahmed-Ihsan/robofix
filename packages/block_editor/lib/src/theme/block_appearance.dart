import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

/// How one type of block looks and reads. The texts are functions, so they
/// follow the current language.
final class BlockAppearance {
  const BlockAppearance({
    required this.color,
    required this.edgeColor,
    required this.icon,
    required this.label,
    required this.paletteLabel,
    required this.meaning,
    this.chipText,
    this.bodyLabel,
  });

  final Color color;

  /// The darker line along the bottom.
  final Color edgeColor;

  /// The block is null for a palette tile.
  final Widget Function(Node? node, Color color, double size) icon;

  /// May contain the names of settings and slots, such as `[count]`. The
  /// editor draws a control there.
  final String Function(BuildContext context, Node node) label;
  final String Function(BuildContext context) paletteLabel;

  /// The explanation under a line of Python.
  final String Function(BuildContext context, Node node, CodeRole role) meaning;

  /// The words on a setting's control. Without it, the value itself is shown.
  final String Function(BuildContext context, Node node, String field)? chipText;

  /// The words above a nested area, such as "Else". Null shows none.
  final String? Function(BuildContext context, String body)? bodyLabel;
}
