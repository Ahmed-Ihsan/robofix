import 'package:flutter/painting.dart';

/// The approved palette. Marigold is Bolt and the main action, coral is broken
/// or a mistake, and mint is fixed.
abstract final class AppColors {
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14204A);
  static const soft = Color(0xFF53608A);
  static const cobalt = Color(0xFF2348BD);
  static const onCobalt = Color(0xFFE3EAFE);
  static const deep = Color(0xFF1A368F);
  static const floor = Color(0xFFDCE6FB);
  static const bench = Color(0xFFEDF2FC);
  static const line = Color(0xFFD3DDF2);
  static const marigold = Color(0xFFFFB31F);
  static const amber = Color(0xFFD98A00);
  static const coral = Color(0xFFEF5A43);
  static const mint = Color(0xFF2FC7A0);
  static const binBackground = Color(0xFFFDE3DE);

  // Python, on ink.
  static const codeText = Color(0xFFE7EDFF);
  static const codeKeyword = Color(0xFFFFC95C);
  static const codeCall = Color(0xFF74E3C6);
  static const codeSelected = Color(0xFF33447F);
  static const codeMeaning = Color(0xFFB9C7F0);

  // Each block group, with its darker bottom edge.
  static const motion = Color(0xFF2D5BE3);
  static const motionEdge = Color(0xFF1D3FA8);
  static const action = Color(0xFFC93A22);
  static const actionEdge = Color(0xFF942614);
  static const loop = Color(0xFF0B7A64);
  static const loopEdge = Color(0xFF065444);
  static const decision = Color(0xFF7A3CC2);
  static const decisionEdge = Color(0xFF56268E);
}
