import 'package:flutter/foundation.dart';

import 'workshop_scene.dart';

/// Decides what a WorkshopView shows.
class WorkshopController extends ChangeNotifier {
  WorkshopScene? _scene;

  /// Null before the first room is shown.
  WorkshopScene? get scene => _scene;

  /// Shows [scene] at once.
  void show(WorkshopScene scene) {
    _scene = scene;
    notifyListeners();
  }
}
