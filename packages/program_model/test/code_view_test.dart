import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

class _Act implements CodeEmitter {
  const _Act();
  @override
  void emit(Node node, CodeWriter out) => out.line('act()');
}

class _Loop implements CodeEmitter {
  const _Loop();
  @override
  void emit(Node node, CodeWriter out) => out
    ..line('for step in range(${node.fields['count']}):')
    ..body('body');
}

class _Choose implements CodeEmitter {
  const _Choose();
  @override
  void emit(Node node, CodeWriter out) => out
    ..line('if ${out.input('condition')}:')
    ..body('then')
    ..line('else:', role: CodeRole.otherwise)
    ..body('else');
}

class _Yes implements CodeEmitter {
  const _Yes();
  @override
  void emit(Node node, CodeWriter out) => out.expression('yes()');
}

void main() {
  const emitters = {
    'x.act': _Act(),
    'x.loop': _Loop(),
    'x.choose': _Choose(),
    'x.yes': _Yes(),
  };

  test('writes nested blocks with four spaces per level', () {
    final lines = codeView(
      prog([
        loop('l', [
          choose('c', then: [act('a')]),
        ]),
      ]),
      emitters,
    );

    expect(
      codeText(lines),
      'for step in range(3):\n    if ___:\n        act()\n    else:\n        pass',
    );
  });

  test('remembers which block each line belongs to', () {
    final lines = codeView(
      prog([
        loop('l', [
          choose('c', then: [act('a')]),
        ]),
      ]),
      emitters,
    );

    expect(lines.map((line) => (line.nodeId, line.role)), [
      ('l', CodeRole.head),
      ('c', CodeRole.head),
      ('a', CodeRole.head),
      ('c', CodeRole.otherwise),
      ('c', CodeRole.emptyBody),
    ]);
  });

  test('writes a condition inside its line', () {
    final lines = codeView(
      prog([
        choose(
          'c',
          condition: yes('y'),
          then: [act('a')],
          otherwise: [act('b')],
        ),
      ]),
      emitters,
    );

    expect(codeText(lines), 'if yes():\n    act()\nelse:\n    act()');
  });

  test(
    'an empty program has no lines',
    () => expect(codeView(prog([]), emitters), isEmpty),
  );
}
