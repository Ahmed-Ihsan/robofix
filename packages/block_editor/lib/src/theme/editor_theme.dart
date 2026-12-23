import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import 'block_appearance.dart';
import 'label_parts.dart';

/// The icons the editor needs besides those of the blocks.
enum EditorIcon { grip, bin, copy, up, down }

final class EditorColors {
  const EditorColors({
    required this.bench,
    required this.surface,
    required this.onBlock,
    required this.ink,
    required this.line,
    required this.running,
    required this.problem,
    required this.mainEdge,
    required this.codeBackground,
    required this.codeText,
    required this.codeKeyword,
    required this.codeCall,
    required this.codeSelected,
    required this.codeMeaning,
  });

  final Color bench;

  /// Behind chips, tools, the palette and sheets.
  final Color surface;

  /// Text and icons on a block.
  final Color onBlock;
  final Color ink;
  final Color line;
  final Color running;
  final Color problem;

  /// The darker line along the bottom of a main button.
  final Color mainEdge;

  final Color codeBackground;

  /// Also the meaning of a selected line.
  final Color codeText;
  final Color codeKeyword;
  final Color codeCall;
  final Color codeSelected;
  final Color codeMeaning;
}

final class EditorStyles {
  const EditorStyles({
    required this.label,
    required this.chip,
    required this.condition,
    required this.palette,
    required this.title,
    required this.button,
    required this.code,
    required this.meaning,
  });

  final TextStyle label;
  final TextStyle chip;
  final TextStyle condition;
  final TextStyle palette;
  final TextStyle title;
  final TextStyle button;

  /// Needs a font size and a typeface with letters of equal width.
  final TextStyle code;

  /// The explanation under a line of code.
  final TextStyle meaning;
}

typedef EditorText = String Function(BuildContext context);

final class EditorTexts {
  const EditorTexts({
    required this.howMany,
    required this.conditionTitle,
    required this.conditionEmpty,
    required this.moveUp,
    required this.moveDown,
    required this.copy,
    required this.delete,
    required this.cancel,
    required this.changeDirection,
    required this.codeTitle,
    required this.codeEmpty,
    required this.closeCode,
    required this.number,
    required this.blockPosition,
    required this.running,
    required this.problem,
  });

  final EditorText howMany;
  final EditorText conditionTitle;
  final EditorText conditionEmpty;
  final EditorText moveUp;
  final EditorText moveDown;
  final EditorText copy;
  final EditorText delete;
  final EditorText cancel;
  final EditorText changeDirection;
  final EditorText codeTitle;

  /// Shown instead of code when the program is empty.
  final EditorText codeEmpty;
  final EditorText closeCode;

  /// A number in the player's digits.
  final String Function(BuildContext context, int number) number;

  /// What a screen reader says for a block.
  final String Function(
    BuildContext context, {
    required String label,
    required int index,
    required int total,
    required int depth,
  })
  blockPosition;

  /// Added for a screen reader to the block that runs or needs attention.
  final EditorText running;
  final EditorText problem;
}

/// Everything the app decides about how the editor looks and reads.
final class EditorTheme {
  const EditorTheme({
    required this.appearances,
    required this.colors,
    required this.styles,
    required this.texts,
    required this.icon,
  });

  /// By block type.
  final Map<String, BlockAppearance> appearances;
  final EditorColors colors;
  final EditorStyles styles;
  final EditorTexts texts;
  final Widget Function(EditorIcon icon, Color color, double size) icon;

  BlockAppearance appearanceOf(String type) =>
      appearances[type] ?? (throw ArgumentError('The block $type has no appearance'));

  /// The words on a setting's control.
  String chipText(BuildContext context, Node node, String field) {
    final text = appearanceOf(node.type).chipText;
    if (text != null) return text(context, node, field);
    final value = node.fields[field];
    return value is int ? texts.number(context, value) : '$value';
  }
}

/// The label of a block as plain words, with its settings and condition.
String plainLabel(BuildContext context, Node node, EditorTheme theme) => [
  for (final part in splitLabel(theme.appearanceOf(node.type).label(context, node)))
    switch (part) {
      TextPart(:final text) => text,
      TokenPart(:final name) when node.inputs.containsKey(name) => switch (node.inputs[name]) {
        final Node value => plainLabel(context, value, theme),
        null => theme.texts.conditionEmpty(context),
      },
      TokenPart(:final name) => theme.chipText(context, node, name),
    },
].join();
