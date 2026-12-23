import 'package:material_ui/material_ui.dart';

import 'l10n/app_text.dart';
import 'screens/editor_preview/editor_preview.dart';
import 'theme/app_theme.dart';
import 'theme/font_licences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  runApp(const RoboFixApp());
}

/// Shows the editor preview until the level screen exists (Task 22).
class RoboFixApp extends StatefulWidget {
  const RoboFixApp({super.key});

  @override
  State<RoboFixApp> createState() => _RoboFixAppState();
}

class _RoboFixAppState extends State<RoboFixApp> {
  /// Null follows the phone.
  Locale? _locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppText.of(context).appTitle,
    locale: _locale,
    localizationsDelegates: AppText.localizationsDelegates,
    supportedLocales: AppText.supportedLocales,
    builder: (context, child) => Theme(data: appTheme(Localizations.localeOf(context)), child: child!),
    home: Builder(
      builder: (context) => EditorPreview(
        onLanguage: () {
          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          setState(() => _locale = Locale(isArabic ? 'en' : 'ar'));
        },
      ),
    ),
  );
}
