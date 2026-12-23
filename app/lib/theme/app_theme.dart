import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

const _titleFamily = 'Red Hat Display';
const _textFamily = 'Red Hat Text';

// The Latin typefaces come first, so 0–9 look the same in both languages.
const _titleFallback = ['Droid Arabic Kufi'];
const _textFallback = ['Noto Sans Arabic UI'];

ThemeData appTheme(Locale locale) {
  // Arabic letters reach further above and below the line.
  final height = locale.languageCode == 'ar' ? 1.5 : 1.35;
  TextStyle text(FontWeight weight) => TextStyle(
    fontFamily: _textFamily,
    fontFamilyFallback: _textFallback,
    fontSize: 16,
    fontWeight: weight,
    height: height,
    letterSpacing: 0,
    color: AppColors.ink,
  );
  final title = TextStyle(
    fontFamily: _titleFamily,
    fontFamilyFallback: _titleFallback,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: height,
    letterSpacing: 0,
    color: AppColors.ink,
  );
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.cobalt,
      primary: AppColors.cobalt,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      error: AppColors.coral,
    ),
    scaffoldBackgroundColor: AppColors.white,
    fontFamily: _textFamily,
    fontFamilyFallback: _textFallback,
    textTheme: TextTheme(
      titleLarge: title,
      bodyLarge: text(FontWeight.w500),
      bodyMedium: text(FontWeight.w500),
      labelLarge: text(FontWeight.w700),
      labelMedium: text(FontWeight.w600),
    ),
  );
}
