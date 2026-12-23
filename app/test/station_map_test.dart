import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/navigation/level_flow.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/station_map/map_painter.dart';
import 'package:robofix/screens/station_map/map_place.dart';
import 'package:robofix/screens/station_map/station_map.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/app.dart';
import 'support/art.dart';
import 'support/levels.dart';
import 'support/play.dart';

void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  Future<LevelFlow> open(
    WidgetTester tester,
    Progress progress, {
    String language = 'en',
    Size size = const Size(360, 740),
    double textScale = 1,
  }) async {
    final flow = LevelFlow(content: content, progress: newProgress(progress));
    await tester.pumpWidget(const SizedBox());
    await pumpPhone(
      tester,
      StationMap(flow: flow, onBack: () {}, onSettings: () {}),
      language: language,
      size: size,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
    return flow;
  }

  Finder place(int number) => find.byKey(ValueKey('level $number'));
  List<MapPlace> places(WidgetTester tester) => tester.widgetList<MapPlace>(find.byType(MapPlace)).toList();
  String looks(WidgetTester tester) => places(tester).map((place) => place.look.name[0]).join();
  List<int> bolts(WidgetTester tester) => [
    for (final place in places(tester))
      if (place.hasBolt) place.number,
  ];
  int lit(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<MapPainter>()
      .single
      .lit;

  Progress skipping(int number, Progress progress) =>
      progress.withLevel(idOf(number), const LevelProgress(isSkipped: true));

  testWidgets('fixed, present and locked levels', (tester) async {
    final progress = fixedUpTo(2).withLevel(idOf(2), const LevelProgress(isDone: true, isTidy: true));
    await open(tester, progress);
    expect(looks(tester), 'ffplllllll');
    expect((bolts(tester).single, lit(tester)), (3, 3));
    expect(places(tester).where((place) => place.isTidy).single.number, 2);
    expect(find.text('Play level 3'), findsOneWidget);
    await tapAndLoad(tester, place(4));
    expect(find.byType(LevelScreen), findsNothing);
    await tapAndLoad(tester, place(1));
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 1);
  });

  testWidgets('a skipped level stays open', (tester) async {
    await open(tester, skipping(2, fixedUpTo(1)));
    expect(looks(tester), 'foplllllll');
    await tapAndLoad(tester, place(2));
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 2);
  });

  testWidgets('a skipped level is present when nothing else is left', (tester) async {
    await open(tester, skipping(8, fixedUpTo(10)));
    expect(looks(tester), 'fffffffpff');
    expect(bolts(tester), [8]);
    await tapAndLoad(tester, find.text('Play level 8'));
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 8);
  });

  testWidgets('a fixed station has no present level', (tester) async {
    await open(tester, fixedUpTo(10));
    expect(looks(tester), 'f' * 10);
    expect((bolts(tester).single, lit(tester)), (10, 10));
    expect(find.byType(MainButton), findsNothing);
  });

  testWidgets('the map opens at the present level', (tester) async {
    await open(tester, fixedUpTo(9), size: const Size(360, 480));
    final view = tester.getRect(find.byType(SingleChildScrollView));
    final present = tester.getRect(place(10));
    expect(view.contains(present.topLeft) && view.contains(present.bottomRight), isTrue, reason: '$present in $view');
  });

  testWidgets('a level that was just fixed moves Bolt', (tester) async {
    await open(tester, fixedUpTo(2));
    await tapAndLoad(tester, place(3));
    await closeTheStory(tester);
    await Player(tester).solve(loadLevel(3));
    await waitForPage(tester);
    await tester.tap(find.text('Station map'));
    await tester.pumpAndSettle();
    expect((bolts(tester).single, lit(tester)), (4, 4));
    expect(looks(tester), 'fffpllllll');
  });

  testWidgets('a screen reader hears the levels in order', (tester) async {
    final semantics = tester.ensureSemantics();
    final progress = skipping(3, fixedUpTo(2)).withLevel(idOf(2), const LevelProgress(isDone: true, isTidy: true));
    await open(tester, progress);
    final heard = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label.startsWith('Level '))
        .toList();
    expect(heard, hasLength(10));
    for (final (index, label) in heard.indexed) {
      expect(label, startsWith('Level ${index + 1}'));
      expect(label.contains('fixed'), index < 2, reason: label);
      expect(label.contains('tidy code'), index == 1, reason: label);
      expect(label.contains('locked'), index > 3, reason: label);
    }
    for (final number in [1, 3, 4, 5]) {
      expect(
        tester.getSemantics(place(number)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: number < 5, hasTapAction: number < 5),
      );
    }
    semantics.dispose();
  });

  testWidgets('quick taps on two levels open one', (tester) async {
    await open(tester, fixedUpTo(4));
    final (one, two) = (tester.getCenter(place(1)), tester.getCenter(place(2)));
    await tester.runAsync(() async {
      await tester.tapAt(one);
      await tester.tapAt(one);
      await tester.tapAt(two);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen, skipOffstage: false)).number, 1);
  });

  for (final language in ['en', 'ar']) {
    for (final (size, scale) in const [
      (Size(320, 640), 2.0),
      (Size(360, 740), 1.0),
      (Size(740, 360), 1.0),
      (Size(800, 1280), 1.0),
    ]) {
      testWidgets('nothing touches in $language at $size and $scale', (tester) async {
        for (final progress in [const Progress(), fixedUpTo(10)]) {
          await open(tester, progress, language: language, size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          final boxes = [for (final number in GameContent.levels) tester.getRect(place(number))];
          for (final (i, box) in boxes.indexed) {
            expect(box.shortestSide, greaterThanOrEqualTo(48));
            expect(box.left >= 0 && box.right <= size.width, isTrue);
            for (final other in boxes.skip(i + 1)) {
              expect(box.overlaps(other), isFalse, reason: '$box and $other');
            }
          }
          final isLeft = boxes.first.center.dx < size.width / 2;
          expect(isLeft, language == 'en');
          // The last title can be scrolled into view.
          await tester.ensureVisible(place(10));
          await tester.pumpAndSettle();
          final view = tester.getRect(find.byType(SingleChildScrollView));
          expect(tester.getRect(place(10)).bottom, lessThanOrEqualTo(view.bottom + 0.1));
        }
      });
    }
  }
}
