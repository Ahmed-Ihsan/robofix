import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show IconButton;

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';

/// What can be done with the selected block.
///
/// It stays in one place and keeps its height, also when nothing is selected.
/// So quick taps on one tool never land on something else.
class BlockToolbar extends StatelessWidget {
  const BlockToolbar({required this.controller, required this.theme, super.key});

  final EditorController controller;
  final EditorTheme theme;

  @override
  Widget build(BuildContext context) {
    final EditorTheme(:colors, :texts) = theme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final selectedId = controller.selectedId;
          final node = selectedId == null ? null : controller.program.find(selectedId);
          final direction = node == null ? null : controller.choiceOf(node);
          final canEdit = node != null && !controller.isLocked;
          return Row(
            children: [
              _button(
                EditorIcon.up,
                texts.moveUp(context),
                canEdit && controller.canMoveUp ? controller.moveSelectedUp : null,
              ),
              _button(
                EditorIcon.down,
                texts.moveDown(context),
                canEdit && controller.canMoveDown ? controller.moveSelectedDown : null,
              ),
              if (controller.canDuplicate)
                _button(EditorIcon.copy, texts.copy(context), canEdit ? controller.duplicateSelected : null),
              if (controller.canDelete)
                _button(EditorIcon.bin, texts.delete(context), canEdit ? controller.deleteSelected : null),
              // The last tool, so the others keep their places without it.
              if (node != null && direction != null)
                _ToolButton(
                  icon: theme.appearanceOf(node.type).icon(node, _color(isEnabled: canEdit), 24),
                  label: texts.changeDirection(context),
                  onPressed: canEdit ? () => controller.cycleChoice(node.id, direction) : null,
                ),
            ],
          );
        },
      ),
    );
  }

  Color _color({required bool isEnabled}) => theme.colors.ink.withValues(alpha: isEnabled ? 1 : 0.3);

  Widget _button(EditorIcon icon, String label, VoidCallback? onPressed) => _ToolButton(
    icon: theme.icon(icon, _color(isEnabled: onPressed != null), 24),
    label: label,
    onPressed: onPressed,
  );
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
