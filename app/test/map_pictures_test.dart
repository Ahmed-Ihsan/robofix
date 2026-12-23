import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/navigation/level_flow.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/screens/start/start_screen.dart';
import 'package:robofix/screens/station_map/station_map.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/app.dart';
import 'support/art.dart';

/// Compare new pictures with "Start" and "Station map" in the approved
/// screens.
void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  Progress tidy(Progress progress, List<int> numbers) => numbers.fold(
    progress,
    (progress, n) => progress.withLevel(idOf(n), const LevelProgress(isDone: true, isTidy: true)),
  );

  for (final language in ['en', 'ar']) {
    testWidgets('pictures in $language', (tester) async {
      Future<void> compare(String name, Widget page, {Size size = const Size(360, 740), double textScale = 1}) async {
        await tester.pumpWidget(const SizedBox());
        await pumpPhone(tester, page, language: language, size: size, textScale: textScale);
        await tester.pumpAndSettle();
        await expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/${name}_$language.png'));
      }

      Widget map(Progress progress) => StationMap(
        flow: LevelFlow(content: content, progress: newProgress(progress)),
        onBack: () {},
        onSettings: () {},
      );

      await compare('start', StartScreen(art: content.art, wasReset: false, onPlay: () {}, onSettings: () {}));
      await compare('start_reset', StartScreen(art: content.art, wasReset: true, onPlay: () {}, onSettings: () {}));
      await compare('map_new', map(const Progress()));
      await compare('map_level8', map(tidy(fixedUpTo(7), [1, 5])));
      await compare('map_finished', map(tidy(fixedUpTo(10), [2, 5, 8])));
      await compare('map_large_text', map(fixedUpTo(3)), size: const Size(320, 640), textScale: 2);
    });
  }
}
