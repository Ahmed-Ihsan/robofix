import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/arabic_review.dart';

void main() {
  final review = makeArabicReview(Directory.current);
  final rows = review.split('\n').where((line) => line.startsWith('| `')).toList();
  final keys = [for (final row in rows) RegExp(r'^\| `([^`]+)`').firstMatch(row)![1]];

  test('every text is there once', () {
    final arb = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, Object?>;
    final levels = jsonDecode(File('assets/levels/text/en.json').readAsStringSync()) as Map<String, Object?>;
    final expected = [
      for (final key in arb.keys)
        if (!key.startsWith('@')) key,
      for (final MapEntry(key: id, value: text) in levels.entries)
        for (final MapEntry(:key, :value) in (text! as Map<String, Object?>).entries)
          if (value is List) ...[for (var i = 0; i < value.length; i++) '$id.$key.${i + 1}'] else '$id.$key',
    ];
    expect(keys.toSet(), hasLength(keys.length), reason: 'twice');
    expect(keys.toSet(), expected.toSet());
  });

  test('each row has English, Arabic and an empty column', () {
    expect(rows.firstWhere((row) => row.startsWith('| `play`')), '| `play` | Play | لنبدأ |  |');
    expect(rows.firstWhere((row) => row.startsWith('| `w1_l01.hints.2`')), contains('كل «تقدّم»'));
    expect(rows.firstWhere((row) => row.startsWith('| `a11yTidy`')), contains('🔊'));
    expect(rows.where((row) => row.contains('🔊')).every((row) => RegExp('`(a11y|mean|dir)').hasMatch(row)), isTrue);
  });

  test('a key that starts like another one is in its own group', () {
    String groupOf(String key) => review.substring(0, review.indexOf('| `$key`')).split('\n## ').last.split('\n').first;
    expect(groupOf('start'), 'Start and station map');
    expect(groupOf('startOver'), 'Level screen');
    expect(groupOf('backToBlocks'), 'Level screen');
    expect(groupOf('hintOf'), 'Hints');
    expect(review, isNot(contains('## Other')));
  });

  test('the file in the docs is up to date', () {
    expect(
      File('../docs/content/arabic-review.md').readAsStringSync(),
      review,
      reason: 'Run: dart run tool/arabic_review.dart',
    );
  });
}
