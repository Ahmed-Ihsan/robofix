import 'progress.dart';
import 'progress_json.dart';

/// Where progress is kept.
abstract interface class ProgressRepository {
  /// Never throws.
  Future<LoadResult> load();
  Future<void> save(Progress progress);

  /// Removes the copy that was made of damaged data.
  Future<void> forgetDamaged();
}

final class LoadResult {
  const LoadResult(this.progress, {this.wasReset = false});

  final Progress progress;

  /// Something was saved, but it could not be used.
  final bool wasReset;
}

/// Named texts on the phone.
abstract interface class TextStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Keeps progress as one text.
final class SavedProgress implements ProgressRepository {
  SavedProgress(this._storage);

  static const _key = 'robofix.save';
  static const _damagedKey = 'robofix.save.damaged';

  final TextStorage _storage;

  /// What is saved could not be used and has no copy yet, so nothing may be
  /// written over it.
  bool _needsCopy = false;

  @override
  Future<LoadResult> load() async {
    try {
      final text = await _readTwice();
      return LoadResult(text == null ? const Progress() : progressFromText(text));
    } on Object {
      _needsCopy = true;
      try {
        await _copy();
      } on Object {
        // The next save tries again.
      }
      return const LoadResult(Progress(), wasReset: true);
    }
  }

  @override
  Future<void> save(Progress progress) async {
    if (_needsCopy) await _copy();
    await _storage.write(_key, progressToText(progress));
  }

  @override
  Future<void> forgetDamaged() => _storage.remove(_damagedKey);

  Future<String?> _readTwice() async {
    try {
      return await _storage.read(_key);
    } on Object {
      return _storage.read(_key);
    }
  }

  Future<void> _copy() async {
    final text = await _storage.read(_key);
    if (text != null) await _storage.write(_damagedKey, text);
    _needsCopy = false;
  }
}
