import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:robofix/main.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/wiring/game_content.dart';

import '../test/progress/fake_storage.dart';
import '../test/support/app.dart';
import '../test/support/play.dart';

/// Plays on a real phone or an emulator, with the real files and real time.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(finder, findsOneWidget);
  }

  for (final language in ['en', 'ar']) {
    testWidgets('levels 1 and 5 in $language', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final content = await GameContent.load(rootBundle);
      await tester.pumpWidget(RoboFixApp(key: ValueKey(language), storage: FakeStorage()));

      for (final number in [1, 5]) {
        final row = find.byKey(ValueKey('level $number'));
        await waitFor(tester, row);
        await tester.tap(row);
        await waitFor(tester, find.byType(LevelScreen));
        await tester.pumpAndSettle();
        await closeTheStory(tester);
        final player = Player(tester);
        await player.solve(await content.level(number));
        final text = player.text;
        await waitForPage(tester);
        await tester.tap(find.text(text.stationMap));
        await tester.pumpAndSettle();
      }
    });
  }
}
