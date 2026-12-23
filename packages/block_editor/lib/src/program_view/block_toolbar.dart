import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show IconButton;
import 'package:program_model/program_model.dart';

import '../theme/editor_theme.dart';
import 'editor_scope.dart';

/// What can be done with the selected block.
class BlockToolbar extends StatelessWidget {
  const BlockToolbar(this.node, {super.key});

  /// The room it takes below a block's top row.
  static const height = 68.0;

  final Node node;

  @override
  Widget build(BuildContext context) {
    final scope = EditorScope.of(context);
    final EditorScope(:controller, :theme) = scope;
    final EditorTheme(:colors, :texts) = theme;
    final direction = scope.choiceOf(node);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      // A tap on a disabled tool must not reach the bench and deselect.
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: () {},
        child: Container(
          height: height - 16,
          margin: const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 8),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.line, strokeAlign: BorderSide.strokeAlignOutside),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _button(
                theme,
                EditorIcon.up,
                texts.moveUp(context),
                controller.canMoveUp ? controller.moveSelectedUp : null,
              ),
              _button(
                theme,
                EditorIcon.down,
                texts.moveDown(context),
                controller.canMoveDown ? controller.moveSelectedDown : null,
              ),
              if (controller.canDuplicate)
                _button(theme, EditorIcon.copy, texts.copy(context), controller.duplicateSelected),
              if (controller.canDelete)
                _button(theme, EditorIcon.bin, texts.delete(context), controller.deleteSelected),
              if (direction != null)
                _ToolButton(
                  icon: theme.appearanceOf(node.type).icon(node, colors.ink, 24),
                  label: texts.changeDirection(context),
                  onPressed: () => controller.cycleChoice(node.id, direction),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(EditorTheme theme, EditorIcon icon, String label, VoidCallback? onPressed) {
    final color = theme.colors.ink.withValues(alpha: onPressed == null ? 0.3 : 1);
    return _ToolButton(icon: theme.icon(icon, color, 24), label: label, onPressed: onPressed);
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.icon, required this.label, required this.onPressed});

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: icon,
    tooltip: label,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
  );
}
