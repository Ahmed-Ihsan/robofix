import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show IconButton;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Back, the title of a page, and what can be opened from it.
class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.art,
    required this.title,
    required this.onBack,
    this.color = AppColors.white,
    this.action,
    super.key,
  });

  final VectorArt art;
  final String title;
  final VoidCallback onBack;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      children: [
        HeaderButton(art: art, icon: 'back', label: AppText.of(context).back, color: color, onPressed: onBack),
        const SizedBox(width: 4),
        Expanded(
          child: Semantics(
            header: true,
            namesRoute: true,
            child: Text(
              title,
              style: TextStyle(
                fontFamily: titleFamily,
                fontFamilyFallback: titleFallback,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ),
        ?action,
      ],
    ),
  );
}

class HeaderButton extends StatelessWidget {
  const HeaderButton({
    required this.art,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.white,
    super.key,
  });

  final VectorArt art;
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: VectorIcon(art, icon, color: color),
  );
}
