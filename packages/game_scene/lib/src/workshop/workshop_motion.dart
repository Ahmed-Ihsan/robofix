import 'dart:async';

import 'workshop_scene.dart';

/// Something that takes time on the screen.
sealed class WorkshopMotion {
  WorkshopMotion(this.time);

  final Duration time;
  final _done = Completer<void>();

  Future<void> get done => _done.future;

  /// Safe to call again after the motion has ended.
  void finish() {
    if (!_done.isCompleted) _done.complete();
  }
}

/// From [before] to the scene that the controller shows now.
final class MoveMotion extends WorkshopMotion {
  MoveMotion(super.time, {required this.before});

  final WorkshopScene before;
}

final class BumpMotion extends WorkshopMotion {
  BumpMotion(super.time);
}

final class WaitMotion extends WorkshopMotion {
  WaitMotion(super.time);
}
