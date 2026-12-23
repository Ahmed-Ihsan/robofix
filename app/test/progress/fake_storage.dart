import 'package:robofix/progress/progress_repository.dart';

/// A phone's storage that can fail when a test asks for it.
class FakeStorage implements TextStorage {
  FakeStorage([String? save]) {
    if (save != null) texts[saveKey] = save;
  }

  static const saveKey = 'robofix.save';
  static const damagedKey = 'robofix.save.damaged';

  final texts = <String, String>{};
  int failingReads = 0;
  int failingWrites = 0;
  Duration writeTime = Duration.zero;

  /// Every text written under the main key.
  final saves = <String>[];

  String? get save => texts[saveKey];
  String? get damaged => texts[damagedKey];

  @override
  Future<String?> read(String key) async {
    if (failingReads > 0) {
      failingReads--;
      throw StateError('cannot read');
    }
    return texts[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (writeTime > Duration.zero) await Future<void>.delayed(writeTime);
    if (failingWrites > 0) {
      failingWrites--;
      throw StateError('cannot write');
    }
    texts[key] = value;
    if (key == saveKey) saves.add(value);
  }

  @override
  Future<void> remove(String key) async => texts.remove(key);
}
