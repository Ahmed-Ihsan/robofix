import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton;
import 'package:program_model/program_model.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'picker_sheet.dart';

/// Lets the player choose what goes into a condition slot, or empty it.
Future<void> pickCondition(
  BuildContext context, {
  required EditorController controller,
  required EditorTheme theme,
  required String nodeId,
  required String inputName,
}) async {
  Node? current() => controller.program.find(nodeId)?.inputs[inputName];

  // A record tells "Delete" apart from "Cancel".
  final choice = await showPickerSheet<({Node? condition})>(
    context,
    theme: theme,
    title: theme.texts.conditionTitle(context),
    children: (context) => [
      for (final condition in controller.conditionsFor(nodeId, inputName))
        _Row(
          icon: (color) => theme.appearanceOf(condition.type).icon(condition, color, 24),
          label: plainLabel(context, condition, theme),
          color: theme.appearanceOf(condition.type).edgeColor,
          theme: theme,
          onTap: () => Navigator.pop(context, (condition: condition)),
        ),
      if (current() != null && controller.canDelete)
        _Row(
          icon: (color) => theme.icon(EditorIcon.bin, color, 24),
          label: theme.texts.delete(context),
          color: theme.colors.ink,
          theme: theme,
          onTap: () => Navigator.pop(context, (condition: null)),
        ),
    ],
  );
  // The block may be gone by now.
  if (choice == null || controller.program.find(nodeId) == null) return;
  if (choice.condition case final condition?) {
    controller.setCondition(nodeId, inputName, condition);
  } else if (current() case final old?) {
    controller.delete(old.id);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.color, required this.theme, required this.onTap});

  final Widget Function(Color color) icon;
  final String label;
  final Color color;
  final EditorTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        backgroundColor: color.withValues(alpha: 0.09),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        children: [
          icon(color),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: theme.styles.button.copyWith(color: color)),
          ),
        ],
      ),
    ),
  );
}
