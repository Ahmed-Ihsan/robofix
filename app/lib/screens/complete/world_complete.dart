import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:robot_world/robot_world.dart';

import '../../l10n/app_text.dart';
import '../../theme/main_button.dart';
import '../../wiring/game_content.dart';
import '../shared/blue_page.dart';

/// Every level of the station is fixed.
class WorldComplete extends StatefulWidget {
  const WorldComplete({required this.content, required this.onMap, super.key});

  final GameContent content;
  final VoidCallback onMap;

  @override
  State<WorldComplete> createState() => _WorldCompleteState();
}

class _WorldCompleteState extends State<WorldComplete> {
  final _workshop = WorkshopController();

  @override
  void initState() {
    super.initState();
    // Bolt on the dock, between four machines that work again.
    final room = RoomMap.parse(const ['BSB', '.D.', 'B.B'], Facing.north);
    _workshop.show(WorkshopScene(map: room, bolt: room.dock!, facing: room.facing, fixed: room.broken));
  }

  @override
  void dispose() {
    _workshop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return BluePage(
      picture: WorkshopView(controller: _workshop, art: widget.content.art, describe: (_, _) => '', maxTile: 64),
      title: text.worldDone,
      titleSize: 40,
      words: [BluePageText(text.worldDoneBody)],
      buttons: [MainButton(label: text.stationMap, onPressed: widget.onMap)],
    );
  }
}
