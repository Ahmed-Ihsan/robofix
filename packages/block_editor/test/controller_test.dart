import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';

import 'support/levels.dart';

void main() {
  group('adding', () {
    test('Repeat then Move puts Move inside', () {
      final c = controllerFor(loadLevel(5))
        ..addFromPalette('core.repeat')
        ..addFromPalette('robot.move');
      expect(python(c.program), 'for step in range(3):\n    robot.move()');
    });

    test('a refused edit changes nothing and says why', () {
      final c = controllerFor(loadLevel(5)); // room for 3 blocks
      for (var i = 0; i < 3; i++) {
        c.addFromPalette('robot.move');
      }
      final before = c.program;
      c.addFromPalette('robot.move');
      expect(c.program, before);
      expect(c.refusal, EditRefusal.tooManyBlocks);
      c.select(null);
      expect(c.refusal, isNull);
    });

    test('the palette has the statements of the level, in its order', () {
      expect(controllerFor(loadLevel(10)).palette, [
        'robot.move',
        'robot.turn',
        'robot.repair',
        'core.repeat',
        'core.if',
        'core.if_else',
      ]);
    });

    test('a default the level does not allow is replaced', () {
      final c = EditorController(
        specs: mvpLibrary.specs,
        starter: const Program(),
        palette: const ['robot.turn', 'core.repeat'],
        allowed: const AllowedBlocks(
          {'robot.turn', 'core.repeat'},
          choices: {
            'robot.turn': {
              'direction': ['left'],
            },
            'core.repeat': {
              'count': [5, 6],
            },
          },
        ),
      )..addFromPalette('robot.turn');
      final turn = c.selectedId!;
      expect(c.program.find(turn)!.fields, {'direction': 'left'});
      c.cycleChoice(turn, 'direction');
      expect(c.program.find(turn)!.fields, {'direction': 'left'});
      c
        ..setField(turn, 'direction', 'right')
        ..addFromPalette('core.repeat');
      expect(c.program.find(turn)!.fields, {'direction': 'left'}, reason: 'the level does not offer it');
      expect(c.program.find(c.selectedId!)!.fields, {'count': 5});
      c
        ..undo()
        ..undo();
      expect(c.canUndo, isFalse, reason: 'an edit that changes nothing is not a step');
    });
  });

  group('starting over', () {
    test('it can be undone', () {
      final c = controllerFor(loadLevel(4));
      c
        ..select(c.program.body.first.id)
        ..deleteSelected();
      final edited = c.program;
      expect(edited, isNot(loadLevel(4).starter));
      c.startOver();
      expect(c.program, loadLevel(4).starter);
      c.undo();
      expect(c.program, edited);
      c.redo();
      expect(c.program, loadLevel(4).starter);
    });

    test('a deleted starter id is never used again', () {
      final c = controllerFor(loadLevel(4));
      final starterIds = {for (final node in loadLevel(4).starter.allNodes) node.id};
      c
        ..select(c.program.body.last.id)
        ..deleteSelected()
        ..addFromPalette('robot.move');
      expect(c.selectedId, isNotNull);
      expect(starterIds, isNot(contains(c.selectedId)));
    });

    test('unfinished work is shown first', () {
      final level = loadLevel(4);
      const saved = Program(
        body: [Node(id: 's1', type: 'robot.move')],
      );
      final c = EditorController(
        specs: mvpLibrary.specs,
        starter: level.starter,
        allowed: level.allowed,
        palette: const ['robot.move'],
        program: saved,
      );
      expect(c.program, saved);
      c.startOver();
      expect(c.program, level.starter);
    });
  });

  group('selection', () {
    test('undo that removes the selected block deselects it', () {
      final c = controllerFor(loadLevel(1))
        ..addFromPalette('robot.move')
        ..undo();
      expect(c.selectedId, isNull);
    });

    test('an unknown id selects nothing', () => expect((controllerFor(loadLevel(1))..select('zz')).selectedId, isNull));

    test('a copy is selected', () {
      final c = controllerFor(loadLevel(8))..addFromPalette('core.repeat');
      final original = c.selectedId;
      c.duplicateSelected();
      expect(c.program.body.last.id, c.selectedId);
      expect(c.selectedId, isNot(original));
    });

    test('moving stops at both ends', () {
      final c = controllerFor(loadLevel(7));
      c.select(c.program.body.first.id);
      expect(c.canMoveUp, isFalse);
      c.select(c.program.body.last.id);
      expect(c.canMoveDown, isFalse);
      expect(c.canMoveUp, isTrue);
      c
        ..select(null)
        ..moveSelectedUp();
      expect(c.canMoveUp, isFalse);
      expect(c.canUndo, isFalse);
    });
  });

  test('Turn changes between right and left', () {
    final c = controllerFor(loadLevel(3))..addFromPalette('robot.turn');
    final seen = [python(c.program)];
    for (var i = 0; i < 2; i++) {
      c.cycleChoice(c.selectedId!, 'direction');
      seen.add(python(c.program));
    }
    expect(seen, ['robot.turn_right()', 'robot.turn_left()', 'robot.turn_right()']);
  });

  group('conditions', () {
    test('level 9 offers only one', () {
      final c = controllerFor(loadLevel(9))..addFromPalette('core.if_else');
      final offered = c.conditionsFor(c.selectedId!, 'condition');
      expect(offered.map((node) => (node.type, node.fields['direction'])), [('robot.path_clear', 'ahead')]);
    });

    test('one entry for each choice when the level sets no limit', () {
      final c = EditorController(
        specs: mvpLibrary.specs,
        starter: const Program(),
        palette: const ['core.if'],
        allowed: const AllowedBlocks({'core.if', 'robot.path_clear'}),
      )..addFromPalette('core.if');
      final offered = c.conditionsFor(c.selectedId!, 'condition');
      expect(offered.map((node) => node.fields['direction']), ['ahead', 'left', 'right']);
    });

    test('a new one replaces the old one and gets a new id', () {
      final c = controllerFor(loadLevel(10))..addFromPalette('core.if');
      final block = c.selectedId!;
      final [first, second] = c.conditionsFor(block, 'condition');
      c.setCondition(block, 'condition', first);
      final oldId = c.program.find(block)!.inputs['condition']!.id;
      c.setCondition(block, 'condition', second);
      expect(c.program.find(block)!.inputs['condition']!.id, isNot(oldId));
      expect(python(c.program), 'if robot.path_ahead():\n    pass');
      c.delete(c.program.find(block)!.inputs['condition']!.id);
      expect(python(c.program), 'if ___:\n    pass');
    });
  });

  group('several moves', () {
    test('they are one undo step', () {
      final c = controllerFor(loadLevel(4));
      final before = c.program;
      final ids = [for (final node in before.body) node.id];
      c.applyMoves([
        (nodeId: ids[0], to: const BodyTarget(null, mainBody, 2)),
        (nodeId: ids[2], to: const BodyTarget(null, mainBody, 0)),
      ]);
      expect([for (final node in c.program.body) node.id], [ids[2], ids[1], ids[0], ...ids.skip(3)]);
      c.undo();
      expect(c.program, before);
      expect(c.canUndo, isFalse);
    });

    test('one refused move cancels all', () {
      final c = controllerFor(loadLevel(7));
      final before = c.program;
      final [loop, last] = [for (final node in before.body) node.id];
      c.applyMoves([
        (nodeId: last, to: const BodyTarget(null, mainBody, 0)),
        (nodeId: loop, to: BodyTarget(loop, 'body', 0)),
      ]);
      expect(c.program, before);
      expect(c.refusal, EditRefusal.intoItself);
      expect(c.canUndo, isFalse);
    });
  });

  test('a reorder level cannot lose or gain blocks', () {
    final c = controllerFor(loadLevel(7));
    final before = c.program;
    c
      ..select(before.body.first.id)
      ..deleteSelected()
      ..delete(before.body.last.id)
      ..duplicateSelected()
      ..addFromPalette('robot.move');
    expect(c.palette, isEmpty);
    expect(c.program, before);
  });

  test('nothing changes while the program runs', () {
    final c = controllerFor(loadLevel(10))
      ..addFromPalette('robot.turn')
      ..addFromPalette('core.if');
    final [turn, block] = [for (final node in c.program.body) node.id];
    final condition = c.conditionsFor(block, 'condition').first;
    c.undo();
    c.redo();
    c
      ..select(turn)
      ..lock();
    final before = c.program;
    c
      ..select(block)
      ..addFromPalette('robot.move')
      ..applyMoves([(nodeId: turn, to: const BodyTarget(null, mainBody, 2))])
      ..moveSelectedUp()
      ..moveSelectedDown()
      ..duplicateSelected()
      ..deleteSelected()
      ..delete(turn)
      ..setField(turn, 'direction', 'left')
      ..cycleChoice(turn, 'direction')
      ..setCondition(block, 'condition', condition)
      ..undo()
      ..startOver();
    expect(c.program, before);
    expect((c.selectedId, c.refusal, c.canUndo, c.canRedo), (turn, null, false, false));
    c.unlock();
    expect(c.canUndo, isTrue);
  });

  test('unlocking clears the running block', () {
    final c = controllerFor(loadLevel(4));
    c
      ..lock()
      ..showActive(c.program.body.first.id);
    expect(c.activeId, isNotNull);
    c.unlock();
    expect(c.activeId, isNull);
  });

  test('a new run clears the problem of the last run', () {
    final c = controllerFor(loadLevel(4));
    c
      ..showProblem(c.program.body.first.id)
      ..lock();
    expect(c.problemId, isNull);
    // Unlocking keeps what this run found.
    c
      ..showProblem(c.program.body.first.id)
      ..unlock();
    expect(c.problemId, c.program.body.first.id);
  });

  test('an edit clears the problem', () {
    final c = controllerFor(loadLevel(4));
    c
      ..showProblem(c.program.body.first.id)
      ..addFromPalette('robot.move');
    expect(c.problemId, isNull);
  });

  test('each action tells its listeners once', () {
    var calls = 0;
    final c = controllerFor(loadLevel(8))..addListener(() => calls++);
    void expectOne(void Function() action) {
      calls = 0;
      action();
      expect(calls, 1);
    }

    expectOne(() => c.addFromPalette('core.repeat'));
    expectOne(() => c.setField(c.selectedId!, 'count', 5));
    expectOne(c.duplicateSelected);
    expectOne(c.moveSelectedUp);
    expectOne(c.deleteSelected);
    expectOne(c.undo);
    expectOne(c.redo);
    expectOne(c.startOver);
    expectOne(c.lock);
  });

  test('a run and a new problem take the place of an old refusal', () {
    final c = controllerFor(loadLevel(5));
    void refuse() {
      c.addFromPalette('robot.move');
      expect(c.refusal, EditRefusal.tooManyBlocks);
    }

    for (var i = 0; i < 3; i++) {
      c.addFromPalette('robot.move');
    }
    refuse();
    c
      ..lock()
      ..unlock();
    expect(c.refusal, isNull);
    refuse();
    c.showProblem(null);
    expect(c.refusal, isNull);
  });
}
