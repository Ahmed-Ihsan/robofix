import 'deep_equality.dart';
import 'node.dart';
import 'target.dart';

/// Where a block is, and how deeply it is nested. The main program is depth 1.
final class Location {
  const Location(this.target, this.depth);

  final Target target;
  final int depth;
}

/// A complete program. It never changes: every edit creates a new one.
final class Program {
  const Program({
    this.schemaVersion = 1,
    this.body = const [],
    this.definitions = const [],
  });

  final int schemaVersion;

  /// The main program.
  final List<Node> body;

  /// Reserved for functions. Always empty in the first version.
  final List<Node> definitions;

  /// Every block in reading order, conditions before bodies.
  Iterable<Node> get allNodes =>
      [...body, ...definitions].expand((node) => node.withDescendants);

  Node? find(String id) {
    for (final node in allNodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  /// The place of a block in the main program, or null.
  Location? locate(String id) => _locateIn(body, null, mainBody, 1, id);

  static Location? _locateIn(
    List<Node> list,
    String? parentId,
    String bodyName,
    int depth,
    String id,
  ) {
    for (final (index, node) in list.indexed) {
      if (node.id == id)
        return Location(BodyTarget(parentId, bodyName, index), depth);
      final inside = _locateInside(node, depth, id);
      if (inside != null) return inside;
    }
    return null;
  }

  static Location? _locateInside(Node node, int depth, String id) {
    for (final MapEntry(key: name, value: input) in node.inputs.entries) {
      if (input == null) continue;
      if (input.id == id) return Location(InputTarget(node.id, name), depth);
      final inside = _locateInside(input, depth, id);
      if (inside != null) return inside;
    }
    for (final MapEntry(key: name, value: body) in node.bodies.entries) {
      final inside = _locateIn(body, node.id, name, depth + 1, id);
      if (inside != null) return inside;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Program &&
      other.schemaVersion == schemaVersion &&
      deepEquals(other.body, body) &&
      deepEquals(other.definitions, definitions);

  @override
  int get hashCode =>
      Object.hash(schemaVersion, deepHash(body), deepHash(definitions));

  @override
  String toString() => 'Program(${body.length} top-level blocks)';
}
