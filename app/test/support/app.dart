import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/main.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_repository.dart';
import 'package:robofix/progress/progress_store.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/story_sheet.dart';
import 'package:robofix/screens/start/start_screen.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/wiring/game_content.dart';

import '../progress/fake_storage.dart';
import 'levels.dart';

String idOf(int number) => GameContent.idOf(number);

ProgressStore newProgress([Progress progress = const Progress()]) => ProgressStore(
  repository: SavedProgress(FakeStorage()),
  progress: progress,
  levelIds: [for (final number in GameContent.levels) idOf(number)],
);

/// The levels up to [number] are fixed.
Progress fixedUpTo(int number) =>
    Progress(levels: {for (var n = 1; n <= number; n++) idOf(n): const LevelProgress(isDone: true)});

/// Starts the whole app on a small phone, as after a fresh start of Android.
Future<void> openApp(
  WidgetTester tester, {
  FakeStorage? storage,
  String language = 'en',
  Size size = const Size(360, 740),
}) async {
  tester.platformDispatcher.localesTestValue = [Locale(language)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(RoboFixApp(key: UniqueKey(), storage: storage ?? FakeStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

/// Taps, and gives the level's file time to load.
Future<void> tapAndLoad(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
}

/// Progress with the solution of a level ready to run.
Progress withSolution(Progress progress, int number, {bool done = false}) {
  final level = loadLevel(number);
  return progress.withLevel(level.id, LevelProgress(isDone: done, draft: programToJson(solutionOf(level))));
}

Map<String, Object?> draftOf(List<Node> body) => programToJson(Program(body: body));

/// A solved level shows Bolt on the dock before its page opens.
Future<void> waitForPage(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pumpAndSettle();
}

/// Opens a level from Start or the map, and closes its story.
Future<void> openLevelNumber(WidgetTester tester, int number, {bool closeStory = true}) async {
  final play = find.byType(StartScreen);
  if (play.hitTestable().evaluate().isNotEmpty) {
    await tapAndLoad(tester, find.byType(MainButton));
    // A new player is in level 1 now.
    if (find.byType(LevelScreen).evaluate().isNotEmpty) {
      if (number == 1) return closeStory ? closeTheStory(tester) : null;
      await closeTheStory(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  }
  final row = find.byKey(ValueKey('level $number'));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tapAndLoad(tester, row);
  if (closeStory) await closeTheStory(tester);
}

Future<void> closeTheStory(WidgetTester tester) async {
  final start = find.descendant(of: find.byType(StorySheet), matching: find.byType(MainButton));
  if (start.evaluate().isEmpty) return;
  await tester.tap(start);
  await tester.pumpAndSettle();
}
