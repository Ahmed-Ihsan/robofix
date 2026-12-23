import 'dart:math';

import 'package:flutter/widgets.dart';

/// Shakes its child once when [isShaking] becomes true.
class Shake extends StatefulWidget {
  const Shake({required this.isShaking, required this.child, super.key});

  final bool isShaking;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  static const _distance = 6.0;
  static const _swings = 3;

  late final _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isShaking || oldWidget.isShaking || MediaQuery.disableAnimationsOf(context)) return;
    _animation.forward(from: 0);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _animation,
    // The last swing ends where the block started.
    builder: (context, child) => Transform.translate(
      offset: Offset(_animation.isAnimating ? _distance * sin(_animation.value * _swings * 2 * pi) : 0, 0),
      child: child,
    ),
    child: widget.child,
  );
}
