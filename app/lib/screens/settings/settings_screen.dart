import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;

import '../../l10n/app_text.dart';
import '../../progress/bolt_speed.dart';
import '../../progress/progress.dart';
import '../../progress/progress_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../parents/parents_page.dart';
import '../shared/app_sheet.dart';
import '../shared/setting_row.dart';
import '../shared/white_page.dart';
import 'choice_sheet.dart';

/// Every change works at once.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.art, required this.progress, required this.onErased, super.key});

  // Each language in its own letters, for somebody who cannot read the other.
  static const _languageNames = {'en': 'English', 'ar': 'العربية'};
  static const _numberSamples = {NumberStyle.western: '123', NumberStyle.arabic: '١٢٣'};

  final VectorArt art;
  final ProgressStore progress;

  /// The player starts anew.
  final VoidCallback onErased;

  Settings get _settings => progress.settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress,
    builder: (context, _) {
      final text = AppText.of(context);
      return WhitePage(
        art: art,
        title: text.settings,
        children: [
          _row('speed', text.speed, _speedName(text, _settings.speed), () => _chooseSpeed(context)),
          SwitchRow(
            art: art,
            icon: 'calm',
            label: text.lessMovement,
            isOn: _settings.lessMovement,
            onChanged: (isOn) => progress.changeSettings(_settings.withLessMovement(isOn)),
          ),
          _row('globe', text.language, _languageName(text, _settings.language), () => _chooseLanguage(context)),
          if (Localizations.localeOf(context).languageCode == 'ar')
            _row(null, text.numberStyle, _numberSamples[_settings.numberStyle]!, () => _chooseNumbers(context)),
          _row('people', text.forParents, null, () => _openParents(context)),
          SettingRow(
            art: art,
            icon: VectorIcon(art, 'trash', color: AppColors.action),
            label: text.eraseProgress,
            color: AppColors.action,
            onTap: () => _erase(context),
          ),
        ],
      );
    },
  );

  Widget _row(String? icon, String label, String? value, VoidCallback onTap) => SettingRow(
    art: art,
    icon: icon == null ? const _NumbersIcon() : VectorIcon(art, icon, color: AppColors.ink),
    label: label,
    value: value,
    endIcon: 'next',
    onTap: onTap,
  );

  String _speedName(AppText text, BoltSpeed speed) => switch (speed) {
    BoltSpeed.slow => text.speedSlow,
    BoltSpeed.normal => text.speedNormal,
    BoltSpeed.fast => text.speedFast,
  };

  String _languageName(AppText text, String? language) => _languageNames[language] ?? text.languagePhone;

  Future<void> _chooseSpeed(BuildContext context) => _choose(
    context,
    title: (text) => text.speed,
    choices: (text) => [for (final speed in BoltSpeed.values) (value: speed, label: _speedName(text, speed))],
    present: _settings.speed,
    change: (speed) => _settings.withSpeed(speed),
  );

  Future<void> _chooseLanguage(BuildContext context) => _choose<String?>(
    context,
    title: (text) => text.language,
    choices: (text) => [
      for (final language in [null, ...Settings.languages]) (value: language, label: _languageName(text, language)),
    ],
    present: _settings.language,
    change: (language) => _settings.withLanguage(language),
  );

  Future<void> _chooseNumbers(BuildContext context) => _choose(
    context,
    title: (text) => text.numberStyle,
    choices: (_) => [for (final MapEntry(:key, :value) in _numberSamples.entries) (value: key, label: value)],
    present: _settings.numberStyle,
    change: (style) => _settings.withNumberStyle(style),
  );

  Future<void> _choose<T>(
    BuildContext context, {
    required String Function(AppText text) title,
    required List<Choice<T>> Function(AppText text) choices,
    required T present,
    required Settings Function(T value) change,
  }) async {
    if (!ModalRoute.of(context)!.isCurrent) return;
    final choice = await showChoices<T>(context, art: art, title: title, choices: choices, present: present);
    if (choice != null) progress.changeSettings(change(choice.value));
  }

  void _openParents(BuildContext context) {
    if (!ModalRoute.of(context)!.isCurrent) return;
    unawaited(Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ParentsPage(art: art))));
  }

  Future<void> _erase(BuildContext context) async {
    if (!ModalRoute.of(context)!.isCurrent) return;
    final mustErase = await showAppSheet<bool>(context, (_) => const _EraseQuestion());
    if (mustErase != true) return;
    unawaited(progress.erase());
    onErased();
  }
}

/// The icons have no picture for digits.
class _NumbersIcon extends StatelessWidget {
  const _NumbersIcon();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 24,
    child: FittedBox(
      child: Text('1٢', style: TextStyle(fontWeight: FontWeight.w800, height: 1.2)),
    ),
  );
}

class _EraseQuestion extends StatelessWidget {
  const _EraseQuestion();

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    void close({required bool mustErase}) {
      if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context, mustErase);
    }

    return AppSheet(
      title: text.eraseTitle,
      body: [Text(text.eraseBody)],
      buttons: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: QuietButton(label: text.cancel, onPressed: () => close(mustErase: false)),
            ),
            Expanded(
              child: MainButton(label: text.erase, onPressed: () => close(mustErase: true)),
            ),
          ],
        ),
      ],
    );
  }
}
