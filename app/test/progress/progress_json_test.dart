import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/progress/bolt_speed.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/theme/number_style.dart';

Progress readAgain(Progress progress) => progressFromText(progressToText(progress));

void main() {
  test('everything is read again as it was written', () {
    const progress = Progress(
      settings: Settings(speed: BoltSpeed.slow, lessMovement: true, language: 'ar', numberStyle: NumberStyle.arabic),
      levels: {
        'a': LevelProgress(isDone: true, isTidy: true, hintsShown: 2),
        'b': LevelProgress(isSkipped: true, hintsShown: 3, draft: {'schemaVersion': 1, 'body': <Object?>[]}),
      },
    );
    final again = readAgain(progress);
    expect(progressToText(again), progressToText(progress));
    expect(again.settings.speed, BoltSpeed.slow);
    expect(again.settings.lessMovement, isTrue);
    expect(again.settings.language, 'ar');
    expect(again.settings.numberStyle, NumberStyle.arabic);
    expect((again.level('a').isDone, again.level('a').isTidy, again.level('a').hintsShown), (true, true, 2));
    expect((again.level('b').isSkipped, again.level('b').draft?['schemaVersion']), (true, 1));
  });

  test('the sample of version 1 still loads', () {
    final progress = progressFromText(File('test/progress/samples/v1.json').readAsStringSync());
    expect(progress.settings.speed, BoltSpeed.fast);
    expect(progress.settings.language, 'ar');
    expect(progress.level('w1_l01').isTidy, isTrue);
    expect(progress.level('w1_l02').isSkipped, isTrue);
    expect(progress.level('w1_l02').hintsShown, 3);
    expect(progress.level('w1_l03').draft, isNotNull);
  });

  for (final text in ['{"version": 1', '[]', '5', '', '{}', '{"version": 99}', '{"version": "1"}']) {
    test('$text is not a save', () => expect(() => progressFromText(text), throwsFormatException));
  }

  test('one damaged value falls back alone', () {
    final progress = progressFromText(
      jsonEncode({
        'version': 1,
        'settings': {'speed': 'warp', 'lessMovement': 'yes', 'language': 'fr', 'numberStyle': 'arabic'},
        'levels': {
          'a': 5,
          'b': {'done': true, 'hints': -1},
          'c': {'done': 'yes', 'hints': 99, 'tidy': true, 'draft': 'x'},
          'd': {'hints': 2},
        },
      }),
    );
    expect(progress.settings.speed, BoltSpeed.normal);
    expect(progress.settings.lessMovement, isFalse);
    expect(progress.settings.language, isNull);
    expect(progress.settings.numberStyle, NumberStyle.arabic);
    expect(progress.level('a').isDone, isFalse);
    expect((progress.level('b').isDone, progress.level('b').hintsShown), (true, 0));
    expect((progress.level('c').isDone, progress.level('c').isTidy, progress.level('c').hintsShown), (false, true, 0));
    expect(progress.level('c').draft, isNull);
    expect(progress.level('d').hintsShown, 2);
  });

  test('damaged groups fall back alone', () {
    final progress = progressFromText('{"version": 1, "settings": [], "levels": {"a": {"done": true}}}');
    expect(progress.level('a').isDone, isTrue);
    expect(progressFromText('{"version": 1, "levels": 3}').levels, isEmpty);
  });

  test('nothing else about the player is saved', () {
    final text = progressToText(
      const Progress(
        settings: Settings(language: 'en'),
        levels: {'a': LevelProgress(isDone: true, isTidy: true, isSkipped: true, hintsShown: 1, draft: {})},
      ),
    );
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json.keys, {'version', 'settings', 'levels'});
    expect((json['settings']! as Map).keys, {'speed', 'lessMovement', 'language', 'numberStyle'});
    expect(((json['levels']! as Map)['a'] as Map).keys, {'done', 'tidy', 'skipped', 'hints', 'draft'});
  });
}
