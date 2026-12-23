import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robot_world/robot_world.dart';

import 'support/workshop.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VectorArt art;
  setUpAll(() async => art = await loadArt());

  Future<WorkshopController> open(
    WidgetTester tester, {
    ValueChanged<Tile>? onTile,
    TextDirection direction = TextDirection.ltr,
  }) async {
    final controller = WorkshopController()..show(WorkshopScene.of(worldOf(['..#', 'S..'])));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: Center(
          child: WorkshopView(
            key: boardKey,
            controller: controller,
            art: art,
            describe: (_, _) => 'room',
            describeTile: (_, tile) => '${tile.x},${tile.y}',
            onTile: onTile,
          ),
        ),
      ),
    );
    return controller;
  }

  for (final direction in TextDirection.values) {
    testWidgets('each floor tile can be tapped in ${direction.name}', (tester) async {
      final taps = <Tile>[];
      await open(tester, onTile: taps.add, direction: direction);
      final corner = tester.getTopLeft(find.byKey(boardKey));
      await tester.tapAt(corner + const Offset(1, 1));
      await tester.tapAt(corner + const Offset(47, 95));
      await tester.tapAt(corner + const Offset(120, 72));
      await tester.tapAt(corner + const Offset(120, 24)); // a wall
      expect(taps, const [(x: 0, y: 0), (x: 0, y: 1), (x: 2, y: 1)]);
    });
  }

  testWidgets('a screen reader finds the room and each tile', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = await open(tester, onTile: (_) {});
    controller.pick((x: 1, y: 0));
    await tester.pump();
    expect(find.bySemanticsLabel('room'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^\d,\d$')), findsNWidgets(5));
    expect(
      tester.getSemantics(find.bySemanticsLabel('1,0')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('0,0')), isSemantics(isButton: true, isSelected: false));
    semantics.dispose();
  });

  testWidgets('without onTile there is nothing to tap', (tester) async {
    await open(tester);
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('a picked tile stays marked while Bolt moves', (tester) async {
    final controller = await open(tester, onTile: (_) {});
    controller.pick((x: 1, y: 1));
    final world = worldOf(['..#', 'S..'])..perform(const MoveForward());
    controller.moveTo(WorkshopScene.of(world), const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(controller.picked, (x: 1, y: 1));
    controller.pick((x: 2, y: 1));
    await tester.pump();
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_picked.png'));
    controller.pick((x: 2, y: 1), isWrong: true);
    await tester.pump();
    await expectLater(find.byKey(boardKey), matchesGoldenFile('goldens/workshop_picked_wrong.png'));
  });
}
