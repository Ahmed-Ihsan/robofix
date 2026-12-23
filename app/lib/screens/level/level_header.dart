import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show IconButton;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/number_style.dart';

/// Back, the level's number, and what can be done with the whole program.
class LevelHeader extends StatelessWidget {
  const LevelHeader({
    required this.art,
    required this.number,
    required this.title,
    required this.onBack,
    required this.onPython,
    this.onStartOver,
    this.hasStartOver = true,
    super.key,
  });

  final VectorArt art;
  final int number;

  /// Too long to show beside the buttons, so only screen readers get it here.
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onStartOver;

  /// False where the program cannot change.
  final bool hasStartOver;
  final VoidCallback? onPython;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final style = NumberStyleScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          _button('back', text.back, onBack),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              header: true,
              label: fill(text.levelWithTitle, {'n': number, 'title': title}, style),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  fill(text.levelNumber, {'n': number}, style),
                  style: const TextStyle(
                    fontFamily: titleFamily,
                    fontFamilyFallback: titleFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
          if (hasStartOver) _button('restart', text.startOver, onStartOver),
          _button('code', text.showPython, onPython),
        ],
      ),
    );
  }

  Widget _button(String icon, String label, VoidCallback? onPressed) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: VectorIcon(art, icon, color: AppColors.white.withValues(alpha: onPressed == null ? 0.4 : 1)),
  );
}
