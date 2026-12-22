import 'dart:convert';
import 'dart:io';

import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';

const _content = '../../docs/content';

String levelId(int number) => 'w1_l${'$number'.padLeft(2, '0')}';

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

/// A fresh copy each time, so a test may change it.
Map<String, Object?> loadLevelJson(int number) => _read('$_content/levels/${levelId(number)}.json');

Level loadLevel(int number) => levelFromJson(loadLevelJson(number), mvpLibrary.specs);

Map<String, LevelText> loadTexts(String language) => levelTextsFromJson(_read('$_content/levels_$language.json'));
