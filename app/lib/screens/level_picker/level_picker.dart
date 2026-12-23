import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show IconButton, Scaffold, TextButton;

import '../../l10n/app_text.dart';
import '../../navigation/level_flow.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';

/// Temporary: a plain list of the levels that work. The station map (Task 28)
/// replaces it.
class LevelPicker extends StatelessWidget {
  const LevelPicker({required this.flow, required this.onLanguage, super.key});

  final LevelFlow flow;
  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Scaffold(
      backgroundColor: AppColors.cobalt,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 20, end: 8, top: 4, bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(text.stationName, style: _titleStyle.copyWith(color: AppColors.white)),
                    ),
                  ),
                  IconButton(
                    tooltip: text.language,
                    onPressed: onLanguage,
                    icon: VectorIcon(flow.content.art, 'globe', color: AppColors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [for (final number in GameContent.levels) _row(context, number)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _titleStyle = TextStyle(
    fontFamily: titleFamily,
    fontFamilyFallback: titleFallback,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  Widget _row(BuildContext context, int number) {
    final text = AppText.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextButton(
        key: ValueKey('level $number'),
        onPressed: () => flow.open(context, number),
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: AlignmentDirectional.centerStart,
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fill(text.levelNumber, {'n': number}, NumberStyleScope.of(context)),
              style: const TextStyle(fontSize: 14, color: AppColors.soft),
            ),
            Text(
              flow.content.text(number, Localizations.localeOf(context)).title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            ValueListenableBuilder(
              valueListenable: flow.damaged,
              builder: (_, damaged, _) => damaged != number
                  ? const SizedBox.shrink()
                  : Semantics(
                      liveRegion: true,
                      child: Text(
                        text.levelBroken,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.actionEdge),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
