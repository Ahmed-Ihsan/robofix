import 'package:flutter/foundation.dart';

import '../theme/number_style.dart';
import 'bolt_speed.dart';

/// Everything the app remembers. It never says who the player is.
@immutable
final class Progress {
  const Progress({this.levels = const {}, this.settings = const Settings()});

  /// By level id. A level that was never touched is not here.
  final Map<String, LevelProgress> levels;
  final Settings settings;

  LevelProgress level(String id) => levels[id] ?? const LevelProgress();

  Progress withLevel(String id, LevelProgress level) => Progress(levels: {...levels, id: level}, settings: settings);
  Progress withSettings(Settings settings) => Progress(levels: levels, settings: settings);
}

@immutable
final class LevelProgress {
  const LevelProgress({
    this.isDone = false,
    this.isTidy = false,
    this.isSkipped = false,
    this.hintsShown = 0,
    this.draft,
  });

  static const mostHints = 3;

  final bool isDone;
  final bool isTidy;
  final bool isSkipped;

  /// From 0 to [mostHints].
  final int hintsShown;

  /// The unfinished program as it was saved. Whoever opens the level checks it.
  final Map<String, Object?>? draft;

  LevelProgress solved({required bool isTidy}) =>
      LevelProgress(isDone: true, isTidy: this.isTidy || isTidy, isSkipped: isSkipped, hintsShown: hintsShown);

  /// The unfinished program stays, because the player may come back to it.
  LevelProgress skipped() =>
      LevelProgress(isDone: isDone, isTidy: isTidy, isSkipped: true, hintsShown: hintsShown, draft: draft);

  LevelProgress withHints(int shown) =>
      LevelProgress(isDone: isDone, isTidy: isTidy, isSkipped: isSkipped, hintsShown: shown, draft: draft);

  LevelProgress withDraft(Map<String, Object?>? draft) =>
      LevelProgress(isDone: isDone, isTidy: isTidy, isSkipped: isSkipped, hintsShown: hintsShown, draft: draft);
}

@immutable
final class Settings {
  const Settings({
    this.speed = BoltSpeed.normal,
    this.lessMovement = false,
    this.language,
    this.numberStyle = NumberStyle.western,
  });

  static const languages = ['en', 'ar'];

  final BoltSpeed speed;
  final bool lessMovement;

  /// One of [languages], or null to follow the phone.
  final String? language;
  final NumberStyle numberStyle;

  Settings withSpeed(BoltSpeed speed) =>
      Settings(speed: speed, lessMovement: lessMovement, language: language, numberStyle: numberStyle);
  Settings withLessMovement(bool lessMovement) =>
      Settings(speed: speed, lessMovement: lessMovement, language: language, numberStyle: numberStyle);
  Settings withLanguage(String? language) =>
      Settings(speed: speed, lessMovement: lessMovement, language: language, numberStyle: numberStyle);
  Settings withNumberStyle(NumberStyle numberStyle) =>
      Settings(speed: speed, lessMovement: lessMovement, language: language, numberStyle: numberStyle);
}
