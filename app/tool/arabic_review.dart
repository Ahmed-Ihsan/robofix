// Writes docs/content/arabic-review.md: every text of the game in English and
// Arabic, for a reviewer who corrects the Arabic. Run it from the app folder:
// dart run tool/arabic_review.dart
import 'dart:convert';
import 'dart:io';

void main() => File('../docs/content/arabic-review.md').writeAsStringSync(makeArabicReview(Directory.current));

/// The screens, in the order a player meets them, with the first letters of
/// their keys. A key goes to the first group that matches it.
const _groups = <(String, List<String>)>[
  (
    'Start and station map',
    ['appTitle', 'tagline', 'play', 'start', 'settings', 'back', 'station', 'playLevel', 'level', 'saveReset'],
  ),
  (
    'Level screen',
    [
      'room',
      'run',
      'step',
      'reset',
      'undo',
      'redo',
      'startOver',
      'hint',
      'showPython',
      'move',
      'copy',
      'delete',
      'dropToDelete',
      'howMany',
      'condition',
      'cancel',
      'python',
      'backToBlocks',
      'changeDirection',
    ],
  ),
  ('Blocks', ['block', 'chip', 'cond', 'palette']),
  ('Messages in a level', ['fail', 'issue', 'limit']),
  ('Where will Bolt stop?', ['predict', 'checkAnswer', 'roundOf']),
  ('Hints', ['hintOf', 'biggerHint', 'tryIt', 'skipForNow']),
  ('After a level', ['fixed', 'tidyCode', 'nextLevel', 'replay', 'roomWorks', 'world']),
  ('Settings', ['sound', 'music', 'speed', 'lessMovement', 'language', 'numberStyle', 'erase']),
  (
    'For parents',
    ['forParents', 'parents', 'privacyPolicy', 'contactUs', 'licences', 'gate', 'continueLabel', 'linkFailed'],
  ),
  ('Only for screen readers', ['a11y', 'mean', 'dir']),
];

/// Said by screen readers only, so a reviewer who plays does not see them.
final _spoken = RegExp('^(a11y|mean|dir)');

String makeArabicReview(Directory app) {
  Map<String, Object?> read(String path) =>
      jsonDecode(File('${app.path}/$path').readAsStringSync()) as Map<String, Object?>;

  final english = read('lib/l10n/app_en.arb');
  final arabic = read('lib/l10n/app_ar.arb');
  final grouped = {for (final (name, _) in _groups) name: <String>[], 'Other': <String>[]};
  for (final key in english.keys.where((key) => !key.startsWith('@'))) {
    // A whole key first: "start" is not "startOver".
    final group =
        _groups.where((group) => group.$2.contains(key)).firstOrNull?.$1 ??
        _groups.where((group) => group.$2.any((start) => _startsWord(key, start))).firstOrNull?.$1 ??
        'Other';
    grouped[group]!.add(key);
  }

  final out = StringBuffer()
    ..writeln('# Arabic review')
    ..writeln()
    ..writeln('Every text of RoboFix in English and Arabic. Play the game in Arabic, then write a better Arabic')
    ..writeln('text in the last column where one is needed. Leave it empty when the Arabic is right.')
    ..writeln()
    ..writeln('- Words in square brackets, such as `[n]`, are filled in by the game. Keep them.')
    ..writeln('- 🔊 marks texts that only screen readers say. They have never been checked.')
    ..writeln('- This file is made by `app/tool/arabic_review.dart`. Do not edit the first three columns.');

  void table(String title, Iterable<(String, Object?, Object?)> rows) {
    out
      ..writeln()
      ..writeln('## $title')
      ..writeln()
      ..writeln('| Key | English | Arabic | Correction |')
      ..writeln('|---|---|---|---|');
    for (final (key, en, ar) in rows) {
      final mark = _spoken.hasMatch(key) ? '🔊 ' : '';
      out.writeln('| `$key` | $mark${_cell(en)} | ${_cell(ar)} |  |');
    }
  }

  for (final MapEntry(key: title, value: keys) in grouped.entries) {
    if (keys.isNotEmpty) table(title, [for (final key in keys) (key, english[key], arabic[key])]);
  }

  final levelsEn = read('assets/levels/text/en.json');
  final levelsAr = read('assets/levels/text/ar.json');
  for (final (index, MapEntry(key: id, value: text)) in levelsEn.entries.indexed) {
    final en = text! as Map<String, Object?>;
    final ar = levelsAr[id]! as Map<String, Object?>;
    table('Level ${index + 1}: ${en['title']}', [
      for (final MapEntry(:key, :value) in en.entries)
        if (value is List)
          for (var i = 0; i < value.length; i++) ('$id.$key.${i + 1}', value[i], (ar[key]! as List)[i])
        else
          ('$id.$key', value, ar[key]),
    ]);
  }
  return out.toString();
}

/// "level" starts "levelDone", but not "levels".
bool _startsWord(String key, String start) =>
    key.startsWith(start) && (key.length == start.length || key[start.length].toUpperCase() == key[start.length]);

/// One line of a table cell.
String _cell(Object? text) => '$text'.replaceAll('|', r'\|').replaceAll('\n', '<br>');
