import '../hints/hint_tracker.dart';
import 'json_parts.dart';

/// The words of one level in one language.
final class LevelText {
  const LevelText({required this.title, required this.story, required this.hints, required this.learned});

  final String title;
  final String story;
  final List<String> hints;
  final String learned;
}

/// Reads a language file: text key, then the words. Throws [FormatException].
Map<String, LevelText> levelTextsFromJson(Map<String, Object?> json) => {
  for (final key in json.keys) key: _readText(key, JsonParts(json).object(key)),
};

LevelText _readText(String key, JsonParts parts) {
  final hints = parts.list('hints').whereType<String>().toList();
  if (hints.length != HintTracker.total) throw FormatException('$key needs ${HintTracker.total} hint texts');
  return LevelText(
    title: parts.text('title'),
    story: parts.text('story'),
    learned: parts.text('learned'),
    hints: List.unmodifiable(hints),
  );
}
