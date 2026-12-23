import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_text.dart';
import 'progress/progress.dart';
import 'progress/progress_repository.dart';
import 'progress/progress_store.dart';
import 'screens/level_picker/level_picker.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/font_licences.dart';
import 'theme/number_style.dart';
import 'wiring/game_content.dart';
import 'wiring/phone_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  runApp(RoboFixApp(storage: PhoneStorage()));
}

class RoboFixApp extends StatefulWidget {
  const RoboFixApp({required this.storage, super.key});

  final TextStorage storage;

  @override
  State<RoboFixApp> createState() => _RoboFixAppState();
}

class _RoboFixAppState extends State<RoboFixApp> {
  late final AppLifecycleListener _lifecycle;

  // Null until the files and the player's progress are read.
  GameContent? _content;
  ProgressStore? _progress;
  Settings _settings = const Settings();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: () => _progress?.flush());
    unawaited(_load());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _progress?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repository = SavedProgress(widget.storage);
    final (content, saved) = await (GameContent.load(rootBundle), repository.load()).wait;
    if (!mounted) return;
    final progress = ProgressStore(
      repository: repository,
      progress: saved.progress,
      levelIds: [for (final number in GameContent.levels) GameContent.idOf(number)],
    )..addListener(_followSettings);
    setState(() {
      _content = content;
      _progress = progress;
      _settings = progress.settings;
    });
  }

  void _followSettings() {
    final settings = _progress!.settings;
    if (!identical(settings, _settings)) setState(() => _settings = settings);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppText.of(context).appTitle,
    locale: switch (_settings.language) {
      null => null,
      final language => Locale(language),
    },
    localizationsDelegates: AppText.localizationsDelegates,
    supportedLocales: AppText.supportedLocales,
    builder: _withSettings,
    home: switch ((_content, _progress)) {
      (final content?, final progress?) => LevelPicker(
        content: content,
        progress: progress,
        onLanguage: () => _switchLanguage(progress),
      ),
      _ => const ColoredBox(color: AppColors.cobalt),
    },
  );

  /// What every screen takes from the settings.
  Widget _withSettings(BuildContext context, Widget? child) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: _settings.lessMovement || MediaQuery.disableAnimationsOf(context)),
      child: NumberStyleScope(
        style: isArabic ? _settings.numberStyle : NumberStyle.western,
        child: AnnotatedRegion(
          // Every screen is cobalt at the top.
          value: SystemUiOverlayStyle.light,
          child: Theme(data: appTheme(locale), child: child!),
        ),
      ),
    );
  }

  void _switchLanguage(ProgressStore progress) {
    final now = _settings.language ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    progress.changeSettings(_settings.withLanguage(now == 'ar' ? 'en' : 'ar'));
  }
}
