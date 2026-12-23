import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/main.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_repository.dart';
import 'package:robofix/progress/progress_store.dart';
import 'package:robofix/wiring/game_content.dart';

import '../progress/fake_storage.dart';

String idOf(int number) => GameContent.idOf(number);

ProgressStore newProgress([Progress progress = const Progress()]) => ProgressStore(
  repository: SavedProgress(FakeStorage()),
  progress: progress,
  levelIds: [for (final number in GameContent.levels) idOf(number)],
);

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

Future<void> openLevelNumber(WidgetTester tester, int number) async {
  final row = find.byKey(ValueKey('level $number'));
  await tester.scrollUntilVisible(row, 100);
  await tapAndLoad(tester, row);
}
