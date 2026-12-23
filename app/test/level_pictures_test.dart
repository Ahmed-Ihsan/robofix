import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/art.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// Compare new pictures with the approved screens before accepting them.
void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  for (final language in ['en', 'ar']) {
    Future<Player> open(WidgetTester tester, int number, {Program? program, Size size = const Size(360, 740)}) async {
      await pumpPhone(
        tester,
        LevelScreen(
          content: content,
          level: loadLevel(number),
          number: number,
          program: program,
          onBack: () {},
          onNext: () {},
        ),
        language: language,
        size: size,
      );
      return Player(tester);
    }

    Future<void> compare(String name) =>
        expectLater(find.byType(LevelScreen), matchesGoldenFile('goldens/level_${name}_$language.png'));

    testWidgets('editing in $language', (tester) async {
      final player = await open(tester, 4);
      await player.select('n4');
      await compare('editing');
    });

    testWidgets('running and failed in $language', (tester) async {
      final player = await open(tester, 8, program: onlyRoomOneOfLevel8);
      await tester.tap(find.text(player.text.run));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 401));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 401));
      await tester.pump(const Duration(milliseconds: 250));
      await compare('running');
      await tester.pumpAndSettle();
      await compare('failed');
    });

    testWidgets('solved in $language', (tester) async {
      final player = await open(tester, 1, program: loadLevel(1).solution);
      await tester.tap(find.text(player.text.run));
      await tester.pumpAndSettle();
      await compare('solved');
    });

    testWidgets('a turned phone and Python in $language', (tester) async {
      final player = await open(tester, 10, program: loadLevel(10).solution, size: const Size(740, 360));
      await compare('wide');
      tester.view.physicalSize = const Size(360, 740);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(player.text.showPython));
      await tester.pumpAndSettle();
      await compare('python');
    });
  }
}
