import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show IconButton, MaterialPageRoute, Scaffold, TextButton;

import '../../l10n/app_text.dart';
import '../../progress/draft_reader.dart';
import '../../progress/progress_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import '../level/level_screen.dart';

/// Temporary: a plain list of the levels that work. The station map (Task 28)
/// replaces it.
class LevelPicker extends StatefulWidget {
  const LevelPicker({required this.content, required this.progress, required this.onLanguage, super.key});

  final GameContent content;
  final ProgressStore progress;
  final VoidCallback onLanguage;

  @override
  State<LevelPicker> createState() => _LevelPickerState();
}

class _LevelPickerState extends State<LevelPicker> {
  final _damaged = <int>{};
  bool _isOpening = false;

  /// Opens a level, in place of the level [from] if there is one. Does nothing
  /// if the player has gone somewhere else before the file is read.
  Future<void> _open(int number, {Route<void>? from}) async {
    if (_isOpening) return;
    _isOpening = true;
    final navigator = Navigator.of(context);
    final progress = widget.progress;
    final asking = from ?? ModalRoute.of(context);
    bool isStillWanted() => mounted && (asking?.isCurrent ?? true);
    try {
      final level = await widget.content.level(number);
      if (!isStillWanted()) return;
      final next = GameContent.levels.where((other) => other > number).firstOrNull;
      late final Route<void> route;
      route = MaterialPageRoute<void>(
        builder: (_) => LevelScreen(
          content: widget.content,
          level: level,
          number: number,
          speed: progress.settings.speed,
          program: readDraft(level, progress.level(level.id).draft),
          onProgram: (program) => progress.setDraft(level.id, program == level.starter ? null : program),
          onBack: navigator.pop,
          onNext: next == null ? null : () => _open(next, from: route),
        ),
      );
      if (from != null) {
        navigator.pushReplacement<void, void>(route);
      } else {
        navigator.push<void>(route);
      }
    } on FormatException {
      if (!mounted) return;
      setState(() => _damaged.add(number));
      if (from != null && from.isCurrent) navigator.pop();
    } finally {
      _isOpening = false;
    }
  }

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
                    onPressed: widget.onLanguage,
                    icon: VectorIcon(widget.content.art, 'globe', color: AppColors.white),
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
        onPressed: () => _open(number),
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
              widget.content.text(number, Localizations.localeOf(context)).title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            if (_damaged.contains(number))
              Semantics(
                liveRegion: true,
                child: Text(
                  text.levelBroken,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.actionEdge),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
