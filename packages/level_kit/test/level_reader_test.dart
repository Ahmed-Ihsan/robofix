import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';
import 'package:test/test.dart';

import 'support/levels.dart';

Map<String, Object?> _program(List<Object?> body) => {'schemaVersion': 1, 'body': body};

void main() {
  Level read(Map<String, Object?> json) => levelFromJson(json, mvpLibrary.specs);

  test('reads all ten levels', () {
    for (var number = 1; number <= 10; number++) {
      final level = loadLevel(number);

      expect(level.id, levelId(number));
      expect(level.hints, hasLength(3));
    }
  });

  test('reads the parts of level 5', () {
    final level = loadLevel(5);

    expect(level.task, TaskType.build);
    expect(level.concept, 'repeat');
    expect(level.textKey, 'w1_l05');
    expect(level.goals, [Goal.allRepaired, Goal.atDock]);
    expect(level.palette.map((entry) => entry.type), ['robot.move', 'core.repeat']);
    expect((level.maxBlocks, level.tidyBlocks), (3, 2));
    expect(level.starter, const Program());
    expect(level.solution!.body.single.fields, {'count': 6});
    expect(level.hints.take(2), [null, null]);
    expect(level.hints.last, isA<ExampleHint>());
    expect((level.canDelete, level.canDuplicate), (true, true));
  });

  test('level 4 points to its Turn block', () {
    expect(loadLevel(4).hints.last, isA<HighlightHint>().having((hint) => hint.nodeId, 'nodeId', 'n4'));
  });

  test('level 6 has three rounds, each with its own hint position', () {
    final level = loadLevel(6);

    expect(level.task, TaskType.predict);
    expect(level.rounds.map((round) => round.answer), [(x: 2, y: 3), (x: 0, y: 2), (x: 3, y: 2)]);
    expect(level.rounds.map((round) => (round.hintAt.tile, round.hintAt.facing)), [
      ((x: 2, y: 1), Facing.south),
      ((x: 1, y: 1), Facing.south),
      ((x: 1, y: 1), Facing.east),
    ]);
    expect(level.hints.last, isA<RobotAtHint>());
  });

  test('level 7 allows its own blocks although its palette is empty', () {
    final level = loadLevel(7);

    expect(level.palette, isEmpty);
    expect(validateProgram(level.starter, mvpLibrary.specs, allowed: level.allowed), isEmpty);
    expect((level.canDelete, level.canDuplicate), (false, false));
    expect((level.hints.last! as PlaceHint).moves, [
      (nodeId: 'n4', to: const BodyTarget('n1', 'body', 0)),
      (nodeId: 'n5', to: const BodyTarget('n1', 'body', 1)),
    ]);
  });

  test('level 9 offers only the path ahead', () {
    Node path(String direction) => Node(id: 'q', type: 'robot.path_clear', fields: {'direction': direction});

    expect(['ahead', 'left', 'right'].map((d) => loadLevel(9).allowed.allows(path(d))), [true, false, false]);
  });

  group('refuses a level with', () {
    final changes = <String, void Function(Map<String, Object?>)>{
      'an unknown block in the palette': (json) => json['palette'] = ['robot.fly'],
      'an unknown setting in the palette': (json) => json['palette'] = [
        {
          'type': 'robot.move',
          'allow': {
            'speed': [1],
          },
        },
      ],
      'a palette choice that does not exist': (json) => json['palette'] = [
        {
          'type': 'robot.turn',
          'allow': {
            'direction': ['up'],
          },
        },
      ],
      'an unknown goal': (json) => json['goals'] = ['dance'],
      'no goals': (json) => json['goals'] = <Object?>[],
      'an unknown task': (json) => json['task'] = 'race',
      'no rooms': (json) => json['rooms'] = <Object?>[],
      'a broken map': (json) => json['rooms'] = [
        {
          'map': ['..'],
          'facing': 'east',
        },
      ],
      'an unknown facing': (json) => json['rooms'] = [
        {
          'map': ['S.D'],
          'facing': 'up',
        },
      ],
      'a dock goal but no dock': (json) => json['rooms'] = [
        {
          'map': ['S.'],
          'facing': 'east',
        },
      ],
      'no solution': (json) => json.remove('solution'),
      'an unknown block in its solution': (json) => json['solution'] = {
        'schemaVersion': 1,
        'body': [
          {'id': 'n1', 'type': 'robot.fly'},
        ],
      },
      'a command as a condition in its solution': (json) => json['solution'] = _program([
        {
          'id': 'n1',
          'type': 'core.if',
          'inputs': {
            'condition': {'id': 'n2', 'type': 'robot.move'},
          },
        },
      ]),
      'an unfinished solution': (json) => json['solution'] = _program([
        {'id': 'n1', 'type': 'core.if'},
      ]),
      'a starter block without its setting': (json) => json['starter'] = _program([
        {'id': 'n1', 'type': 'robot.turn'},
      ]),
      'a block limit below one': (json) => json['maxBlocks'] = -1,
      'a tidy number below one': (json) => json['tidyBlocks'] = 0,
      'two hints': (json) => json['hints'] = [<String, Object?>{}, <String, Object?>{}],
      'a hint pointing to a missing block': (json) => json['hints'] = [
        <String, Object?>{},
        <String, Object?>{},
        {
          'show': {'kind': 'highlight', 'node': 'gone'},
        },
      ],
      'an unknown kind of hint': (json) => json['hints'] = [
        <String, Object?>{},
        <String, Object?>{},
        {
          'show': {'kind': 'song'},
        },
      ],
      'a newer version': (json) => json['schemaVersion'] = 2,
      'no id': (json) => json.remove('id'),
    };
    for (final MapEntry(key: name, value: change) in changes.entries) {
      test(name, () {
        final json = loadLevelJson(1);
        change(json);

        expect(() => read(json), throwsA(isA<LevelFormatException>()));
      });
    }

    test('a predict program without its number', () {
      final json = loadLevelJson(6);
      ((json['rounds']! as List<Object?>).first! as Map<String, Object?>)['program'] = _program([
        {
          'id': 'n1',
          'type': 'core.repeat',
          'bodies': {'body': <Object?>[]},
        },
      ]);

      expect(() => read(json), throwsA(isA<LevelFormatException>()));
    });

    test('a hint that moves a block into a body that does not exist', () {
      final json = loadLevelJson(7);
      final show = ((json['hints']! as List<Object?>).last! as Map<String, Object?>)['show']! as Map<String, Object?>;
      ((show['moves']! as List<Object?>).first! as Map<String, Object?>)['body'] = 'bodi';

      expect(() => read(json), throwsA(isA<LevelFormatException>()));
    });

    test('a predict task but no rounds', () {
      expect(() => read(loadLevelJson(6)..remove('rounds')), throwsA(isA<LevelFormatException>()));
    });

    test('a predict answer inside a wall or outside the map', () {
      final json = loadLevelJson(6);
      ((json['rounds']! as List<Object?>).first! as Map<String, Object?>)['answer'] = [9, 9];

      expect(() => read(json), throwsA(isA<LevelFormatException>()));
    });
  });

  test('a starter may have an empty condition for the player to fill', () {
    final json = loadLevelJson(1)
      ..['starter'] = _program([
        {'id': 'n1', 'type': 'core.if'},
      ]);

    expect(read(json).starter.body, hasLength(1));
  });

  test('goals are always checked in the same order', () {
    final json = loadLevelJson(1)..['goals'] = ['at_dock', 'all_repaired'];

    expect(read(json).goals, [Goal.allRepaired, Goal.atDock]);
  });

  test('the error names the level', () {
    final json = loadLevelJson(3)..['task'] = 'race';

    expect(() => read(json), throwsA(isA<LevelFormatException>().having((e) => '$e', 'text', contains('w1_l03'))));
  });

  test('reads level texts', () {
    final texts = loadTexts('ar');

    expect(texts['w1_l08']!.title, 'الفحص أولًا');
    expect(texts['w1_l08']!.hints, hasLength(3));
  });

  test('refuses incomplete level texts', () {
    expect(
      () => levelTextsFromJson({
        'w1_l01': {
          'title': 'A',
          'story': 'B',
          'learned': 'C',
          'hints': <Object?>['one'],
        },
      }),
      throwsFormatException,
    );
  });
}
