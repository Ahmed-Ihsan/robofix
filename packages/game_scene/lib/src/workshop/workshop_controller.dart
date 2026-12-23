import 'package:flutter/foundation.dart';
import 'package:robot_world/robot_world.dart';

import 'workshop_motion.dart';
import 'workshop_scene.dart';

/// Decides what a WorkshopView shows.
///
/// Every future here completes once and never with an error: when its time is
/// over, when something else is shown, and when the view or this controller
/// goes away. Without a view it completes at once.
class WorkshopController extends ChangeNotifier {
  WorkshopScene? _scene;
  WorkshopMotion? _motion;
  int _views = 0;
  Tile? _picked;
  bool _isPickWrong = false;

  /// Fades from scene to scene instead of moving Bolt.
  bool lessMovement = false;

  /// What is shown, or will be when the present motion ends. Null before the
  /// first room is shown.
  WorkshopScene? get scene => _scene;

  /// The tile the player has chosen. It stays marked whatever is shown.
  Tile? get picked => _picked;
  bool get isPickWrong => _isPickWrong;

  void pick(Tile? tile, {bool isWrong = false}) {
    _picked = tile;
    _isPickWrong = isWrong;
    notifyListeners();
  }

  @internal
  WorkshopMotion? get motion => _motion;

  /// Shows [scene] at once.
  void show(WorkshopScene scene) {
    _stop();
    _scene = scene;
    notifyListeners();
  }

  /// Moves Bolt and changes the machines from the present scene to [after].
  Future<void> moveTo(WorkshopScene after, Duration time) {
    final before = _scene;
    if (before == null) {
      show(after);
      return Future.value();
    }
    return _start(MoveMotion(time, before: before), after);
  }

  /// Bolt hits what is ahead and comes back.
  Future<void> bump(Duration time) => _start(BumpMotion(time), _scene);

  /// Nothing moves, but the step takes its time.
  Future<void> wait(Duration time) => _start(WaitMotion(time), _scene);

  Future<void> _start(WorkshopMotion motion, WorkshopScene? scene) {
    _stop();
    _scene = scene;
    if (_views == 0) {
      motion.finish();
    } else {
      _motion = motion;
    }
    notifyListeners();
    return motion.done;
  }

  void _stop() {
    _motion?.finish();
    _motion = null;
  }

  @internal
  void attach() => _views++;

  @internal
  void detach() {
    _views--;
    if (_views == 0) _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
