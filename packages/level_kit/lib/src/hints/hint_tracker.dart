/// Decides when the hint button glows and when a player may skip a level.
final class HintTracker {
  HintTracker({this._shown = 0});

  static const total = 3;
  static const _failuresBeforeGlow = 2;

  int _shown;
  int _failuresSinceHint = 0;

  /// How many hints have been opened.
  int get shown => _shown;

  bool get glows => _shown < total && _failuresSinceHint >= _failuresBeforeGlow;

  /// All hints are open and the player has failed once more since then.
  bool get canSkip => _shown == total && _failuresSinceHint > 0;

  void recordFailure() => _failuresSinceHint++;

  void showNext() {
    if (_shown == total) return;
    _shown++;
    _failuresSinceHint = 0;
  }
}
