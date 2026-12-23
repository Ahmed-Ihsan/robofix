import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton, showModalBottomSheet;

import '../theme/editor_theme.dart';

/// Opens a sheet at the bottom with a title, [children] and Cancel. It is
/// drawn outside the program view, so it receives its theme.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required EditorTheme theme,
  required String title,
  required List<Widget> Function(BuildContext context) children,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: theme.colors.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
  // useSafeArea leaves the bottom to us: the sheet's colour goes behind the
  // navigation bar, but its buttons do not.
  builder: (context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: theme.styles.title)),
          const SizedBox(height: 16),
          ...children(context),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 52),
              backgroundColor: theme.colors.bench,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(theme.texts.cancel(context), style: theme.styles.button),
          ),
        ],
      ),
    ),
  ),
);
