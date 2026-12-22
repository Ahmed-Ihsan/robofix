import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

void main() {
  test('undo and redo walk through earlier programs', () {
    final history = EditHistory(prog([]));
    expect((history.canUndo, history.canRedo), (false, false));

    history.push(prog([act('a')]));
    history.undo();
    expect(history.current, prog([]));
    expect(history.canRedo, isTrue);

    history.redo();
    expect(history.current, prog([act('a')]));
  });

  test('a new edit clears redo', () {
    final history = EditHistory(prog([]))
      ..push(prog([act('a')]))
      ..undo()
      ..push(prog([act('b')]));

    expect(history.canRedo, isFalse);
  });

  test('an edit that changes nothing is not a step', () {
    final history = EditHistory(prog([act('a')]))..push(prog([act('a')]));

    expect(history.canUndo, isFalse);
  });

  test('undo with nothing to undo does nothing', () {
    final history = EditHistory(prog([]))
      ..undo()
      ..redo();

    expect(history.current, prog([]));
  });

  test('keeps the last 100 steps', () {
    final history = EditHistory(prog([]));
    for (var i = 0; i < 150; i++) {
      history.push(prog([act('$i')]));
    }
    var steps = 0;
    while (history.canUndo) {
      history.undo();
      steps++;
    }

    expect(steps, 100);
    expect(history.current, prog([act('49')]));
  });

  test('new ids skip the ones in use', () {
    final source = IdSource.after(prog([act('n1'), act('n3'), act('other')]));

    expect([source.next(), source.next(), source.next()], ['n2', 'n4', 'n5']);
  });
}
