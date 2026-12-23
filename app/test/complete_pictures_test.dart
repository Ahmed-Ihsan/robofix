import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/screens/complete/level_complete.dart';
import 'package:robofix/screens/complete/world_complete.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/story_sheet.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/theme/number_style.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/art.dart';
import 'support/levels.dart';

/// Compare new pictures with "Level story", "Level complete" and "Station
/// restored" in the approved screens.
void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  Widget complete(int number, {int? tidyBlocks, AfterLevel after = AfterLevel.nextLevel}) => LevelComplete(
    content: content,
    number: number,
    tidyBlocks: tidyBlocks,
    after: after,
    onContinue: () {},
    onReplay: () {},
    onMap: () {},
  );
  Widget world() => WorldComplete(content: content, onMap: () {});
  Widget story(int number) =>
      LevelScreen(content: content, level: loadLevel(number), number: number, showsStory: true, onBack: () {});

  for (final language in ['en', 'ar']) {
    for (final (name, page) in [
      ('story', () => story(8)),
      ('complete_tidy', () => complete(8, tidyBlocks: 4)),
      ('complete', () => complete(3)),
      ('world', world),
    ]) {
      testWidgets('$name in $language', (tester) async {
        await pumpPhone(tester, page(), language: language);
        await expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/${name}_$language.png'));
      });
    }
    testWidgets('complete on a turned phone in $language', (tester) async {
      await pumpPhone(tester, complete(8, tidyBlocks: 4), language: language, size: const Size(740, 360));
      await expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/complete_wide_$language.png'));
    });

    for (final (size, scale) in const [
      (Size(320, 640), 2.0),
      (Size(360, 640), 1.0),
      (Size(740, 360), 1.0),
      (Size(568, 320), 2.0),
      (Size(360, 400), 1.0),
    ]) {
      testWidgets('everything fits in $language at $size and $scale', (tester) async {
        final pages = [
          for (final number in GameContent.levels) ...[story(number), complete(number, tidyBlocks: 6)],
          complete(10, after: AfterLevel.nothing),
          complete(10, after: AfterLevel.worldComplete),
          world(),
        ];
        for (final page in pages) {
          await tester.pumpWidget(const SizedBox());
          await pumpPhone(tester, page, language: language, size: size, textScale: scale, style: NumberStyle.arabic);
          expect(tester.takeException(), isNull);
          final buttons = page is LevelScreen
              ? find.descendant(of: find.byType(StorySheet), matching: find.byType(MainButton))
              : find.byWidgetPredicate((widget) => widget is MainButton || widget is QuietButton);
          expect(buttons, findsWidgets);
          for (final button in buttons.evaluate()) {
            final rect = tester.getRect(find.byWidget(button.widget));
            expect((Offset.zero & size).contains(rect.topLeft), isTrue, reason: '$rect');
            expect((Offset.zero & size).contains(rect.bottomRight), isTrue, reason: '$rect');
            expect(rect.height, greaterThanOrEqualTo(48));
            expect(find.byWidget(button.widget).hitTestable(), findsOneWidget);
          }
        }
      });
    }
  }
}
