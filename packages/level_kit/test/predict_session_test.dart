import 'package:level_kit/level_kit.dart';
import 'package:test/test.dart';

import 'support/levels.dart';

void main() {
  test('three right answers finish the level', () {
    final level = loadLevel(6);
    final session = PredictSession(level);
    final numbers = <int>[];
    for (final round in level.rounds) {
      numbers.add(session.number);
      expect(session.current, same(round));
      expect(session.answer(round.answer), isTrue);
    }

    expect(numbers, [1, 2, 3]);
    expect(session.total, 3);
    expect(session.isComplete, isTrue);
  });

  test('a wrong round comes back after the others', () {
    final level = loadLevel(6);
    final [a, b, c] = level.rounds;
    final session = PredictSession(level);
    final seen = <(PredictRound, int)>[(session.current, session.number)];

    expect(session.answer((x: 0, y: 0)), isFalse);
    seen.add((session.current, session.number));
    session.answer(b.answer);
    seen.add((session.current, session.number));
    session.answer(c.answer);
    seen.add((session.current, session.number));
    session.answer(a.answer);

    expect(seen, [(a, 1), (b, 1), (c, 2), (a, 3)]);
    expect(session.isComplete, isTrue);
  });

  test('the last round can be tried again and again', () {
    final level = loadLevel(6);
    final session = PredictSession(level);
    for (final round in level.rounds.take(2)) {
      session.answer(round.answer);
    }
    session.answer((x: 0, y: 0));

    expect(session.current, same(level.rounds.last));
    expect(session.isComplete, isFalse);
  });

  test('a finished session has no more rounds', () {
    final level = loadLevel(6);
    final session = PredictSession(level);
    for (final round in level.rounds) {
      session.answer(round.answer);
    }

    expect(() => session.current, throwsStateError);
    expect(() => session.answer((x: 0, y: 0)), throwsStateError);
    expect(session.number, 3);
  });
}
