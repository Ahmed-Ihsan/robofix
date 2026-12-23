import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/screens/level/hint_panel.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/art.dart';
import 'support/levels.dart';

/// Compare new pictures with "First hint" and "Last hint" in the approved
/// screens.
void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  for (final language in ['en', 'ar']) {
    Future<AppText> open(
      WidgetTester tester,
      int number, {
      int hints = 0,
      Size size = const Size(360, 740),
      double textScale = 1,
    }) async {
      await tester.pumpWidget(const SizedBox());
      await pumpPhone(
        tester,
        LevelScreen(
          content: content,
          level: loadLevel(number),
          number: number,
          program: number == 8 ? onlyRoomOneOfLevel8 : null,
          hintsShown: hints,
          onBack: () {},
          onSkip: () {},
        ),
        language: language,
        size: size,
        textScale: textScale,
      );
      return AppText.of(tester.element(find.byType(LevelScreen)));
    }

    testWidgets('pictures in $language', (tester) async {
      Future<void> compare(String name) =>
          expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/hint_${name}_$language.png'));
      final text = await open(tester, 8);
      await tester.tap(find.byTooltip(text.hint));
      await tester.pumpAndSettle();
      await compare('first');

      await open(tester, 8, hints: 3);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text(text.run));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text(text.reset));
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.tap(find.byTooltip(text.hint));
      await tester.pumpAndSettle();
      await compare('last');

      await open(tester, 8);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text(text.run));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 500));
        if (i == 0) await tester.tap(find.text(text.reset));
        await tester.pump(const Duration(milliseconds: 500));
      }
      await compare('ready');
    });

    for (final (size, scale) in const [
      (Size(320, 640), 2.0),
      (Size(740, 360), 1.0),
      (Size(568, 320), 2.0),
      (Size(360, 400), 1.0),
    ]) {
      testWidgets('every last hint fits in $language at $size and $scale', (tester) async {
        for (final number in [1, 2, 3, 4, 5, 7, 8, 9, 10]) {
          final text = await open(tester, number, hints: 3, size: size, textScale: scale);
          await tester.tap(find.byTooltip(text.hint));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'level $number');
          final button = find.descendant(of: find.byType(HintPanel), matching: find.byType(MainButton));
          expect(button.hitTestable(), findsOneWidget);
          expect((Offset.zero & size).contains(tester.getRect(button).bottomRight), isTrue);
        }
      });
    }
  }
}
