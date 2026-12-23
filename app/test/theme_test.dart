import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/theme/app_theme.dart';
import 'package:robofix/theme/font_licences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every typeface in the theme ships with the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final language in ['en', 'ar']) {
      final styles = appTheme(Locale(language)).textTheme;
      for (final style in [styles.titleLarge!, styles.bodyMedium!, styles.labelLarge!]) {
        for (final family in [style.fontFamily!, ...style.fontFamilyFallback!]) {
          expect(pubspec, contains('family: $family\n'));
        }
      }
    }
  });

  test('Arabic lines are taller', () {
    expect(appTheme(const Locale('en')).textTheme.bodyMedium!.height, 1.35);
    expect(appTheme(const Locale('ar')).textTheme.bodyMedium!.height, 1.5);
  });

  test('every typeface shows its licence', () async {
    registerFontLicences();
    final entries = await LicenseRegistry.licenses.toList();
    for (final family in fontLicences.keys) {
      final entry = entries.singleWhere((entry) => entry.packages.contains(family));
      expect(entry.paragraphs.length, greaterThan(5), reason: family);
    }
    expect(fontLicences, hasLength(5));
  });
}
