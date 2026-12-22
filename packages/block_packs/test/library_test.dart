import 'package:block_packs/block_packs.dart';
import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

void main() {
  test('there are exactly eight blocks', () {
    expect(mvpLibrary.specs.all.map((spec) => spec.type).toSet(), {
      'robot.move',
      'robot.turn',
      'robot.repair',
      'core.repeat',
      'core.if',
      'core.if_else',
      'robot.path_clear',
      'robot.on_broken',
    });
  });

  test('every block can run and be shown as Python', () {
    for (final spec in mvpLibrary.specs.all) {
      expect(mvpLibrary.executors, contains(spec.type));
      expect(mvpLibrary.emitters, contains(spec.type));
    }
  });

  test('new blocks start with the agreed settings', () {
    Object? setting(String type, String field) => mvpLibrary.specs[type]!.create('n1').fields[field];

    expect(setting('core.repeat', 'count'), 3);
    expect(setting('robot.turn', 'direction'), 'right');
    expect(setting('robot.path_clear', 'direction'), 'ahead');
  });

  test('repeat accepts 2 to 9', () {
    final count = mvpLibrary.specs['core.repeat']!.fields.single;

    expect([1, 2, 9, 10].map(count.accepts), [false, true, true, false]);
  });

  test('blocks belong to the agreed groups', () {
    final groups = {for (final spec in mvpLibrary.specs.all) spec.type: spec.category};

    expect(groups, {
      'robot.move': 'motion',
      'robot.turn': 'motion',
      'robot.repair': 'action',
      'core.repeat': 'loop',
      'core.if': 'decision',
      'core.if_else': 'decision',
      'robot.path_clear': 'decision',
      'robot.on_broken': 'decision',
    });
  });

  test('only the two questions are values', () {
    final values = mvpLibrary.specs.all.where((spec) => spec.kind == BlockKind.value).map((spec) => spec.type);

    expect(values.toSet(), {'robot.path_clear', 'robot.on_broken'});
  });

  test('refuses two packs with the same block', () {
    expect(() => BlockLibrary([corePack, corePack]), throwsArgumentError);
  });
}
