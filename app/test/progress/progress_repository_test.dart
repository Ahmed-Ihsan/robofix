import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/progress/progress_repository.dart';

import 'fake_storage.dart';

const _done = Progress(levels: {'a': LevelProgress(isDone: true)});

void main() {
  test('nothing saved is a new player', () async {
    final result = await SavedProgress(FakeStorage()).load();
    expect(result.wasReset, isFalse);
    expect(result.progress.levels, isEmpty);
  });

  test('what was saved is loaded', () async {
    final storage = FakeStorage();
    await SavedProgress(storage).save(_done);
    final result = await SavedProgress(storage).load();
    expect(result.wasReset, isFalse);
    expect(result.progress.level('a').isDone, isTrue);
  });

  for (final text in ['{"version"', '[]', '{"version": 99}']) {
    test('$text is kept as a copy', () async {
      final storage = FakeStorage(text);
      final result = await SavedProgress(storage).load();
      expect(result.wasReset, isTrue);
      expect(result.progress.levels, isEmpty);
      expect(storage.damaged, text);
    });
  }

  test('reading is tried twice', () async {
    final storage = FakeStorage(progressToText(_done))..failingReads = 1;
    final result = await SavedProgress(storage).load();
    expect(result.wasReset, isFalse);
    expect(result.progress.level('a').isDone, isTrue);
  });

  test('a text that could not be read is copied before anything is written over it', () async {
    final old = progressToText(_done);
    final storage = FakeStorage(old)..failingReads = 4;
    final repository = SavedProgress(storage);
    final result = await repository.load();
    expect(result.wasReset, isTrue);

    await expectLater(repository.save(const Progress()), throwsStateError, reason: 'still cannot read');
    expect(storage.save, old);

    await repository.save(const Progress());
    expect(storage.damaged, old);
    expect(storage.save, progressToText(const Progress()));
  });

  test('a damaged text is not lost when its copy fails', () async {
    final storage = FakeStorage('damaged')..failingWrites = 2;
    final repository = SavedProgress(storage);
    expect((await repository.load()).wasReset, isTrue);
    await expectLater(repository.save(_done), throwsStateError);
    expect(storage.save, 'damaged');
    await repository.save(_done);
    expect((storage.damaged, storage.save), ('damaged', progressToText(_done)));
  });

  test('the copy can be removed', () async {
    final storage = FakeStorage('damaged');
    final repository = SavedProgress(storage);
    await repository.load();
    await repository.forgetDamaged();
    expect(storage.damaged, isNull);
  });
}
