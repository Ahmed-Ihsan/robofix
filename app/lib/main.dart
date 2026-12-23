import 'package:material_ui/material_ui.dart';

import 'l10n/app_text.dart';
import 'theme/app_theme.dart';
import 'theme/font_licences.dart';

void main() {
  registerFontLicences();
  runApp(const RoboFixApp());
}

/// The screens are added in milestones M2 to M4.
class RoboFixApp extends StatelessWidget {
  const RoboFixApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppText.of(context).appTitle,
    localizationsDelegates: AppText.localizationsDelegates,
    supportedLocales: AppText.supportedLocales,
    builder: (context, child) => Theme(data: appTheme(Localizations.localeOf(context)), child: child!),
    home: Builder(
      builder: (context) => Scaffold(body: Center(child: Text(AppText.of(context).appTitle))),
    ),
  );
}
