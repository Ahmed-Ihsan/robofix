import 'package:block_editor/block_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robofix/progress/bolt_speed.dart';
import 'package:robofix/screens/predict/predict_controller.dart';
import 'package:robot_world/robot_world.dart';

import 'support/levels.dart';

/// Without a view, every animation ends at once.
void main() {
  final level = loadLevel(6);
  late WorkshopController workshop;
  late PredictController game;
  setUp(() {
    workshop = WorkshopController();
    game = PredictController(level: level, workshop: workshop, speed: BoltSpeed.normal);
    addTearDown(game.dispose);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  Future<void> answer(Tile tile) async {
    game
      ..pick(tile)
      ..check();
    await settle();
  }

  final answers = [for (final round in level.rounds) round.answer];
  const wrong = (x: 4, y: 0);

  test('three right answers complete the level', () async {
    for (final (index, tile) in answers.indexed) {
      expect((game.state, game.round, game.total), (PredictState.choosing, index + 1, 3));
      expect(game.editor.program, level.rounds[index].program);
      await answer(tile);
      expect((game.state, game.round, workshop.scene!.bolt), (PredictState.right, index + 1, tile));
      expect(game.isSolved, index == 2);
      game.goOn();
    }
    expect(game.state, PredictState.complete);
    game
      ..pick(wrong)
      ..check()
      ..goOn();
    expect(game.state, PredictState.complete);
  });

  test('a wrong round comes back at the end', () async {
    await answer(wrong);
    expect((game.state, game.isSolved), (PredictState.wrong, false));
    expect((workshop.picked, workshop.isPickWrong), (wrong, true));
    game.goOn();
    expect((game.state, game.picked, workshop.picked), (PredictState.choosing, null, null));
    for (final index in [1, 2, 0]) {
      expect(game.editor.program, level.rounds[index].program);
      expect(game.round, lessThanOrEqualTo(3));
      await answer(answers[index]);
      expect(game.state, PredictState.right);
      game.goOn();
    }
    expect(game.state, PredictState.complete);
  });

  test('only a picked tile can be checked, and the last one counts', () async {
    game.check();
    expect(game.state, PredictState.choosing);
    game
      ..pick(wrong)
      ..pick(answers.first);
    expect(workshop.picked, answers.first);
    game.check();
    await settle();
    expect(game.state, PredictState.right);
  });

  test('taps in between change nothing', () async {
    game
      ..pick(answers.first)
      ..check()
      ..check()
      ..pick(wrong);
    expect((game.state, game.picked), (PredictState.playing, answers.first));
    game.goOn();
    expect(game.state, PredictState.playing);
    await settle();
    expect(game.state, PredictState.right);
    game
      ..pick(wrong)
      ..check()
      ..goOn()
      ..goOn();
    expect((game.state, game.round), (PredictState.choosing, 2));
  });

  test('the program is locked at every moment', () async {
    void expectLocked() {
      expect(game.editor.isLocked, isTrue, reason: '${game.state}');
      expect(game.editor.canUndo, isFalse);
    }

    expectLocked();
    game
      ..pick(answers.first)
      ..check()
      ..interrupt();
    expectLocked();
    await answer(wrong);
    expectLocked();
    game.goOn();
    expectLocked();
  });

  test('an interrupted path does not count', () async {
    game
      ..pick(wrong)
      ..check()
      ..interrupt();
    await settle();
    expect((game.state, game.round, game.picked), (PredictState.choosing, 1, wrong));
    expect(workshop.scene!.bolt, level.rooms.single.start);
    expect(game.editor.program, level.rounds.first.program);
    await answer(answers.first);
    expect(game.state, PredictState.right);
  });

  test('the hint shows Bolt until the answer is checked', () async {
    game.showHint();
    final hint = level.rounds.first.hintAt;
    expect((workshop.scene!.bolt, workshop.scene!.facing), (hint.tile, hint.facing));
    game.pick(answers.first);
    expect(workshop.scene!.bolt, hint.tile);
    game.check();
    expect(workshop.scene!.bolt, isNot(hint.tile));
    await settle();
    expect(game.state, PredictState.right);
    game.showHint();
    expect(workshop.scene!.bolt, answers.first);
  });

  test('dispose during a path is safe', () async {
    final other = PredictController(level: level, workshop: WorkshopController(), speed: BoltSpeed.fast)
      ..pick(wrong)
      ..check()
      ..dispose();
    await settle();
    expect(other.state, PredictState.playing);
  });

  test('a new round has a new editor', () async {
    final EditorController first = game.editor;
    await answer(answers.first);
    game.goOn();
    expect(game.editor, isNot(first));
  });
}
