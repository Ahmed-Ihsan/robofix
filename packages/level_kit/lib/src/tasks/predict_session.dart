import 'package:robot_world/robot_world.dart';

import '../format/level.dart';

/// The rounds of a predict level. A round answered wrongly comes back after
/// the others.
final class PredictSession {
  PredictSession(Level level) : total = level.rounds.length, _waiting = [...level.rounds];

  final int total;
  final List<PredictRound> _waiting;

  /// The round to answer now. Throws [StateError] when all are done.
  PredictRound get current => _waiting.first;

  /// Which round to show on screen, from 1 to [total].
  int get number => isComplete ? total : total - _waiting.length + 1;

  bool get isComplete => _waiting.isEmpty;

  /// Whether [tile] is where Bolt stops. Moves on to the next round.
  bool answer(Tile tile) {
    final round = current;
    final isRight = tile == round.answer;
    _waiting.removeAt(0);
    if (!isRight) _waiting.add(round);
    return isRight;
  }
}
