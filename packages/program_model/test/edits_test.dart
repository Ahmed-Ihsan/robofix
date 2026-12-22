import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

void main() {
  final edits = ProgramEdits(fakeSpecs);
  BodyTarget main(int index) => BodyTarget(null, mainBody, index);

  group('insert', () {
    test('puts a block at an index', () {
      expect(
        ids(ok(edits.insert(prog([act('a'), act('b')]), act('c'), main(1)))),
        ['a', 'c', 'b'],
      );
    });

    test('leaves the original program unchanged', () {
      final before = prog([act('a')]);
      ok(edits.insert(before, act('b'), main(0)));

      expect(ids(before), ['a']);
    });

    test('puts a block inside another', () {
      final after = ok(
        edits.insert(
          prog([loop('l', [])]),
          act('a'),
          const BodyTarget('l', 'body', 0),
        ),
      );

      expect(idsIn(after, 'l', 'body'), ['a']);
    });

    test('treats an index past the end as the end', () {
      expect(ids(ok(edits.insert(prog([act('a')]), act('b'), main(99)))), [
        'a',
        'b',
      ]);
    });

    test('replaces the condition in a filled slot', () {
      final after = ok(
        edits.insert(
          prog([choose('c', condition: yes('y'))]),
          no('n'),
          const InputTarget('c', 'condition'),
        ),
      );

      expect(ids(after), ['c', 'n']);
    });

    test('refuses a statement in a condition slot', () {
      expect(
        refusal(
          edits.insert(
            prog([choose('c')]),
            act('a'),
            const InputTarget('c', 'condition'),
          ),
        ),
        EditRefusal.wrongKind,
      );
    });

    test('refuses a number in a yes-or-no slot', () {
      const five = Node(id: 'f', type: 'x.five');

      expect(
        refusal(
          edits.insert(
            prog([choose('c')]),
            five,
            const InputTarget('c', 'condition'),
          ),
        ),
        EditRefusal.wrongKind,
      );
    });

    test('refuses a condition in the list of statements', () {
      expect(
        refusal(edits.insert(prog([]), yes('y'), main(0))),
        EditRefusal.wrongKind,
      );
    });

    test('refuses a place that does not exist', () {
      expect(
        refusal(
          edits.insert(prog([]), act('a'), const BodyTarget('gone', 'body', 0)),
        ),
        EditRefusal.notFound,
      );
      expect(
        refusal(
          edits.insert(
            prog([act('a')]),
            act('b'),
            const BodyTarget('a', 'body', 0),
          ),
        ),
        EditRefusal.notFound,
      );
    });
  });

  group('nesting', () {
    final twoDeep = prog([
      loop('l', [loop('m', [])]),
    ]);

    test('allows a simple block at depth 3', () {
      expect(
        ids(
          ok(edits.insert(twoDeep, act('a'), const BodyTarget('m', 'body', 0))),
        ),
        ['l', 'm', 'a'],
      );
    });

    test('refuses a container at depth 3', () {
      expect(
        refusal(
          edits.insert(
            twoDeep,
            loop('k', []),
            const BodyTarget('m', 'body', 0),
          ),
        ),
        EditRefusal.tooDeep,
      );
    });

    test('checks what is inside a block that moves', () {
      final program = prog([
        loop('l', []),
        loop('m', [loop('k', [])]),
      ]);

      expect(
        refusal(edits.move(program, 'm', const BodyTarget('l', 'body', 0))),
        EditRefusal.tooDeep,
      );
    });
  });

  group('block limit', () {
    final limited = ProgramEdits(
      fakeSpecs,
      limits: const EditLimits(maxBlocks: 1),
    );

    test('does not count conditions', () {
      final after = ok(
        limited.insert(
          prog([choose('c')]),
          yes('y'),
          const InputTarget('c', 'condition'),
        ),
      );

      expect(
        refusal(limited.insert(after, act('a'), main(1))),
        EditRefusal.tooManyBlocks,
      );
    });

    test('applies to copies', () {
      final program = prog([act('n1')]);

      expect(
        refusal(limited.duplicate(program, 'n1', IdSource.after(program))),
        EditRefusal.tooManyBlocks,
      );
    });
  });

  group('move', () {
    final abc = prog([act('a'), act('b'), act('c')]);

    test('down in the same list lands before the old index', () {
      expect(ids(ok(edits.move(abc, 'a', main(2)))), ['b', 'a', 'c']);
      expect(ids(ok(edits.move(abc, 'a', main(3)))), ['b', 'c', 'a']);
    });

    test('up in the same list lands at the index', () {
      expect(ids(ok(edits.move(abc, 'c', main(0)))), ['c', 'a', 'b']);
    });

    test('to its own place changes nothing', () {
      expect(ok(edits.move(abc, 'b', main(1))), abc);
      expect(ok(edits.move(abc, 'b', main(2))), abc);
    });

    test('takes everything inside along', () {
      final program = prog([
        loop('l', [act('a')]),
        choose('c'),
      ]);
      final after = ok(
        edits.move(program, 'l', const BodyTarget('c', 'else', 0)),
      );

      expect(ids(after), ['c', 'l', 'a']);
    });

    test('refuses to move a block into itself', () {
      final program = prog([
        loop('l', [loop('m', [])]),
      ]);

      expect(
        refusal(edits.move(program, 'l', const BodyTarget('m', 'body', 0))),
        EditRefusal.intoItself,
      );
      expect(
        refusal(edits.move(program, 'l', const BodyTarget('l', 'body', 0))),
        EditRefusal.intoItself,
      );
    });

    test('swaps the conditions of two slots', () {
      final program = prog([
        choose('c', condition: yes('y')),
        choose('d', condition: no('n')),
      ]);
      final after = ok(
        edits.move(program, 'y', const InputTarget('d', 'condition')),
      );

      expect(after.find('c')!.inputs['condition'], no('n'));
      expect(after.find('d')!.inputs['condition'], yes('y'));
    });

    test('of a condition to an empty slot leaves the old one empty', () {
      final program = prog([choose('c', condition: yes('y')), choose('d')]);
      final after = ok(
        edits.move(program, 'y', const InputTarget('d', 'condition')),
      );

      expect(after.find('c')!.inputs, {'condition': null});
      expect(after.find('d')!.inputs['condition'], yes('y'));
    });

    test('of a condition to its own slot changes nothing', () {
      final program = prog([choose('c', condition: yes('y'))]);

      expect(
        ok(edits.move(program, 'y', const InputTarget('c', 'condition'))),
        program,
      );
    });

    test('refuses an unknown block', () {
      expect(refusal(edits.move(abc, 'gone', main(0))), EditRefusal.notFound);
    });
  });

  group('remove', () {
    test('takes out a block and everything inside it', () {
      final program = prog([
        loop('l', [act('a')]),
        act('b'),
      ]);

      expect(ids(ok(edits.remove(program, 'l'))), ['b']);
      expect(ids(ok(edits.remove(program, 'a'))), ['l', 'b']);
    });

    test('empties a condition slot but keeps the slot', () {
      final after = ok(
        edits.remove(prog([choose('c', condition: yes('y'))]), 'y'),
      );

      expect(after.find('c')!.inputs, {'condition': null});
    });

    test('refuses an unknown block', () {
      expect(refusal(edits.remove(prog([]), 'gone')), EditRefusal.notFound);
    });
  });

  group('duplicate', () {
    test('gives every copied block a new id, directly after the original', () {
      final program = prog([
        loop('n1', [act('n2')]),
        act('n5'),
      ]);
      final after = ok(edits.duplicate(program, 'n1', IdSource.after(program)));

      expect(ids(after), ['n1', 'n2', 'n3', 'n4', 'n5']);
      expect(idsIn(after, 'n3', 'body'), ['n4']);
    });

    test('copies the condition too', () {
      final program = prog([choose('n1', condition: yes('n2'))]);
      final after = ok(edits.duplicate(program, 'n1', IdSource.after(program)));

      expect(ids(after), ['n1', 'n2', 'n3', 'n4']);
      expect(after.find('n4')!.type, 'x.yes');
    });

    test('refuses to copy a condition, because its slot is full', () {
      final program = prog([choose('n1', condition: yes('n2'))]);

      expect(
        refusal(edits.duplicate(program, 'n2', IdSource.after(program))),
        EditRefusal.wrongKind,
      );
    });
  });

  group('setField', () {
    test('changes a setting', () {
      expect(
        ok(edits.setField(prog([loop('l', [])]), 'l', 'count', 9))
            .find('l')!
            .fields,
        {'count': 9},
      );
    });

    test('refuses a value outside its limits, or an unknown setting', () {
      expect(
        refusal(edits.setField(prog([loop('l', [])]), 'l', 'count', 10)),
        EditRefusal.badValue,
      );
      expect(
        refusal(edits.setField(prog([loop('l', [])]), 'l', 'speed', 3)),
        EditRefusal.badValue,
      );
    });
  });
}
