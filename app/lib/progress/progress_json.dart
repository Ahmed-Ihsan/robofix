import 'dart:convert';

import '../theme/number_style.dart';
import 'bolt_speed.dart';
import 'progress.dart';

const _version = 1;

String progressToText(Progress progress) => jsonEncode({
  'version': _version,
  'settings': _writeSettings(progress.settings),
  'levels': {for (final MapEntry(:key, :value) in progress.levels.entries) key: _writeLevel(value)},
});

/// Throws a [FormatException] if [text] is no save, or comes from a newer
/// version of the app. A single damaged value only falls back to its default.
Progress progressFromText(String text) {
  final json = jsonDecode(text);
  if (json is! Map<String, Object?>) throw const FormatException('The save is not an object');
  if (json['version'] != _version) throw FormatException('Unknown save version: ${json['version']}');
  return Progress(
    settings: _readSettings(_mapOf(json['settings'])),
    levels: {for (final MapEntry(:key, :value) in _mapOf(json['levels']).entries) key: _readLevel(_mapOf(value))},
  );
}

Map<String, Object?> _writeSettings(Settings settings) => {
  'speed': settings.speed.name,
  'lessMovement': settings.lessMovement,
  'language': ?settings.language,
  'numberStyle': settings.numberStyle.name,
};

Settings _readSettings(Map<String, Object?> json) => Settings(
  speed: BoltSpeed.values.asNameMap()[json['speed']] ?? BoltSpeed.normal,
  lessMovement: json['lessMovement'] == true,
  language: Settings.languages.where((language) => language == json['language']).firstOrNull,
  numberStyle: NumberStyle.values.asNameMap()[json['numberStyle']] ?? NumberStyle.western,
);

Map<String, Object?> _writeLevel(LevelProgress level) => {
  if (level.isDone) 'done': true,
  if (level.isTidy) 'tidy': true,
  if (level.isSkipped) 'skipped': true,
  if (level.hintsShown > 0) 'hints': level.hintsShown,
  'draft': ?level.draft,
};

LevelProgress _readLevel(Map<String, Object?> json) => LevelProgress(
  isDone: json['done'] == true,
  isTidy: json['tidy'] == true,
  isSkipped: json['skipped'] == true,
  hintsShown: switch (json['hints']) {
    final int hints when hints >= 0 && hints <= LevelProgress.mostHints => hints,
    _ => 0,
  },
  draft: switch (json['draft']) {
    final Map<String, Object?> draft => draft,
    _ => null,
  },
);

Map<String, Object?> _mapOf(Object? json) => json is Map<String, Object?> ? json : const {};
