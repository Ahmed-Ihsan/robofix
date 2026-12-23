import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton;

import 'app_colors.dart';
import 'app_theme.dart';

const _height = 52.0;
final _shape = BorderRadius.circular(16);

/// The one thing to do next, in marigold.
class MainButton extends StatelessWidget {
  const MainButton({required this.label, required this.onPressed, this.icon, super.key});

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) => _FadedIfOff(
    isOff: onPressed == null,
    child: Container(
      height: _height,
      padding: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(color: AppColors.amber, borderRadius: _shape),
      child: _Button(
        color: AppColors.marigold,
        icon: icon,
        label: label,
        style: const TextStyle(
          fontFamily: titleFamily,
          fontFamilyFallback: titleFallback,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        onPressed: onPressed,
      ),
    ),
  );
}

/// Any other button with a word. On a blue page it is dark.
class QuietButton extends StatelessWidget {
  const QuietButton({required this.label, required this.onPressed, this.icon, this.isOnBlue = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isOnBlue;

  @override
  Widget build(BuildContext context) => _FadedIfOff(
    isOff: onPressed == null,
    child: SizedBox(
      height: _height,
      child: _Button(
        color: isOnBlue ? AppColors.deep : AppColors.bench,
        icon: icon,
        label: label,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isOnBlue ? AppColors.white : AppColors.ink),
        onPressed: onPressed,
      ),
    ),
  );
}

class _FadedIfOff extends StatelessWidget {
  const _FadedIfOff({required this.isOff, required this.child});

  final bool isOff;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(opacity: isOff ? 0.4 : 1, child: child);
}

class _Button extends StatelessWidget {
  const _Button({
    required this.color,
    required this.icon,
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final Color color;
  final Widget? icon;
  final String label;
  final TextStyle style;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      backgroundColor: color,
      disabledBackgroundColor: color,
      shape: RoundedRectangleBorder(borderRadius: _shape),
    ),
    // Large text shrinks to fit, so the buttons keep their places.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[icon, const SizedBox(width: 8)],
          Text(label, style: style, maxLines: 1),
        ],
      ),
    ),
  );
}
