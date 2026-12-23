import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../l10n/app_text.dart';
import '../../theme/main_button.dart';
import '../level/level_messages.dart';
import '../level/message_card.dart';
import '../shared/blue_page.dart';
import '../shared/page_header.dart';

/// The first page.
class StartScreen extends StatelessWidget {
  const StartScreen({
    required this.art,
    required this.wasReset,
    required this.onPlay,
    required this.onSettings,
    super.key,
  });

  final VectorArt art;

  /// Saved progress could not be read.
  final bool wasReset;
  final VoidCallback onPlay;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final message = LevelMessage(text.saveReset);
    return BluePage(
      top: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: HeaderButton(art: art, icon: 'gear', label: text.settings, onPressed: onSettings),
        ),
      ),
      picture: VectorPicture(art, 'bolt_front', size: 230),
      title: text.appTitle,
      titleSize: 60,
      words: [
        BluePageText(text.tagline),
        if (wasReset)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: MessageCard(message: message, spoken: message.text, art: art),
          ),
      ],
      buttons: [MainButton(label: text.play, onPressed: onPlay)],
    );
  }
}
