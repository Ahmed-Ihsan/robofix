import '../tree/node.dart';

/// Which part of a block a line of code shows.
enum CodeRole {
  /// The first line of a block.
  head,

  /// The `else:` line.
  otherwise,

  /// `pass`, in a body without blocks.
  emptyBody,
}

final class CodeLine {
  const CodeLine(
    this.text, {
    required this.indent,
    required this.nodeId,
    this.role = CodeRole.head,
  });

  final String text;

  /// In levels, not spaces.
  final int indent;
  final String nodeId;
  final CodeRole role;

  @override
  String toString() => '${'    ' * indent}$text';
}

/// What a block may do while it writes itself as code.
abstract interface class CodeWriter {
  void line(String text, {CodeRole role = CodeRole.head});

  /// Used by value blocks, which are part of another block's line.
  void expression(String text);

  /// The code of a plugged-in value, or `___` when the slot is empty.
  String input(String name);

  /// Writes nested blocks one level deeper, or `pass` when there are none.
  void body(String name);
}

/// Shows one type of block as code.
abstract interface class CodeEmitter {
  void emit(Node node, CodeWriter out);
}
