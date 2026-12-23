import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_text.dart';
import 'screens/level_picker/level_picker.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/font_licences.dart';
import 'wiring/game_content.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  runApp(const RoboFixApp());
}

class RoboFixApp extends StatefulWidget {
  const RoboFixApp({super.key});

  @override
  State<RoboFixApp> createState() => _RoboFixAppState();
}

class _RoboFixAppState extends State<RoboFixApp> {
  final _content = GameContent.load(rootBundle);

  /// Null follows the phone.
  Locale? _locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppText.of(context).appTitle,
    locale: _locale,
    localizationsDelegates: AppText.localizationsDelegates,
    supportedLocales: AppText.supportedLocales,
    builder: (context, child) => AnnotatedRegion(
      // Every screen is cobalt at the top.
      value: SystemUiOverlayStyle.light,
      child: Theme(data: appTheme(Localizations.localeOf(context)), child: child!),
    ),
    home: FutureBuilder(
      future: _content,
      builder: (context, loading) => switch (loading.data) {
        null => const ColoredBox(color: AppColors.cobalt),
        final content => LevelPicker(
          content: content,
          onLanguage: () {
            final isArabic = Localizations.localeOf(context).languageCode == 'ar';
            setState(() => _locale = Locale(isArabic ? 'en' : 'ar'));
          },
        ),
      },
    ),
  );
}
