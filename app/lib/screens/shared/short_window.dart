import 'dart:math';

import 'package:flutter/widgets.dart';

/// Fills the window, and scrolls when it is lower than [smallest].
class ScrollsWhenShort extends StatelessWidget {
  const ScrollsWhenShort({required this.smallest, required this.child, super.key});

  final double smallest;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: SizedBox(height: max(box.maxHeight, smallest), child: child),
    ),
  );
}
