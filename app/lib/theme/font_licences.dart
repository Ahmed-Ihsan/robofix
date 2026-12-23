import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Typeface, then the file with its licence text.
const fontLicences = {
  'Red Hat Display': 'red_hat_display.txt',
  'Red Hat Text': 'red_hat_text.txt',
  'Adwaita Mono': 'adwaita_mono.txt',
  'Droid Arabic Kufi': 'droid_arabic_kufi.txt',
  'Noto Sans Arabic UI': 'noto_sans_arabic_ui.txt',
};

/// Adds the typefaces to Flutter's list of licences.
void registerFontLicences() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: family, value: file) in fontLicences.entries) {
    yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString('assets/fonts/licences/$file'));
  }
});
