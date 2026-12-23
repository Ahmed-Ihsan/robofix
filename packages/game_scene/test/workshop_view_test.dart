import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robot_world/robot_world.dart';

import 'support/workshop.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VectorArt art;
  setUpAll(() async => art = await loadArt());

  WorkshopController showing(RobotWorld world, {Tile? problem}) {
    final controller = WorkshopController()..show(WorkshopScene.of(world, problem: problem));
    addTearDown(controller.dispose);
    return controller;
  }

  for (final direction in TextDirection.values) {
    testWidgets('the map looks the same in ${direction.name}', (tester) async {
      final controller = showing(worldOf(['S.B', '##.', 'D..']));
      await pumpWorkshop(tester, controller, art, direction: direction);
      await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_corner.png'));
    });
  }

  testWidgets('Bolt looks in each direction', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 80)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          key: boardKey,
          children: [
            for (final facing in Facing.values)
              Expanded(
                child: WorkshopView(
                  controller: showing(worldOf(['S'], facing: facing)),
                  art: art,
                  describe: (_, _) => '',
                ),
              ),
          ],
        ),
      ),
    );
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_facings.png'));
  });

  testWidgets('machines, walls, the dock and a problem', (tester) async {
    final world = worldOf(['SBB.', '.#.#', '...D'])
      ..perform(const MoveForward())
      ..perform(const Repair())
      ..perform(const Turn(TurnDirection.left))
      ..perform(const Turn(TurnDirection.left))
      ..perform(const MoveForward());
    await pumpWorkshop(tester, showing(world, problem: world.position), art);
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_pieces.png'));
  });

  final rooms = {
    '7 by 1': ['S.....D'],
    '5 by 4': ['S....', '.....', '.....', '....D'],
    '4 by 4': ['S...', '....', '....', '...D'],
  };
  for (final MapEntry(key: name, value: rows) in rooms.entries) {
    for (final size in const [Size(320, 120), Size(328, 250), Size(700, 300)]) {
      testWidgets('a room of $name fits in ${size.width} by ${size.height}', (tester) async {
        await pumpWorkshop(tester, showing(worldOf(rows)), art, size: size);
        final board = tester.getSize(find.byType(WorkshopView));
        final tile = board.width / rows.first.length;
        expect(board.height, moreOrLessEquals(tile * rows.length));
        expect(tile, lessThanOrEqualTo(48));
        expect(board.width, lessThanOrEqualTo(size.width));
        expect(board.height, lessThanOrEqualTo(size.height));
        final fillsTheRoom =
            (board.width - size.width).abs() < 0.01 || (board.height - size.height).abs() < 0.01 || tile > 47.99;
        expect(fillsTheRoom, isTrue, reason: 'the map is as big as it can be');
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('a scene does not change when the world does', () {
    final world = worldOf(['SB']);
    final scene = WorkshopScene.of(world);
    world
      ..perform(const MoveForward())
      ..perform(const Repair())
      ..perform(const Turn(TurnDirection.right));
    expect(scene.bolt, (x: 0, y: 0));
    expect(scene.facing, Facing.east);
    expect(scene.broken, {(x: 1, y: 0)});
    expect(scene.fixed, isEmpty);
  });

  testWidgets('the room is one item for a screen reader, and follows Bolt', (tester) async {
    final semantics = tester.ensureSemantics();
    final world = worldOf(['S.']);
    final controller = showing(world);
    await pumpWorkshop(tester, controller, art);
    expect(find.bySemanticsLabel('Bolt (x: 0, y: 0)'), findsOneWidget);
    world.perform(const MoveForward());
    controller.show(WorkshopScene.of(world));
    await tester.pump();
    expect(find.bySemanticsLabel('Bolt (x: 1, y: 0)'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('without a scene there is nothing to see', (tester) async {
    final controller = WorkshopController();
    addTearDown(controller.dispose);
    await pumpWorkshop(tester, controller, art);
    expect(tester.getSize(find.byType(WorkshopView)), Size.zero);
    expect(tester.takeException(), isNull);
  });
}
