import '../tree/node.dart';
import '../tree/program.dart';
import 'code_writer.dart';

/// The whole program as lines of code. Each line knows its block.
List<CodeLine> codeView(Program program, Map<String, CodeEmitter> emitters) {
  final lines = <CodeLine>[];
  for (final node in program.body) {
    _NodeWriter(node, emitters, lines, 0).write();
  }
  return lines;
}

/// Plain text with four spaces per level.
String codeText(List<CodeLine> lines) => lines.join('\n');

class _NodeWriter implements CodeWriter {
  _NodeWriter(this.node, this.emitters, this.lines, this.indent);

  static const _emptySlot = '___';

  final Node node;
  final Map<String, CodeEmitter> emitters;
  final List<CodeLine> lines;
  final int indent;
  String _expression = _emptySlot;

  void write() {
    final emitter = emitters[node.type];
    if (emitter == null)
      throw ArgumentError('No code for the block ${node.type}');
    emitter.emit(node, this);
  }

  @override
  void line(String text, {CodeRole role = CodeRole.head}) =>
      lines.add(CodeLine(text, indent: indent, nodeId: node.id, role: role));

  @override
  void expression(String text) => _expression = text;

  @override
  String input(String name) {
    final value = node.inputs[name];
    if (value == null) return _emptySlot;
    return (_NodeWriter(value, emitters, lines, indent)..write())._expression;
  }

  @override
  void body(String name) {
    final blocks = node.bodies[name] ?? const [];
    if (blocks.isEmpty) {
      lines.add(
        CodeLine(
          'pass',
          indent: indent + 1,
          nodeId: node.id,
          role: CodeRole.emptyBody,
        ),
      );
      return;
    }
    for (final block in blocks) {
      _NodeWriter(block, emitters, lines, indent + 1).write();
    }
  }
}
