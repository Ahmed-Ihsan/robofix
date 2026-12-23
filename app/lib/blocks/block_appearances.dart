import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:program_model/program_model.dart';

import '../l10n/app_text.dart';
import '../theme/app_colors.dart';
import '../theme/number_style.dart';

/// How each of the eight blocks looks and reads.
Map<String, BlockAppearance> blockAppearances(VectorArt art) {
  Widget Function(Node?, Color, double) icon(String Function(Node? node) name) =>
      (node, color, size) => VectorIcon(art, name(node), color: color, size: size);

  BlockAppearance ifBlock(String Function(AppText text) paletteLabel) => BlockAppearance(
    color: AppColors.decision,
    edgeColor: AppColors.decisionEdge,
    icon: icon((_) => 'fork'),
    label: (context, _) => AppText.of(context).blockIf,
    paletteLabel: (context) => paletteLabel(AppText.of(context)),
    meaning: _meaning((text, node) => _ifMeaning(text, node.inputs['condition'])),
    bodyLabel: (context, body) => body == 'else' ? AppText.of(context).blockElse : null,
  );

  return {
    'robot.move': BlockAppearance(
      color: AppColors.motion,
      edgeColor: AppColors.motionEdge,
      icon: icon((_) => 'up'),
      label: (context, _) => AppText.of(context).blockMove,
      paletteLabel: (context) => AppText.of(context).paletteMove,
      meaning: _meaning((text, _) => text.meanMove),
    ),
    'robot.turn': BlockAppearance(
      color: AppColors.motion,
      edgeColor: AppColors.motionEdge,
      icon: icon((node) => _turnsLeft(node) ? 'left' : 'right'),
      label: (context, node) =>
          _turnsLeft(node) ? AppText.of(context).blockTurnLeft : AppText.of(context).blockTurnRight,
      paletteLabel: (context) => AppText.of(context).paletteTurn,
      meaning: _meaning((text, node) => _turnsLeft(node) ? text.meanTurnLeft : text.meanTurnRight),
    ),
    'robot.repair': BlockAppearance(
      color: AppColors.action,
      edgeColor: AppColors.actionEdge,
      icon: icon((_) => 'wrench'),
      label: (context, _) => AppText.of(context).blockRepair,
      paletteLabel: (context) => AppText.of(context).paletteRepair,
      meaning: _meaning((text, _) => text.meanRepair),
    ),
    'core.repeat': BlockAppearance(
      color: AppColors.loop,
      edgeColor: AppColors.loopEdge,
      icon: icon((_) => 'loop'),
      label: (context, node) => AppText.of(context).blockRepeat(_count(node) ?? _anyCount),
      paletteLabel: (context) => AppText.of(context).paletteRepeat,
      meaning: (context, node, role) => switch (role) {
        CodeRole.head => fill(AppText.of(context).blockRepeat(_count(node) ?? _anyCount), {
          'count': _countText(context, node),
        }, NumberStyleScope.of(context)),
        _ => AppText.of(context).meanPass,
      },
      chipText: (context, node, _) => _countText(context, node),
    ),
    'core.if': ifBlock((text) => text.paletteIf),
    'core.if_else': ifBlock((text) => text.paletteIfElse),
    'robot.path_clear': BlockAppearance(
      color: AppColors.decision,
      edgeColor: AppColors.decisionEdge,
      icon: icon(
        (node) => switch (_direction(node)) {
          'left' => 'left',
          'right' => 'right',
          _ => 'up',
        },
      ),
      label: (context, node) => _pathLabel(AppText.of(context), node),
      paletteLabel: (context) => AppText.of(context).condPathAhead,
      meaning: _meaning(_pathLabel),
    ),
    'robot.on_broken': BlockAppearance(
      color: AppColors.decision,
      edgeColor: AppColors.decisionEdge,
      icon: icon((_) => 'wrench'),
      label: (context, _) => AppText.of(context).condOnBroken,
      paletteLabel: (context) => AppText.of(context).condOnBroken,
      meaning: _meaning((text, _) => text.condOnBroken),
    ),
  };
}

/// The `else:` and `pass` lines read the same for every block.
String Function(BuildContext, Node, CodeRole) _meaning(String Function(AppText text, Node node) head) =>
    (context, node, role) {
      final text = AppText.of(context);
      return switch (role) {
        CodeRole.head => head(text, node),
        CodeRole.otherwise => text.meanElse,
        CodeRole.emptyBody => text.meanPass,
      };
    };

Object? _direction(Node? node) => node?.fields['direction'];

bool _turnsLeft(Node? node) => _direction(node) == 'left';

/// Chooses the grammar when a hint leaves out the number.
const _anyCount = 3;

int? _count(Node node) => node.fields['count'] as int?;

/// The number of a loop. In Arabic, two is a word.
String _countText(BuildContext context, Node node) {
  final count = _count(node);
  if (count == null) return '?';
  return fill(AppText.of(context).chipRepeat(count), {'n': count}, NumberStyleScope.of(context));
}

String _pathLabel(AppText text, Node node) => switch (_direction(node)) {
  'left' => text.condPathLeft,
  'right' => text.condPathRight,
  _ => text.condPathAhead,
};

String _ifMeaning(AppText text, Node? condition) => switch ((condition?.type, _direction(condition))) {
  (null, _) => text.meanIfEmpty,
  ('robot.on_broken', _) => text.meanIfOnBroken,
  (_, 'left') => text.meanIfPathLeft,
  (_, 'right') => text.meanIfPathRight,
  _ => text.meanIfPathAhead,
};
