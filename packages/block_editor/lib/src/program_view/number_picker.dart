import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton;
import 'package:program_model/program_model.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'picker_sheet.dart';

/// Lets the player tap a number. There is no keyboard.
Future<void> pickNumber(
  BuildContext context, {
  required EditorController controller,
  required EditorTheme theme,
  required Node node,
  required IntField field,
}) async {
  final number = await showPickerSheet<int>(
    context,
    theme: theme,
    title: theme.texts.howMany(context),
    children: (context) => [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final number in controller.allowedValues(node.type, field).cast<int>())
            TextButton(
              key: ValueKey('number $number'),
              onPressed: () => Navigator.pop(context, number),
              style: TextButton.styleFrom(
                minimumSize: const Size(72, 56),
                backgroundColor: number == node.fields[field.name] ? theme.colors.running : theme.colors.bench,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(theme.texts.number(context, number), style: theme.styles.title),
            ),
        ],
      ),
    ],
  );
  // The block may be gone by now.
  if (number != null && controller.program.find(node.id) != null) controller.setField(node.id, field.name, number);
}
