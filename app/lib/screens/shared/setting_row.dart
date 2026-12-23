import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show InkWell, Material;

import '../../theme/app_colors.dart';

/// One line of a white page. It opens something, and shows its present [value].
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.art,
    required this.label,
    required this.onTap,
    this.icon,
    this.value,
    this.endIcon,
    this.color = AppColors.ink,
    super.key,
  });

  final VectorArt art;
  final Widget? icon;
  final String label;
  final String? value;

  /// Shows that a page or a sheet opens.
  final String? endIcon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: label,
    value: value,
    onTap: onTap,
    excludeSemantics: true,
    child: _Line(
      onTap: onTap,
      icon: icon,
      end: endIcon == null ? null : VectorIcon(art, endIcon!, color: AppColors.soft, size: 20),
      // With large text the value goes below the label.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 14,
        children: [
          Text(label, style: TextStyle(color: color)),
          if (value case final value?) Text(value, style: const TextStyle(color: AppColors.soft)),
        ],
      ),
    ),
  );
}

/// One line that is on or off.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.art,
    required this.icon,
    required this.label,
    required this.isOn,
    required this.onChanged,
    super.key,
  });

  final VectorArt art;
  final String icon;
  final String label;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    toggled: isOn,
    label: label,
    onTap: () => onChanged(!isOn),
    excludeSemantics: true,
    child: _Line(
      onTap: () => onChanged(!isOn),
      icon: VectorIcon(art, icon, color: AppColors.ink),
      end: _Switch(isOn: isOn),
      child: Text(label),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.onTap, required this.icon, required this.end, required this.child});

  static const _height = 62.0;

  final VoidCallback onTap;
  final Widget? icon;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.white,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: _height),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            if (icon case final icon?) ...[icon, const SizedBox(width: 14)],
            Expanded(child: child),
            if (end case final end?) ...[const SizedBox(width: 6), end],
          ],
        ),
      ),
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch({required this.isOn});

  static const _off = Color(0xFF7C8AB0);

  final bool isOn;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 150),
    width: 54,
    height: 32,
    padding: const EdgeInsets.all(4),
    alignment: isOn ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
    decoration: BoxDecoration(color: isOn ? AppColors.loop : _off, borderRadius: BorderRadius.circular(99)),
    child: const SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
      ),
    ),
  );
}
