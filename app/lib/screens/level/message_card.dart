import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../theme/app_colors.dart';
import 'level_messages.dart';

/// Says what happened. A screen reader reads each new message by itself. When
/// there is little room, a long message scrolls.
class MessageCard extends StatelessWidget {
  const MessageCard({required this.message, required this.spoken, required this.art, this.action, super.key});

  final LevelMessage message;

  /// The message for screen readers, which also names the block it is about.
  final String spoken;
  final VectorArt art;

  /// What to do next, below the message. It never scrolls out of view.
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: message.isGood ? AppColors.mint : AppColors.coral, width: 2),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: SingleChildScrollView(child: _words())),
        if (action case final action?) ...[const SizedBox(height: 10), action],
      ],
    ),
  );

  Widget _words() => Row(
    children: [
      VectorIcon(
        art,
        message.isGood ? 'check' : 'warn',
        color: message.isGood ? AppColors.loop : AppColors.coral,
        size: 28,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Semantics(
          liveRegion: true,
          label: spoken,
          excludeSemantics: true,
          child: Text(message.text, style: const TextStyle(fontSize: 15.5)),
        ),
      ),
    ],
  );
}
