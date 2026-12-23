import 'package:shared_preferences/shared_preferences.dart';

import '../progress/progress_repository.dart';

/// Keeps texts on this phone only. Each future completes after the write.
final class PhoneStorage implements TextStorage {
  final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) => _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
