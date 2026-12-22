import 'dart:math';

import 'package:block_packs/block_packs.dart';
import 'package:execution_engine/execution_engine.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';
import 'package:test/test.dart';

import 'support/levels.dart';
import 'support/shorter_search.dart';

final _specs = mvpLibrary.specs;

int _depth(Program program) => program.allNodes.map((node) => program.locate(node.id)!.depth).fold(0, max);

/// Runs a predict program alone and gives the final position and facing.
(Tile, Facing) _finish(Program program, RoomMap room) {
  final world = RobotWorld(room);
  final execution = Execution(program, executors: mvpLibrary.executors, world: world);
  while (execution.step().isNotEmpty) {}
  expect(execution.status, ExecutionStatus.finished);
  return (world.position, world.facing);
}

/// Every list of [blocks] with 1 to [longest] entries.
Iterable<List<Node>> _straightLines(List<Node> blocks, int longest) sync* {
  var lists = <List<Node>>[[]];
  for (var length = 1; length <= longest; length++) {
    lists = [
      for (final list in lists)
        for (final block in blocks) [...list, block],
    ];
    yield* lists;
  }
}

void main() {
  for (var number = 1; number <= 10; number++) {
    final level = loadLevel(number);
    if (level.task == TaskType.predict) continue;

    group(level.id, () {
      final solution = level.solution!;

      test('its solution works in every room', () => expect(solves(level, solution, mvpLibrary), isTrue));

      test('its solution obeys the rules of the level', () {
        expect(validateProgram(solution, _specs, allowed: level.allowed), isEmpty);
        expect(_depth(solution), lessThanOrEqualTo(3));
        expect(_specs.countStatements(solution), lessThanOrEqualTo(level.maxBlocks ?? 1000));
      });

      test('its starting blocks do not solve it', () {
        expect(level.starter.body.isNotEmpty && solves(level, level.starter, mvpLibrary), isFalse);
      });

      test('its example hint can be drawn and is not the solution', () {
        if (level.hints.last case ExampleHint(:final program)) {
          expect(program.allNodes.map((node) => _specs[node.type]), everyElement(isNotNull));
          expect(program.body, isNot(solution.body));
        }
      });

      if (level.tidyBlocks case final tidy?) {
        test('its tidy number is the size of the solution', () => expect(_specs.countStatements(solution), tidy));

        test(
          'no shorter program solves it',
          tags: number == 10 ? 'slow' : null,
          timeout: const Timeout.factor(20),
          () async {
            expect(await existsShorterSolutionInParallel(number), isFalse);
          },
        );
      }
    });
  }

  test('only levels 6 and 7 have no tidy number', () {
    final without = [
      for (var number = 1; number <= 10; number++)
        if (loadLevel(number).tidyBlocks == null) number,
    ];

    expect(without, [6, 7]);
  });

  test('the search does find a shorter program when there is one', () {
    // Level 5 can be solved with 2 blocks, so a tidy number of 3 is too high.
    final json = loadLevelJson(5)..['tidyBlocks'] = 3;

    final level = levelFromJson(json, _specs);

    expect(existsShorterSolution(level, mvpLibrary), isTrue);
  });

  test('a search in parts together tries every program', () {
    final level = levelFromJson(loadLevelJson(5)..['tidyBlocks'] = 3, _specs);
    final found = [for (var part = 0; part < 4; part++) existsShorterSolution(level, mvpLibrary, part: part, parts: 4)];

    expect(found.where((isFound) => isFound), hasLength(1));
  });

  test('level 6: every answer and hint position is where Bolt really is', () {
    final level = loadLevel(6);
    for (final round in level.rounds) {
      final loop = round.program.body.first;
      final once = Program(
        body: [
          loop.copyWith(fields: const {'count': 1}),
        ],
      );

      expect(_finish(round.program, level.rooms.single).$1, round.answer);
      expect(_finish(once, level.rooms.single), (round.hintAt.tile, round.hintAt.facing));
    }
  });

  test('level 7: the last hint puts the first two blocks in place from any order', () {
    final level = loadLevel(7);
    final edits = ProgramEdits(_specs);
    final loop = level.starter.body.first;
    for (var seed = 0; seed <= 10; seed++) {
      final inside = [...loop.bodies['body']!];
      if (seed > 0) inside.shuffle(Random(seed));
      var program = Program(
        body: [
          loop.copyWith(bodies: {'body': inside}),
          level.starter.body.last,
        ],
      );
      for (final (:nodeId, :to) in (level.hints.last! as PlaceHint).moves) {
        program = (edits.move(program, nodeId, to) as Edited).program;
      }
      final body = program.find('n1')!.bodies['body']!;

      expect(body.map((node) => node.type).take(2), ['robot.move', 'robot.turn']);
      expect(body[1].fields, {'direction': 'right'});
      expect(program.allNodes.map((node) => node.id).toSet(), level.starter.allNodes.map((node) => node.id).toSet());
    }
  });

  group('needs a condition:', () {
    const move = Node(id: 'm', type: 'robot.move');
    const repair = Node(id: 'r', type: 'robot.repair');
    const left = Node(id: 'l', type: 'robot.turn', fields: {'direction': 'left'});
    const right = Node(id: 'r', type: 'robot.turn', fields: {'direction': 'right'});

    test('level 8 has no straight-line solution', () {
      final level = loadLevel(8);

      expect(_straightLines([move, repair], 11).any((body) => solves(level, Program(body: body), mvpLibrary)), isFalse);
    });

    test('level 9 has no straight-line solution', () {
      final level = loadLevel(9);

      expect(
        _straightLines([move, left, right], 9).any((body) => solves(level, Program(body: body), mvpLibrary)),
        isFalse,
      );
    });
  });

  test('both languages have complete text for every level', () {
    final expected = {for (var number = 1; number <= 10; number++) loadLevel(number).textKey};
    for (final language in ['en', 'ar']) {
      final texts = loadTexts(language);

      expect(texts.keys.toSet(), expected);
      for (final text in texts.values) {
        expect(
          [text.title, text.story, text.learned, ...text.hints].map((part) => part.trim()),
          everyElement(isNotEmpty),
        );
        expect(text.hints, hasLength(3));
      }
    }
  });
}
