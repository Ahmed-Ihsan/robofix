import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/line_world.dart';

/// Writes events as short text, so whole runs are easy to compare.
String _short(ExecutionEvent event) => switch (event) {
  BlockStarted(:final nodeId) => 'start $nodeId',
  WorldChanged(:final nodeId) => 'changed $nodeId',
  ConditionChecked(:final nodeId, :final result) => 'checked $nodeId $result',
  ProgramFinished() => 'finished',
  ProgramFailed(:final reason, :final nodeId) => 'failed $nodeId $reason',
};

void main() {
  late LineWorld world;
  late Execution execution;

  List<List<String>> play(List<Node> body, String row) {
    world = LineWorld(row);
    execution = Execution(
      Program(body: body),
      executors: testExecutors,
      world: world,
    );
    final steps = <List<String>>[];
    while (execution.status == ExecutionStatus.ready || execution.status == ExecutionStatus.running) {
      steps.add(execution.step().map(_short).toList());
      expect(steps.length, lessThan(3000), reason: 'the run never ended');
    }
    return steps;
  }

  test('runs blocks in order, one per step', () {
    expect(play([go('a'), go('b')], 'S.D'), [
      ['start a', 'changed a'],
      ['start b', 'changed b', 'finished'],
    ]);
    expect(world.position, 2);
  });

  test('reports its status', () {
    execution = Execution(
      Program(body: [go('a'), go('b')]),
      executors: testExecutors,
      world: LineWorld('S..'),
    );
    expect(execution.status, ExecutionStatus.ready);
    execution.step();
    expect(execution.status, ExecutionStatus.running);
    execution.step();
    expect(execution.status, ExecutionStatus.finished);
    expect(execution.step(), isEmpty);
  });

  test('an empty program finishes at once', () {
    expect(play([], 'S'), [
      ['finished'],
    ]);
  });

  test('a check after an empty block is a step of its own', () {
    expect(
      play([
        whileTrue('w', const Node(id: 'q', type: 'clear'), [go('a'), loop('l', 2, [])]),
      ], 'S.'),
      [
        ['start w', 'checked w true'],
        ['start a', 'changed a'],
        ['start l'],
        ['checked w false', 'finished'],
      ],
    );
  });

  group('a block that is not a condition, in a condition slot, stops the run politely', () {
    test('a command does nothing in the world', () {
      expect(play([choose('c', go('a')), go('b')], 'S..'), [
        ['start c', 'failed a internal_error'],
      ]);
      expect(world.position, 0);
    });

    test('a loop', () {
      expect(
        play([
          choose('c', loop('l', 2, [go('a')])),
          go('b'),
        ], 'S..'),
        [
          ['start c', 'failed l internal_error'],
        ],
      );
      expect(world.position, 0);
    });
  });

  test('an empty loop is one step', () {
    expect(play([loop('l', 9, [])], 'S'), [
      ['start l', 'finished'],
    ]);
    expect(execution.resumeCount, 10);
  });

  test('repeats a body, then continues after it', () {
    expect(
      play([
        loop('l', 2, [go('a')]),
        go('b'),
      ], 'S...'),
      [
        ['start l'],
        ['start a', 'changed a'],
        ['start a', 'changed a'],
        ['start b', 'changed b', 'finished'],
      ],
    );
  });

  test('stops at the first failure', () {
    expect(play([go('a'), fix('b'), fix('c'), go('d')], 'SB'), [
      ['start a', 'changed a'],
      ['start b', 'changed b'],
      ['start c', 'failed c nothing_to_repair'],
    ]);
    expect(execution.status, ExecutionStatus.failed);
    expect(execution.step(), isEmpty);
  });

  test('a true condition runs Then', () {
    final steps = play([
      choose(
        'c',
        const Node(id: 'q', type: 'clear'),
        then: [go('a')],
        otherwise: [fix('b')],
      ),
    ], 'S.');

    expect(steps, [
      ['start c', 'checked c true'],
      ['start a', 'changed a', 'finished'],
    ]);
  });

  test('a false condition runs Else', () {
    final steps = play([
      choose(
        'c',
        const Node(id: 'q', type: 'broken'),
        then: [fix('a')],
        otherwise: [go('b')],
      ),
    ], 'S.');

    expect(steps, [
      ['start c', 'checked c false'],
      ['start b', 'changed b', 'finished'],
    ]);
  });

  test('a condition can hold another condition', () {
    const notClear = Node(
      id: 'n',
      type: 'not',
      inputs: {'value': Node(id: 'q', type: 'clear')},
    );

    expect(
      play([
        choose('c', notClear, then: [fix('a')]),
      ], 'S.'),
      [
        ['start c', 'checked c false', 'finished'],
      ],
    );
  });

  test('a while loop needs nothing new from the engine', () {
    expect(
      play([
        whileTrue('w', const Node(id: 'q', type: 'clear'), [go('a')]),
      ], 'S..'),
      [
        ['start w', 'checked w true'],
        ['start a', 'changed a'],
        ['checked w true'],
        ['start a', 'changed a'],
        ['checked w false', 'finished'],
      ],
    );
  });

  test('an endless empty loop is stopped', () {
    final steps = play([whileTrue('w', const Node(id: 'q', type: 'clear'), [])], 'S..');

    expect(steps, hasLength(500));
    expect(steps.last.last, 'failed w too_many_steps');
    expect(execution.resumeCount, 2001);
  });

  test('a statement may ask a question without a visible step', () {
    expect(play([const Node(id: 'a', type: 'jump'), const Node(id: 'b', type: 'jump')], 'S.'), [
      ['start a', 'changed a'],
      ['start b', 'finished'],
    ]);
  });

  test('a block that crashes ends the run politely', () {
    expect(play([go('a'), const Node(id: 'b', type: 'crash')], 'S.'), [
      ['start a', 'changed a'],
      ['start b', 'failed b internal_error'],
    ]);
  });

  test('an unknown block ends the run politely', () {
    expect(play([const Node(id: 'a', type: 'missing')], 'S.').last.last, 'failed a internal_error');
  });

  test('an empty condition ends the run politely', () {
    const noCondition = Node(id: 'c', type: 'choose', inputs: {'condition': null});

    expect(play([noCondition], 'S.').last.last, 'failed c internal_error');
  });

  test('very deep nesting does not overflow', () {
    var body = <Node>[go('a')];
    for (var i = 0; i < 1500; i++) {
      body = [loop('l$i', 2, body)];
    }

    expect(play(body, 'S.').last.last, contains(RegExp('bumped|too_many_steps')));
  });
}
