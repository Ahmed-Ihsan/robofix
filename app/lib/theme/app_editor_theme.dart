import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../blocks/block_appearances.dart';
import '../l10n/app_text.dart';
import 'app_colors.dart';
import 'number_style.dart';

/// Gives the block editor the app's art, colours and texts.
EditorTheme appEditorTheme(VectorArt art) => EditorTheme(
  appearances: blockAppearances(art),
  colors: const EditorColors(
    bench: AppColors.bench,
    surface: AppColors.white,
    onBlock: AppColors.white,
    ink: AppColors.ink,
    line: AppColors.line,
    running: AppColors.marigold,
    problem: AppColors.coral,
  ),
  // Each text also takes the typeface and line height of the app's theme.
  styles: const EditorStyles(
    label: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
    chip: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
    condition: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.decisionEdge),
    palette: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.ink),
    title: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
    button: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
  ),
  texts: EditorTexts(
    howMany: (context) => AppText.of(context).howMany,
    conditionTitle: (context) => AppText.of(context).conditionTitle,
    conditionEmpty: (context) => AppText.of(context).conditionEmpty,
    moveUp: (context) => AppText.of(context).moveUp,
    moveDown: (context) => AppText.of(context).moveDown,
    copy: (context) => AppText.of(context).copy,
    delete: (context) => AppText.of(context).delete,
    cancel: (context) => AppText.of(context).cancel,
    changeDirection: (context) => AppText.of(context).changeDirection,
    number: (context, number) => showDigits('$number', NumberStyleScope.of(context)),
    blockPosition: (context, {required label, required index, required total, required depth}) => fill(
      AppText.of(context).a11yBlock,
      {'label': label, 'n': index, 'total': total, 'depth': depth},
      NumberStyleScope.of(context),
    ),
  ),
  icon: (icon, color, size) => VectorIcon(
    art,
    switch (icon) {
      EditorIcon.grip => 'grip',
      EditorIcon.bin => 'trash',
      EditorIcon.copy => 'copy',
      EditorIcon.up => 'up',
      EditorIcon.down => 'down',
    },
    color: color,
    size: size,
  ),
);
