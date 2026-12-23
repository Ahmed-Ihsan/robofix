import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../theme/editor_theme.dart';
import '../theme/label_parts.dart';
import 'condition_picker.dart';
import 'editor_scope.dart';
import 'number_picker.dart';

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
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final part in parts)
          switch (part) {
            // The block already says its whole label to a screen reader.
            TextPart(:final text) => ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(text.trim(), style: theme.styles.label),
              ),
            ),
            TokenPart(:final name) when node.inputs.containsKey(name) => _ConditionSlot(node, name),
            TokenPart(:final name) => _Chip(node, name),
          },
      ],
    );
  }
}

/// Looks small, but can be tapped in an area of at least 48 dp.
class _SmallControl extends StatelessWidget {
  const _SmallControl({required this.onTap, required this.padding, required this.decoration, required this.child});

  final VoidCallback onTap;
  final EdgeInsets padding;
  final BoxDecoration decoration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLocked = EditorScope.of(context).controller.isLocked;
    return Semantics(
      container: true,
      button: true,
      enabled: !isLocked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isLocked ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Container(padding: padding, decoration: decoration, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A setting, such as the number of a loop.
class _Chip extends StatelessWidget {
  const _Chip(this.node, this.fieldName);

  final Node node;
  final String fieldName;

  @override
  Widget build(BuildContext context) {
    final EditorScope(:controller, :theme) = EditorScope.of(context);
    return _SmallControl(
      onTap: () {
        final fields = controller.specs[node.type]!.fields;
        switch (fields.firstWhere((field) => field.name == fieldName)) {
          case final IntField field:
            pickNumber(context, controller: controller, theme: theme, node: node, field: field);
          case ChoiceField():
            controller.cycleChoice(node.id, fieldName);
        }
      },
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(color: theme.colors.surface, borderRadius: BorderRadius.circular(8)),
      child: Text(theme.chipText(context, node, fieldName), style: theme.styles.chip),
    );
  }
}

class _ConditionSlot extends StatelessWidget {
  const _ConditionSlot(this.node, this.inputName);

  final Node node;
  final String inputName;

  @override
  Widget build(BuildContext context) {
    final EditorScope(:controller, :theme) = EditorScope.of(context);
    final EditorTheme(:colors, :styles, :texts) = theme;
    final condition = node.inputs[inputName];
    final isEmpty = condition == null;
    return _SmallControl(
      onTap: () => pickCondition(context, controller: controller, theme: theme, nodeId: node.id, inputName: inputName),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isEmpty ? colors.surface.withValues(alpha: 0.18) : colors.surface,
        border: isEmpty ? Border.all(color: colors.surface, width: 2) : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        isEmpty ? texts.conditionEmpty(context) : plainLabel(context, condition, theme),
        style: isEmpty ? styles.condition.copyWith(color: colors.onBlock) : styles.condition,
      ),
    );
  }
}
