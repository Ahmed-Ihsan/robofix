import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robot_world/robot_world.dart';

const boardKey = ValueKey('board');

Future<VectorArt> loadArt() => VectorArt.load(rootBundle);

RobotWorld worldOf(List<String> rows, {Facing facing = Facing.east}) => RobotWorld(RoomMap.parse(rows, facing));

/// Shows the workshop on the app's cobalt background.
Future<void> pumpWorkshop(
  WidgetTester tester,
  WorkshopController controller,
  VectorArt art, {
  Size size = const Size(360, 260),
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: const Color(0xFF2348BD),
        child: Center(
          child: RepaintBoundary(
            key: boardKey,
            child: WorkshopView(controller: controller, art: art, describe: (context, scene) => 'Bolt ${scene.bolt}'),
          ),
        ),
      ),
    ),
  );
}
