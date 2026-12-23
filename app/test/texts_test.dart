import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/main.dart';

import 'progress/fake_storage.dart';

Map<String, String> _readTexts(String language) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync()) as Map<String, Object?>).entries)
    if (!key.startsWith('@')) key: value! as String,
};

Set<String?> _tokens(String text) => {for (final match in RegExp(r'\[(\w+)\]').allMatches(text)) match[1]};

void main() {
  for (final (phone, run, direction) in [
    (const Locale('fr', 'FR'), 'Run', TextDirection.ltr),
    (const Locale('ar', 'EG'), 'تشغيل', TextDirection.rtl),
  ]) {
    testWidgets('a phone set to $phone', (tester) async {
      tester.platformDispatcher.localesTestValue = [phone];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(RoboFixApp(storage: FakeStorage()));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Navigator));
      expect(AppText.of(context).run, run);
      expect(Directionality.of(context), direction);
    });
  }

  test('both languages have the same texts with the same tokens', () {
    final english = _readTexts('en');
    final arabic = _readTexts('ar');
    expect(arabic.keys.toSet(), english.keys.toSet());
    for (final key in english.keys) {
      expect(_tokens(arabic[key]!), _tokens(english[key]!), reason: key);
    }
  });

  test('Arabic number grammar', () async {
    final text = await AppText.delegate.load(const Locale('ar'));
    expect((text.blockRepeat(2), text.chipRepeat(2)), ('كرّر [count]', 'مرتين'));
    for (var count = 3; count <= 9; count++) {
      expect((text.blockRepeat(count), text.chipRepeat(count)), ('كرّر [count] مرات', '[n]'));
    }
  });
}
