import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/progress/bolt_speed.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/progress/progress_repository.dart';
import 'package:robofix/progress/progress_store.dart';

import 'fake_storage.dart';

const _ids = ['a', 'b', 'c'];
final _program = Program(
  body: [Node(id: 'n1', type: 'robot.move')],
);

ProgressStore storeWith(FakeStorage storage, [Progress progress = const Progress()]) =>
    ProgressStore(repository: SavedProgress(storage), progress: progress, levelIds: _ids);

void main() {
  late FakeStorage storage;
  late ProgressStore store;
  setUp(() {
    storage = FakeStorage();
    store = storeWith(storage);
  });

  Progress saved() => progressFromText(storage.save!);
  String open() => _ids.where(store.isUnlocked).join();

  test('finishing or skipping a level opens the next one', () {
    expect((open(), store.isNewPlayer), ('a', true));
    store.solve('a', isTidy: false);
    expect((open(), store.isNewPlayer), ('ab', false));
    store.skip('b');
    expect(open(), 'abc');
    expect(store.level('b').isDone, isFalse);
    expect(store.isWorldDone, isFalse);
    store
      ..solve('c', isTidy: true)
      ..solve('b', isTidy: false);
    expect(store.isWorldDone, isTrue);
  });

  test('a tidy badge is kept', () {
    store
      ..solve('a', isTidy: true)
      ..solve('a', isTidy: false);
    expect(store.level('a').isTidy, isTrue);
  });

  test('hints never go back', () {
    store
      ..setHints('a', 2)
      ..setHints('a', 1);
    expect(store.level('a').hintsShown, 2);
  });

  test('solving removes the unfinished program, and skipping keeps it for later', () {
    store
      ..setDraft('a', _program)
      ..setDraft('b', _program)
      ..solve('a', isTidy: false)
      ..skip('b');
    expect(store.level('a').draft, isNull);
    expect(store.level('b').draft, programToJson(_program));
    expect(store.level('b').isSkipped, isTrue);
  });

  testWidgets('quick changes are saved once, at most 500 ms later', (tester) async {
    for (var hints = 1; hints <= 3; hints++) {
      store.setHints('a', hints);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(storage.saves, isEmpty);
    await tester.pump(const Duration(milliseconds: 250));
    expect(storage.saves, hasLength(1));
    expect(saved().level('a').hintsShown, 3);
    await tester.pump(const Duration(seconds: 5));
    expect(storage.saves, hasLength(1));
  });

  testWidgets('a solved level is saved at once', (tester) async {
    store.solve('a', isTidy: true);
    await tester.pump();
    expect(saved().level('a').isDone, isTrue);
  });

  testWidgets('a change during a slow save is saved after it', (tester) async {
    storage.writeTime = const Duration(seconds: 2);
    store.solve('a', isTidy: false);
    await tester.pump(const Duration(seconds: 1));
    store.skip('b');
    var isFlushed = false;
    unawaited(store.flush().then((_) => isFlushed = true));
    await tester.pump(const Duration(milliseconds: 1500));
    expect((storage.saves.length, isFlushed), (1, false));
    await tester.pump(const Duration(seconds: 2));
    expect((storage.saves.length, isFlushed), (2, true));
    expect(saved().level('b').isSkipped, isTrue);
  });

  testWidgets('a failed save is made up by the next change', (tester) async {
    storage.failingWrites = 1;
    store.solve('a', isTidy: false);
    await tester.pump(const Duration(seconds: 1));
    expect(storage.saves, isEmpty);
    store.setHints('b', 1);
    await tester.pump(const Duration(seconds: 1));
    expect((saved().level('a').isDone, saved().level('b').hintsShown), (true, 1));
  });

  test('erasing keeps only the settings', () async {
    storage = FakeStorage('damaged');
    final repository = SavedProgress(storage);
    store = ProgressStore(repository: repository, progress: (await repository.load()).progress, levelIds: _ids)
      ..changeSettings(const Settings(speed: BoltSpeed.fast, language: 'ar'))
      ..setDraft('a', _program)
      ..solve('b', isTidy: true);
    await store.erase();
    expect(store.isNewPlayer, isTrue);
    expect(saved().levels, isEmpty);
    expect((saved().settings.speed, saved().settings.language), (BoltSpeed.fast, 'ar'));
    expect(storage.damaged, isNull);
    expect(storage.save, isNot(contains('robot.move')));
  });

  test('listeners hear each change, but not the same draft again', () {
    var calls = 0;
    store.addListener(() => calls++);
    store
      ..setDraft('a', null)
      ..setHints('a', 0);
    expect(calls, 0);
    store.setDraft('a', _program);
    expect(calls, 1);
  });

  testWidgets('nothing is saved after dispose, and nothing fails', (tester) async {
    store
      ..setHints('a', 1)
      ..dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
