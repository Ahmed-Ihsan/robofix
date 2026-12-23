import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import '../shared/blue_page.dart';

/// What comes after a solved level.
enum AfterLevel { nextLevel, worldComplete, nothing }

/// Names what the player has learned, and leads on.
class LevelComplete extends StatelessWidget {
  const LevelComplete({
    required this.content,
    required this.number,
    required this.tidyBlocks,
    required this.after,
    required this.onContinue,
    required this.onReplay,
    required this.onMap,
    super.key,
  });

  final GameContent content;
  final int number;

  /// How many blocks the program has, or null if it gets no badge.
  final int? tidyBlocks;
  final AfterLevel after;
  final VoidCallback onContinue;
  final VoidCallback onReplay;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final replay = QuietButton(label: text.replay, onPressed: onReplay, isOnBlue: true);
    return BluePage(
      picture: VectorPicture(content.art, 'bolt_front', size: 200),
      title: text.fixed,
      words: [
        BluePageText(content.text(number, Localizations.localeOf(context)).learned),
        if (tidyBlocks case final blocks?) _TidyBadge(blocks, art: content.art),
      ],
      buttons: after == AfterLevel.nothing
          ? [MainButton(label: text.stationMap, onPressed: onMap), replay]
          : [
              MainButton(
                label: after == AfterLevel.nextLevel ? text.nextLevel : text.continueLabel,
                onPressed: onContinue,
              ),
              Row(
                spacing: 8,
                children: [
                  Expanded(child: replay),
                  Expanded(
                    child: QuietButton(label: text.stationMap, onPressed: onMap, isOnBlue: true),
                  ),
                ],
              ),
            ],
    );
  }
}

class _TidyBadge extends StatelessWidget {
  const _TidyBadge(this.blocks, {required this.art});

  final int blocks;
  final VectorArt art;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 18, 9),
    decoration: const BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.all(Radius.circular(24))),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        VectorIcon(art, 'tidy', color: AppColors.marigold),
        Flexible(
          child: Text(
            fill(AppText.of(context).tidyCode(blocks), {'n': blocks}, NumberStyleScope.of(context)),
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.white),
          ),
        ),
      ],
    ),
  );
}
