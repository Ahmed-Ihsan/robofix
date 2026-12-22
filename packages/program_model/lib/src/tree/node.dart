import 'deep_equality.dart';

/// One block. Every kind of block uses this same class; its [type] says which
/// `BlockSpec` describes it.
final class Node {
  const Node({
    required this.id,
    required this.type,
    this.fields = const {},
    this.inputs = const {},
    this.bodies = const {},
  });

  /// Stays the same while the block is edited or moved.
  final String id;

  /// For example `robot.move`.
  final String type;

  /// Simple settings, such as `{'count': 3}`.
  final Map<String, Object> fields;

  /// Plugged-in values, such as a condition. An empty slot is null.
  final Map<String, Node?> inputs;

  /// Lists of nested blocks, such as the inside of a loop.
  final Map<String, List<Node>> bodies;

  /// This block and everything inside it, conditions before bodies.
  Iterable<Node> get withDescendants sync* {
    yield this;
    for (final input in inputs.values) {
      if (input != null) yield* input.withDescendants;
    }
    for (final node in bodies.values.expand((body) => body)) {
      yield* node.withDescendants;
    }
  }

  Node copyWith({
    String? id,
    Map<String, Object>? fields,
    Map<String, Node?>? inputs,
    Map<String, List<Node>>? bodies,
  }) => Node(
    id: id ?? this.id,
    type: type,
    fields: fields ?? this.fields,
    inputs: inputs ?? this.inputs,
    bodies: bodies ?? this.bodies,
  );

  @override
  bool operator ==(Object other) =>
      other is Node &&
      other.id == id &&
      other.type == type &&
      deepEquals(other.fields, fields) &&
      deepEquals(other.inputs, inputs) &&
      deepEquals(other.bodies, bodies);

  @override
  int get hashCode => Object.hash(
    id,
    type,
    deepHash(fields),
    deepHash(inputs),
    deepHash(bodies),
  );

  @override
  String toString() => 'Node($id, $type)';
}
