import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../l10n/app_text.dart';
import '../../theme/main_button.dart';
import '../../wiring/game_content.dart';
import '../shared/app_sheet.dart';

Future<void> showStory(BuildContext context, {required GameContent content, required int number}) =>
    showAppSheet<void>(context, (_) => StorySheet(content: content, number: number));

/// One or two sentences before the player starts.
class StorySheet extends StatelessWidget {
  const StorySheet({required this.content, required this.number, super.key});

  final GameContent content;
  final int number;

  @override
  Widget build(BuildContext context) {
    final words = content.text(number, Localizations.localeOf(context));
    return AppSheet(
      picture: VectorPicture(content.art, 'bolt_front', size: 120),
      title: words.title,
      body: [Text(words.story)],
      buttons: [
        MainButton(
          label: AppText.of(context).start,
          // The second tap of a double tap must not close the level too.
          onPressed: () {
            if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
