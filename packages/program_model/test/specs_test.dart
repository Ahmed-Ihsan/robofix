import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

void main() {
  test('a new block starts with its defaults and empty slots', () {
    expect(fakeSpecs['x.loop']!.create('n1'), loop('n1', []));
    expect(fakeSpecs['x.choose']!.create('n1'), choose('n1'));
    expect(
      fakeSpecs['x.loop']!.create('n1', fields: {'count': 6}),
      loop('n1', [], count: 6),
    );
  });

  test('knows which blocks hold others', () {
    expect(fakeSpecs['x.loop']!.isContainer, isTrue);
    expect(fakeSpecs['x.act']!.isContainer, isFalse);
  });

  test('counts statements but not conditions', () {
    final program = prog([
      choose('c', condition: yes('y'), then: [act('a')]),
    ]);

    expect(fakeSpecs.countStatements(program), 2);
  });

  test('refuses two specifications with the same type', () {
    const spec = BlockSpec(
      type: 'x.act',
      kind: BlockKind.statement,
      category: 'action',
    );

    expect(() => SpecRegistry(const [spec, spec]), throwsArgumentError);
  });

  test('fields accept only values inside their limits', () {
    const count = IntField('count', min: 2, max: 9, defaultValue: 3);
    const direction = ChoiceField('direction', [
      'left',
      'right',
    ], defaultValue: 'right');

    expect([1, 2, 9, 10, '3', 2.5].map(count.accepts), [
      false,
      true,
      true,
      false,
      false,
      false,
    ]);
    expect(['left', 'up', 1].map(direction.accepts), [true, false, false]);
  });
}
