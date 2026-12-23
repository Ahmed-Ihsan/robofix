import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../theme/editor_theme.dart';
import '../theme/label_parts.dart';
import 'editor_scope.dart';

/// The words of a block, with its settings and condition in their places.
/// It wraps, so large text makes the block taller.
class BlockLabel extends StatelessWidget {
  const BlockLabel(this.node, {super.key});

  final Node node;

  @override
  Widget build(BuildContext context) {
    final theme = EditorScope.of(context).theme;
    final parts = splitLabel(theme.appearanceOf(node.type).label(context, node));
    return Wrap(
      spacing: 7,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final part in parts)
          switch (part) {
            // The block already says its whole label to a screen reader.
            TextPart(:final text) => ExcludeSemantics(child: Text(text.trim(), style: theme.styles.label)),
            TokenPart(:final name) when node.inputs.containsKey(name) => _ConditionSlot(node, name),
            TokenPart(:final name) => _Chip(theme.chipText(context, node, name)),
          },
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = EditorScope.of(context).theme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(color: theme.colors.surface, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: theme.styles.chip),
    );
  }
}

class _ConditionSlot extends StatelessWidget {
  const _ConditionSlot(this.node, this.inputName);

  final Node node;
  final String inputName;

  @override
  Widget build(BuildContext context) {
    final EditorTheme(:colors, :styles, :texts) = EditorScope.of(context).theme;
    final condition = node.inputs[inputName];
    final isEmpty = condition == null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isEmpty ? colors.surface.withValues(alpha: 0.18) : colors.surface,
        border: isEmpty ? Border.all(color: colors.surface, width: 2) : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        isEmpty ? texts.conditionEmpty(context) : plainLabel(context, condition, EditorScope.of(context).theme),
        style: isEmpty ? styles.condition.copyWith(color: colors.onBlock) : styles.condition,
      ),
    );
  }
}
