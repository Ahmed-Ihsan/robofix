import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/level/run_controller.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// Unfinished programs, in the whole app.
void main() {
  late FakeStorage storage;
  setUp(() => storage = FakeStorage());

  Map<String, Object?>? draftOf(String id) => progressFromText(storage.save!).level(id).draft;

  Future<Player> openLevel(WidgetTester tester, int number) async {
    await openLevelNumber(tester, number);
    return Player(tester);
  }

  void openEverything() => storage.texts[FakeStorage.saveKey] = progressToText(
    Progress(levels: {for (var n = 1; n <= 9; n++) idOf(n): const LevelProgress(isDone: true)}),
  );

  testWidgets('an edit is saved within a second', (tester) async {
    await openApp(tester, storage: storage);
    final player = await openLevel(tester, 1);
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(programFromJson(draftOf('w1_l01')!), player.editor.program);
  });

  testWidgets('hiding the app saves at once', (tester) async {
    await openApp(tester, storage: storage);
    await openLevel(tester, 1);
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(draftOf('w1_l01'), isNotNull);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('leaving at once keeps the edit, and more can be added', (tester) async {
    await openApp(tester, storage: storage);
    var player = await openLevel(tester, 1);
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    await tester.tap(find.byTooltip('Back'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(draftOf('w1_l01'), isNotNull);
    await tester.pumpAndSettle();

    player = await openLevel(tester, 1);
    expect(player.editor.program.allNodes, hasLength(1));
    await player.add('robot.move');
    await tester.pump(const Duration(seconds: 1));
    final ids = programFromJson(draftOf('w1_l01')!).allNodes.map((node) => node.id).toSet();
    expect(ids, hasLength(2));

    await tester.tap(find.byTooltip('Start over'));
    await tester.pump(const Duration(seconds: 1));
    expect(player.editor.program, loadLevel(1).starter);
    expect(draftOf('w1_l01'), isNull);
  });

  testWidgets('the app is killed during a run', (tester) async {
    openEverything();
    await openApp(tester, storage: storage);
    var player = await openLevel(tester, 5);
    await player.build(loadLevel(5).solution!);
    final program = player.editor.program;
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Run'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(player.run.state, RunState.running);

    await openApp(tester, storage: storage);
    expect(find.byType(LevelScreen), findsNothing);
    player = await openLevel(tester, 5);
    expect((player.run.state, player.editor.isLocked), (RunState.editing, false));
    expect(player.editor.program, program);
  });

  testWidgets('a new language keeps the draft', (tester) async {
    await openApp(tester, storage: storage);
    await openLevel(tester, 1);
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await openApp(tester, storage: storage, language: 'ar');
    final player = await openLevel(tester, 1);
    expect(player.editor.program.allNodes, hasLength(1));
    expect(find.text('تقدّم'), findsWidgets);
  });

  testWidgets('one damaged draft leaves the others alone', (tester) async {
    openEverything();
    final progress = progressFromText(storage.save!)
        .withLevel('w1_l02', const LevelProgress().withDraft(programToJson(Program(body: [move('a'), move('b')]))))
        .withLevel('w1_l03', const LevelProgress().withDraft({'schemaVersion': 1, 'body': 5}));
    storage.texts[FakeStorage.saveKey] = progressToText(progress);
    await openApp(tester, storage: storage);
    var player = await openLevel(tester, 3);
    expect(player.editor.program, loadLevel(3).starter);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    player = await openLevel(tester, 2);
    expect(player.editor.program.allNodes, hasLength(2));
  });
}
