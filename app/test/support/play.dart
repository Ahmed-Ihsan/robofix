import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/run_bar.dart';
import 'package:robofix/screens/level/run_controller.dart';
import 'package:robofix/screens/predict/predict_screen.dart';
import 'package:robot_world/robot_world.dart';

/// Plays a level through what is on the screen, in the current language.
class Player {
  Player(this.tester);

  final WidgetTester tester;

  EditorController get editor => tester.widget<ProgramView>(find.byType(ProgramView)).controller;
  RunController get run => tester.widget<RunBar>(find.byType(RunBar)).run;
  WorkshopController get workshop => tester.widget<WorkshopView>(find.byType(WorkshopView)).controller;
  AppText get text => AppText.of(tester.element(find.byType(LevelScreen)));

  /// Taps something after scrolling to it, as a player would.
  Future<void> touch(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> add(String type) => touch(find.byKey(ValueKey('tile $type')));

  Finder header(String id) => find.byKey(ValueKey('header $id'));

  Finder _in(String id, Finder finder) => find.descendant(of: header(id), matching: finder);

  Future<void> select(String? id) async {
    if (editor.selectedId == id) return;
    if (id != null) {
      await tester.ensureVisible(header(id));
      await tester.pumpAndSettle();
      // The grip, away from the number and the condition.
      final row = tester.getRect(header(id));
      final isRtl = Directionality.of(tester.element(header(id))) == TextDirection.rtl;
      await tester.tapAt(Offset(isRtl ? row.left + 20 : row.right - 20, row.center.dy));
    } else {
      // The free room at the end of the program.
      await tester.drag(find.byType(ProgramView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getBottomLeft(find.byType(ProgramView)) + const Offset(80, -20));
    }
    await tester.pumpAndSettle();
    expect(editor.selectedId, id);
  }

  /// Makes the program do what [wanted] does. A starter with the same blocks
  /// is repaired, and anything else is built from nothing.
  Future<void> build(Program wanted) async {
    final now = editor.program.allNodes.map((node) => node.id).toList();
    if (now.isEmpty) return _buildList(wanted.body, null, mainBody);
    expect(now, [for (final node in wanted.allNodes) node.id], reason: 'only new settings are supported');
    for (final node in wanted.allNodes) {
      await _setUp(node.id, node);
    }
  }

  Future<void> _buildList(List<Node> wanted, String? parentId, String bodyName) async {
    for (final (index, node) in wanted.indexed) {
      await select(parentId);
      await add(node.type);
      final id = editor.selectedId!;
      final place = BodyTarget(parentId, bodyName, index);
      for (var taps = 0; editor.program.locate(id)!.target != place; taps++) {
        expect(taps, lessThan(20), reason: '$node never reached $place');
        await touch(find.byTooltip(text.moveDown));
      }
      await _setUp(id, node);
      for (final MapEntry(key: name, value: body) in node.bodies.entries) {
        await _buildList(body, id, name);
      }
    }
  }

  Future<void> _setUp(String id, Node wanted) async {
    Node now() => editor.program.find(id)!;
    if (wanted.fields['count'] case final count? when now().fields['count'] != count) {
      await touch(_in(id, find.textContaining('${now().fields['count']}')).last);
      await touch(find.byKey(ValueKey('number $count')));
    }
    if (now().fields['direction'] != wanted.fields['direction']) {
      await select(id);
      await touch(find.byTooltip(text.changeDirection));
    }
    if (wanted.inputs['condition'] case final condition?) {
      await touch(_in(id, find.text(text.conditionEmpty)));
      final label = switch (condition.fields['direction']) {
        null => text.condOnBroken,
        'left' => text.condPathLeft,
        'right' => text.condPathRight,
        _ => text.condPathAhead,
      };
      await touch(find.text(label).last);
    }
  }

  Future<void> solve(Level level) async {
    await build(level.solution!);
    await tester.tap(find.text(text.run));
    await tester.pumpAndSettle();
    expect(run.state, RunState.solved);
    expect(find.text(text.fixed), findsOneWidget);
  }
}

/// Moves the given blocks to where they are in [wanted], with the arrows only.
/// For a program with one container that holds its blocks in a new order.
Future<void> reorder(WidgetTester tester, Program wanted) async {
  final player = Player(tester);
  final text = player.text;
  for (final node in wanted.allNodes) {
    final target = wanted.locate(node.id)!.target as BodyTarget;
    await player.select(node.id);
    for (var taps = 0; player.editor.program.locate(node.id)!.target != target; taps++) {
      expect(taps, lessThan(20), reason: '$node never reached $target');
      await player.touch(find.byTooltip(text.moveUp));
    }
  }
  expect(player.editor.program, wanted);
  await tester.tap(find.text(text.run));
  await tester.pumpAndSettle();
  expect(player.run.state, RunState.solved);
}

Finder floor(Tile tile) => find.byKey(ValueKey('floor ${tile.x},${tile.y}'));

/// Answers every round of a predict level, and goes on to the next page.
Future<void> predictAll(WidgetTester tester, Level level) async {
  final text = AppText.of(tester.element(find.byType(PredictScreen)));
  for (final round in level.rounds) {
    await tester.tap(floor(round.answer));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.checkAnswer));
    await tester.pumpAndSettle();
    expect(find.text(text.predictRight), findsOneWidget);
    await tester.tap(find.text(text.continueLabel));
    await tester.pumpAndSettle();
  }
  expect(find.byType(PredictScreen), findsNothing);
}
