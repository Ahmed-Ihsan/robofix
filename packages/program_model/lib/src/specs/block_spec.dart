import '../tree/node.dart';

enum BlockKind { statement, value, definition }

enum ValueType { boolean, number }

/// A simple setting on a block.
sealed class FieldSpec {
  const FieldSpec();

  String get name;
  Object get defaultValue;
  bool accepts(Object value);
}

final class IntField extends FieldSpec {
  const IntField(
    this.name, {
    required this.min,
    required this.max,
    required this.defaultValue,
  });

  @override
  final String name;
  final int min;
  final int max;
  @override
  final int defaultValue;

  @override
  bool accepts(Object value) => value is int && value >= min && value <= max;
}

final class ChoiceField extends FieldSpec {
  const ChoiceField(this.name, this.options, {required this.defaultValue});

  @override
  final String name;
  final List<String> options;
  @override
  final String defaultValue;

  @override
  bool accepts(Object value) => options.contains(value);
}

/// A slot for a plugged-in value.
final class InputSpec {
  const InputSpec(this.name, this.accepts);

  final String name;
  final ValueType accepts;
}

/// A named area for nested blocks.
final class BodySpec {
  const BodySpec(this.name);

  final String name;
}

/// What one type of block contains. The editor draws blocks from this alone.
final class BlockSpec {
  const BlockSpec({
    required this.type,
    required this.kind,
    required this.category,
    this.gives,
    this.fields = const [],
    this.inputs = const [],
    this.bodies = const [],
  });

  final String type;
  final BlockKind kind;

  /// The colour group: motion, action, loop or decision.
  final String category;

  /// What a value block produces. Null for other blocks.
  final ValueType? gives;

  final List<FieldSpec> fields;
  final List<InputSpec> inputs;
  final List<BodySpec> bodies;

  /// Whether the block can hold other blocks.
  bool get isContainer => bodies.isNotEmpty;

  /// A new block with default settings, empty slots and empty bodies.
  Node create(String id, {Map<String, Object> fields = const {}}) => Node(
    id: id,
    type: type,
    fields: {
      for (final field in this.fields)
        field.name: fields[field.name] ?? field.defaultValue,
    },
    inputs: {for (final input in inputs) input.name: null},
    bodies: {for (final body in bodies) body.name: const []},
  );
}
