import 'package:execution_engine/execution_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:game_scene/src/workshop/workshop_painter.dart';
import 'package:robot_world/robot_world.dart';

import 'support/workshop.dart';

const time = Duration(milliseconds: 400);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VectorArt art;
  setUpAll(() async => art = await loadArt());

  late RobotWorld world;
  late WorkshopController controller;
  late int completed;

  Future<void> open(WidgetTester tester, List<String> rows, {Facing facing = Facing.east}) async {
    world = worldOf(rows, facing: facing);
    controller = WorkshopController()..show(WorkshopScene.of(world));
    addTearDown(controller.dispose);
    completed = 0;
    await pumpWorkshop(tester, controller, art);
  }

  void count(Future<void> future) => future.then((_) => completed++);

  void perform(WorldCommand command) {
    world.perform(command);
    count(controller.moveTo(WorkshopScene.of(world), time));
  }

  WorkshopFrame frame(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<WorkshopPainter>()
      .single
      .frame;

  /// Starts what was asked for. The first frame of an animation is its start.
  Future<void> begin(WidgetTester tester) => tester.pump();

  Future<void> pass(WidgetTester tester, int milliseconds) => tester.pump(Duration(milliseconds: milliseconds));

  void expectRest(WidgetTester tester) => expect(tester.binding.hasScheduledFrame, isFalse);

  testWidgets('Bolt slides to the next tile in the given time', (tester) async {
    await open(tester, ['S.']);
    perform(const MoveForward());
    await begin(tester);
    expect(frame(tester).bolt, Offset.zero);
    await pass(tester, 200);
    expect(frame(tester).bolt.dx, moreOrLessEquals(0.5, epsilon: 0.01));
    expect(completed, 0);
    await pass(tester, 199);
    expect(completed, 0);
    await pass(tester, 2);
    expect(frame(tester).bolt, const Offset(1, 0));
    expect(completed, 1);
    await tester.pumpAndSettle();
    expect(completed, 1);
    expectRest(tester);
  });

  final turns = {
    (Facing.north, TurnDirection.left): -1.5,
    (Facing.north, TurnDirection.right): -0.5,
    (Facing.west, TurnDirection.right): 2.5,
    (Facing.west, TurnDirection.left): 1.5,
  };
  for (final MapEntry(key: (facing, direction), value: halfway) in turns.entries) {
    testWidgets('from ${facing.name}, Bolt turns ${direction.name} the short way', (tester) async {
      await open(tester, ['S'], facing: facing);
      perform(Turn(direction));
      await begin(tester);
      await pass(tester, 200);
      expect(frame(tester).quarterTurns, moreOrLessEquals(halfway, epsilon: 0.01));
      await tester.pumpAndSettle();
      expect(completed, 1);
    });
  }

  testWidgets('a repair changes the machine and leaves Bolt where it is', (tester) async {
    await open(tester, ['SB']);
    world.perform(const MoveForward());
    controller.show(WorkshopScene.of(world));
    perform(const Repair());
    await begin(tester);
    await pass(tester, 200);
    expect(frame(tester).bolt, const Offset(1, 0));
    expect(frame(tester).repairing, {(x: 1, y: 0)});
    expect(frame(tester).progress, moreOrLessEquals(0.5, epsilon: 0.01));
    await tester.pumpAndSettle();
    expect(controller.scene!.fixed, {(x: 1, y: 0)});
    expect(frame(tester).repairing, isEmpty, reason: 'the broken machine is gone');
    expect(completed, 1);
  });

  testWidgets('a bump goes a quarter tile ahead and back', (tester) async {
    await open(tester, ['S'], facing: Facing.north);
    count(controller.bump(time));
    await begin(tester);
    await pass(tester, 200);
    expect(frame(tester).bolt.dy, moreOrLessEquals(-0.25, epsilon: 0.01));
    await pass(tester, 201);
    expect(frame(tester).bolt.dy, moreOrLessEquals(0, epsilon: 0.01));
    expect(completed, 1);
    expectRest(tester);
  });

  testWidgets('waiting takes its time and moves nothing', (tester) async {
    await open(tester, ['S.']);
    count(controller.wait(time));
    await begin(tester);
    await pass(tester, 200);
    expect((frame(tester).bolt, completed), (Offset.zero, 0));
    await pass(tester, 201);
    expect((frame(tester).bolt, completed), (Offset.zero, 1));
  });

  testWidgets('showing another scene ends a move at once', (tester) async {
    await open(tester, ['S..']);
    final start = controller.scene!;
    perform(const MoveForward());
    await begin(tester);
    await pass(tester, 100);
    controller.show(start);
    await tester.pump();
    expect(completed, 1);
    expect(frame(tester).bolt, Offset.zero);
    expectRest(tester);
    await pass(tester, 1000);
    expect((frame(tester).bolt, completed), (Offset.zero, 1));
  });

  testWidgets('a second move ends the first', (tester) async {
    await open(tester, ['S..']);
    perform(const MoveForward());
    await begin(tester);
    await pass(tester, 100);
    perform(const MoveForward());
    await tester.pump();
    expect(completed, 1);
    await tester.pumpAndSettle();
    expect((frame(tester).bolt, completed), (const Offset(2, 0), 2));
  });

  testWidgets('leaving in the middle of a move ends it', (tester) async {
    await open(tester, ['S.']);
    perform(const MoveForward());
    await begin(tester);
    await pass(tester, 100);
    await tester.pumpWidget(const SizedBox());
    expect(completed, 1);
    expect(tester.takeException(), isNull);
    // The frame that the move had already asked for.
    await tester.pump();
    expectRest(tester);
  });

  testWidgets('another controller can take over', (tester) async {
    await open(tester, ['S.']);
    perform(const MoveForward());
    await begin(tester);
    final other = WorkshopController()..show(WorkshopScene.of(worldOf(['..S'])));
    addTearDown(other.dispose);
    await pumpWorkshop(tester, other, art);
    expect(completed, 1);
    expect(frame(tester).bolt, const Offset(2, 0));
  });

  testWidgets('disposing the controller ends a move', (tester) async {
    await open(tester, ['S.']);
    final short = WorkshopController()..show(WorkshopScene.of(world));
    await pumpWorkshop(tester, short, art);
    count(short.wait(time));
    await begin(tester);
    await tester.pumpWidget(const SizedBox());
    short.dispose();
    await tester.pump();
    expect((completed, tester.takeException()), (1, null));
  });

  test('without a view nothing waits', () async {
    final alone = WorkshopController()..show(WorkshopScene.of(worldOf(['S.'])));
    final moved = worldOf(['S.'])..perform(const MoveForward());
    await alone.moveTo(WorkshopScene.of(moved), time);
    await alone.bump(time);
    await alone.wait(time);
    expect(alone.scene!.bolt, (x: 1, y: 0));
    alone.dispose();
  });

  testWidgets('with less movement, Bolt is never between two tiles', (tester) async {
    await open(tester, ['S.']);
    controller.lessMovement = true;
    perform(const MoveForward());
    await begin(tester);
    for (var i = 0; i < 8; i++) {
      await pass(tester, 50);
      expect(frame(tester).bolt.dx, isIn([0.0, 1.0]));
      expect(frame(tester).fadesFrom?.bolt, anyOf(isNull, (x: 0, y: 0)));
    }
    await tester.pumpAndSettle();
    count(controller.bump(time));
    await begin(tester);
    await pass(tester, 200);
    expect((frame(tester).bolt, completed), (const Offset(1, 0), 1));
    await tester.pumpAndSettle();
    expect(completed, 2);
  });

  testWidgets('a phone without animations still gives each step its time', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, ['S.']);
    count(controller.wait(time));
    await begin(tester);
    await pass(tester, 300);
    expect(completed, 0);
    await pass(tester, 101);
    expect(completed, 1);
  });

  testWidgets('a move halfway, and the same with less movement', (tester) async {
    await open(tester, ['SB']);
    perform(const MoveForward());
    await begin(tester);
    await pass(tester, 200);
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_moving.png'));
    controller
      ..show(WorkshopScene.of(worldOf(['SB'])))
      ..lessMovement = true;
    count(controller.moveTo(WorkshopScene.of(world), time));
    await begin(tester);
    await pass(tester, 200);
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_fading.png'));
  });
}
