import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/number_style.dart';
import 'run_controller.dart';

/// Shows which room is on the screen and which ones already work. While
/// editing, a tap shows another room.
class RoomTabs extends StatelessWidget {
  const RoomTabs({required this.run, required this.art, super.key});

  static const _textStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w700);

  final RunController run;
  final VectorArt art;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            top: 5,
            bottom: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(99)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (var room = 0; room < run.level.rooms.length; room++) _tab(context, room)],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _tab(BuildContext context, int room) {
    final isShown = run.room == room;
    final isPassed =
        run.state != RunState.editing && (room < run.room || run.passedRoom == room) || run.state == RunState.solved;
    final onTap = run.state == RunState.editing ? () => run.previewRoom(room) : null;
    final text = AppText.of(context);
    String label(String words) => fill(words, {'n': room + 1}, NumberStyleScope.of(context));
    final color = isShown ? AppColors.ink : const Color(0xFFCDD9FB);
    return Semantics(
      container: true,
      button: true,
      selected: isShown,
      enabled: onTap != null,
      label: label(isPassed ? text.a11yRoomDone : text.room),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: Container(
          height: 48,
          constraints: const BoxConstraints(minWidth: 48),
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: isShown ? AppColors.white : null, borderRadius: BorderRadius.circular(99)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPassed) ...[VectorIcon(art, 'check', color: color, size: 16), const SizedBox(width: 5)],
                Text(label(text.room), style: _textStyle.copyWith(color: color, height: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
