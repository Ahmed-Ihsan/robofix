import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _text = TextStyle(fontSize: 12, color: _black);

/// An icon that tests can find by its name.
class FakeIcon extends StatelessWidget {
  const FakeIcon(this.name, this.size, {super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size);
}

BlockAppearance _look(String name, String Function(Node node) label, {String Function(Node? node)? icon}) =>
    BlockAppearance(
      color: const Color(0xFF2D5BE3),
      edgeColor: const Color(0xFF1D3FA8),
      icon: (node, _, size) => FakeIcon(icon?.call(node) ?? name, size),
      label: (_, node) => label(node),
      paletteLabel: (_) => name,
      meaning: (_, node, _) => label(node),
      bodyLabel: (_, body) => body == 'else' ? 'Else' : null,
    );

BlockAppearance fakeLook(String name) => _look(name, (_) => name);

/// The same theme for other blocks.
EditorTheme withAppearances(Map<String, BlockAppearance> appearances) => EditorTheme(
  appearances: appearances,
  colors: fakeTheme.colors,
  styles: fakeTheme.styles,
  texts: fakeTheme.texts,
  icon: fakeTheme.icon,
);

String _direction(Node? node) => '${node?.fields['direction'] ?? 'right'}';

/// Plain words and squares, without the app's texts and art.
final fakeTheme = EditorTheme(
  appearances: {
    'robot.move': _look('Move', (_) => 'Move forward'),
    'robot.turn': _look('Turn', (node) => 'Turn ${_direction(node)}', icon: (node) => 'turn ${_direction(node)}'),
    'robot.repair': _look('Repair', (_) => 'Repair'),
    'core.repeat': _look('Repeat', (_) => 'Repeat [count] times'),
    'core.if': _look('If', (_) => 'If [condition]'),
    'core.if_else': _look('If/else', (_) => 'If [condition]'),
    'robot.path_clear': _look('Path', (node) => 'path ${_direction(node)} is clear'),
    'robot.on_broken': _look('Broken', (_) => 'on a broken machine'),
  },
  colors: const EditorColors(
    bench: Color(0xFFEDF2FC),
    surface: _white,
    onBlock: _white,
    ink: _black,
    line: Color(0xFFD3DDF2),
    running: Color(0xFFFFB31F),
    problem: Color(0xFFEF5A43),
    mainEdge: Color(0xFFD98A00),
    codeBackground: _black,
    codeText: _white,
    codeKeyword: Color(0xFFFFC95C),
    codeCall: Color(0xFF74E3C6),
    codeSelected: Color(0xFF33447F),
    codeMeaning: _white,
  ),
  styles: const EditorStyles(
    label: TextStyle(fontSize: 12, color: _white),
    chip: _text,
    condition: _text,
    palette: TextStyle(fontSize: 8, color: _black),
    title: _text,
    button: _text,
    code: _text,
    meaning: _text,
  ),
  texts: EditorTexts(
    howMany: (_) => 'How many times?',
    conditionTitle: (_) => 'If what is true?',
    conditionEmpty: (_) => 'choose one',
    moveUp: (_) => 'Move up',
    moveDown: (_) => 'Move down',
    copy: (_) => 'Copy',
    delete: (_) => 'Delete',
    cancel: (_) => 'Cancel',
    changeDirection: (_) => 'Change direction',
    codeTitle: (_) => 'Your program in Python',
    codeEmpty: (_) => 'Add a block first.',
    closeCode: (_) => 'Back to blocks',
    number: (_, number) => '$number',
    blockPosition: (_, {required label, required index, required total, required depth}) =>
        '$label. Block $index of $total, level $depth',
    running: (_) => 'Running now',
    problem: (_) => 'Look at this block',
  ),
  icon: (icon, _, size) => FakeIcon(icon.name, size),
);
