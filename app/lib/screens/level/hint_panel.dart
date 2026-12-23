import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:level_kit/level_kit.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import '../shared/app_sheet.dart';

/// What the player does after reading a hint.
sealed class HintChoice {
  const HintChoice();
}

/// Tries again with [visual], the picture of the hint that was shown last.
final class TryHint extends HintChoice {
  const TryHint(this.visual);

  final HintVisual? visual;
}

final class SkipLevel extends HintChoice {
  const SkipLevel();
}

/// Opens the last hint that was shown before, or the first. Returns null when
/// the panel is only closed. [onShown] hears how many hints are open now.
Future<HintChoice?> showHints(
  BuildContext context, {
  required GameContent content,
  required Level level,
  required int number,
  required HintTracker hints,
  required bool canSkip,
  required ValueChanged<int> onShown,
}) {
  // Before the panel is built, because pages below it listen to [onShown].
  if (hints.shown == 0) {
    hints.showNext();
    onShown(hints.shown);
  }
  return showAppSheet<HintChoice>(
    context,
    (_) => HintPanel(content: content, level: level, number: number, hints: hints, canSkip: canSkip, onShown: onShown),
  );
}

/// One hint at a time. The player decides when to see a bigger one.
class HintPanel extends StatefulWidget {
  const HintPanel({
    required this.content,
    required this.level,
    required this.number,
    required this.hints,
    required this.canSkip,
    required this.onShown,
    super.key,
  });

  final GameContent content;
  final Level level;
  final int number;

  /// At least one of them is shown.
  final HintTracker hints;

  /// Whether there is a level to skip to.
  final bool canSkip;
  final ValueChanged<int> onShown;

  @override
  State<HintPanel> createState() => _HintPanelState();
}

class _HintPanelState extends State<HintPanel> {
  static const _doubleTap = Duration(milliseconds: 400);

  /// The next hint takes the place of this one, so the second half of a double
  /// tap must not open one more.
  final _sinceBigger = Stopwatch();

  void _showNext() {
    widget.hints.showNext();
    widget.onShown(widget.hints.shown);
  }

  void _showBigger() {
    if (_sinceBigger.isRunning && _sinceBigger.elapsed < _doubleTap) return;
    _sinceBigger
      ..reset()
      ..start();
    setState(_showNext);
  }

  void _close(HintChoice choice) {
    if (_sinceBigger.isRunning && _sinceBigger.elapsed < _doubleTap && choice is SkipLevel) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context, choice);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final shown = widget.hints.shown;
    final words = widget.content.text(widget.number, Localizations.localeOf(context)).hints[shown - 1];
    final visual = widget.level.hints[shown - 1];
    final other = shown < HintTracker.total
        ? QuietButton(label: text.biggerHint, onPressed: _showBigger)
        : (widget.canSkip && widget.hints.canSkip
              ? QuietButton(label: text.skipForNow, onPressed: () => _close(const SkipLevel()))
              : null);
    return AppSheet(
      top: _Dots(filled: shown),
      title: fill(text.hintOf, {'n': shown, 'total': HintTracker.total}, NumberStyleScope.of(context)),
      body: [
        Semantics(liveRegion: true, child: Text(words)),
        if (visual case ExampleHint(:final program)) ...[
          const SizedBox(height: 16),
          ProgramPicture(program: program, specs: mvpLibrary.specs, theme: widget.content.editorTheme),
        ],
      ],
      buttons: [
        Row(
          spacing: 8,
          children: [
            if (other != null) Expanded(child: other),
            Expanded(
              child: MainButton(label: text.tryIt, onPressed: () => _close(TryHint(visual))),
            ),
          ],
        ),
      ],
    );
  }
}

/// How many hints are open.
class _Dots extends StatelessWidget {
  const _Dots({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (var n = 1; n <= HintTracker.total; n++)
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: n <= filled ? AppColors.marigold : AppColors.line,
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
    ],
  );
}
