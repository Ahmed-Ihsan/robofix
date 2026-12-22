import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

void main() {
  BodyTarget main(int index) => BodyTarget(null, mainBody, index);
  final program = prog([
    act('a'),
    loop('l', [act('b')]),
    act('c'),
  ]);

  group('a tapped palette block goes', () {
    test(
      'to the end when nothing is selected',
      () => expect(addTarget(program, fakeSpecs, null), main(3)),
    );
    test(
      'after a selected block',
      () => expect(addTarget(program, fakeSpecs, 'a'), main(1)),
    );
    test('inside a selected container, at its end', () {
      expect(
        addTarget(program, fakeSpecs, 'l'),
        const BodyTarget('l', 'body', 1),
      );
    });
    test('to the end when the selected block no longer exists', () {
      expect(addTarget(program, fakeSpecs, 'gone'), main(3));
    });
    test('after the block that owns a selected condition', () {
      final withCondition = prog([choose('i', condition: yes('y')), act('a')]);

      expect(addTarget(withCondition, fakeSpecs, 'y'), main(1));
    });
  });

  group('stepping up', () {
    test('enters the end of a container above', () {
      expect(stepUp(program, fakeSpecs, 'c'), const BodyTarget('l', 'body', 1));
    });
    test(
      'leaves a container from its first place',
      () => expect(stepUp(program, fakeSpecs, 'b'), main(1)),
    );
    test(
      'stops at the top',
      () => expect(stepUp(program, fakeSpecs, 'a'), isNull),
    );
    test('goes from Else to the end of Then', () {
      final branches = prog([
        choose('i', then: [act('a')], otherwise: [act('b')]),
      ]);

      expect(
        stepUp(branches, fakeSpecs, 'b'),
        const BodyTarget('i', 'then', 1),
      );
    });
    test('enters Else, not Then, of a decision above', () {
      final branches = prog([
        choose('i', then: [act('a')]),
        act('b'),
      ]);

      expect(
        stepUp(branches, fakeSpecs, 'b'),
        const BodyTarget('i', 'else', 0),
      );
    });
  });

  group('stepping down', () {
    test('enters the start of a container below', () {
      expect(
        stepDown(program, fakeSpecs, 'a'),
        const BodyTarget('l', 'body', 0),
      );
    });
    test(
      'leaves a container from its last place',
      () => expect(stepDown(program, fakeSpecs, 'b'), main(2)),
    );
    test(
      'stops at the bottom',
      () => expect(stepDown(program, fakeSpecs, 'c'), isNull),
    );
    test('goes from Then to the start of Else', () {
      final branches = prog([
        choose('i', then: [act('a')], otherwise: [act('b')]),
      ]);

      expect(
        stepDown(branches, fakeSpecs, 'a'),
        const BodyTarget('i', 'else', 0),
      );
    });
  });

  test(
    'a container that would be too deep swaps with its neighbour instead',
    () {
      final deep = prog([
        loop('l', [loop('m', []), loop('k', [])]),
      ]);

      expect(stepUp(deep, fakeSpecs, 'k'), const BodyTarget('l', 'body', 0));
      expect(stepDown(deep, fakeSpecs, 'm'), const BodyTarget('l', 'body', 2));
    },
  );

  test('a condition does not step', () {
    final withCondition = prog([choose('i', condition: yes('y')), act('a')]);

    expect(stepUp(withCondition, fakeSpecs, 'y'), isNull);
    expect(stepDown(withCondition, fakeSpecs, 'y'), isNull);
  });

  test(
    'stepping down again and again visits every place and ends at the bottom',
    () {
      final edits = ProgramEdits(fakeSpecs);
      var current = prog([
        act('a'),
        choose('i', then: [act('b')]),
        loop('l', []),
      ]);
      final seen = <Target>[];
      for (
        var target = stepDown(current, fakeSpecs, 'a');
        target != null;
        target = stepDown(current, fakeSpecs, 'a')
      ) {
        seen.add(target);
        current = ok(edits.move(current, 'a', target));
        expect(seen.length, lessThan(20));
      }

      expect(ids(current), ['i', 'b', 'l', 'a']);
      expect(seen, const [
        BodyTarget('i', 'then', 0),
        BodyTarget('i', 'then', 2),
        BodyTarget('i', 'else', 0),
        BodyTarget(null, mainBody, 1),
        BodyTarget('l', 'body', 0),
        BodyTarget(null, mainBody, 2),
      ]);
    },
  );
}
