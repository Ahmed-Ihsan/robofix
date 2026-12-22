/// Reads parts of a JSON object and explains clearly what is wrong.
final class JsonParts {
  const JsonParts(this.json);

  /// Checks that [value] is an object first.
  factory JsonParts.of(Object? value, String name) =>
      value is Map<String, Object?> ? JsonParts(value) : throw FormatException('$name must be an object');

  final Map<String, Object?> json;

  bool has(String key) => json[key] != null;

  String text(String key) => _read<String>(key, 'text');

  int number(String key) => _read<int>(key, 'a whole number');

  int? optionalNumber(String key) => has(key) ? number(key) : null;

  List<Object?> list(String key) => _read<List<Object?>>(key, 'a list');

  List<Object?> optionalList(String key) => has(key) ? list(key) : const [];

  JsonParts object(String key) => JsonParts(_read<Map<String, Object?>>(key, 'an object'));

  T _read<T>(String key, String expected) {
    final value = json[key];
    return value is T ? value : throw FormatException('"$key" must be $expected');
  }
}
