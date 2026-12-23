import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/theme/app_theme.dart';
import 'package:robofix/theme/number_style.dart';

Future<VectorArt> loadArt() => VectorArt.load(rootBundle);

/// Shows [child] on a small phone, in one language.
Future<void> pumpPhone(
  WidgetTester tester,
  Widget child, {
  String language = 'en',
  NumberStyle style = NumberStyle.western,
  Size size = const Size(360, 740),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      localizationsDelegates: AppText.localizationsDelegates,
      supportedLocales: AppText.supportedLocales,
      theme: appTheme(Locale(language)),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: NumberStyleScope(style: style, child: child!),
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pumpAndSettle();
}
