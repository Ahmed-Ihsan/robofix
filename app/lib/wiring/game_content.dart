import 'dart:convert';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';

import '../l10n/app_text.dart';
import '../theme/app_editor_theme.dart';

/// Everything that ships with the app: art, the editor's look, levels and
/// their words.
final class GameContent {
  GameContent._(this._bundle, this.art, this._texts) : editorTheme = appEditorTheme(art);

  static Future<GameContent> load(AssetBundle bundle) async {
    final languages = [for (final locale in AppText.supportedLocales) locale.languageCode];
    final art = VectorArt.load(bundle);
    final texts = await Future.wait([
      for (final language in languages) bundle.loadString('assets/levels/text/$language.json'),
    ]);
    return GameContent._(bundle, await art, {
      for (final (index, language) in languages.indexed)
        language: levelTextsFromJson(jsonDecode(texts[index]) as Map<String, Object?>),
    });
  }

  /// The levels that can be played, in order. Level 6 needs its own screen.
  static const levels = [1, 2, 3, 4, 5, 7, 8, 9, 10];

  final AssetBundle _bundle;
  final VectorArt art;
  final EditorTheme editorTheme;
  final Map<String, Map<String, LevelText>> _texts;

  /// Throws a [FormatException] when the level's file is damaged.
  Future<Level> level(int number) async {
    final json = jsonDecode(await _bundle.loadString('assets/levels/world_1/${idOf(number)}.json'));
    if (json is! Map<String, Object?>) throw FormatException('Level $number is not an object');
    try {
      return levelFromJson(json, mvpLibrary.specs);
    } on LevelFormatException catch (error) {
      throw FormatException('$error');
    }
  }

  LevelText text(int number, Locale locale) => _texts[locale.languageCode]![idOf(number)]!;

  /// The id of a level in its files and in saved progress.
  static String idOf(int number) => 'w1_l${'$number'.padLeft(2, '0')}';
}
