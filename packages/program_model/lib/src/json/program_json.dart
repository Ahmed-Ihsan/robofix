import '../tree/node.dart';
import '../tree/program.dart';

const _currentVersion = 1;

/// Reads a saved program. Throws [FormatException] if anything is wrong with
/// its structure. Unknown block types are accepted here; the validator finds them.
Program programFromJson(Map<String, Object?> json) {
  final version = json['schemaVersion'];
  if (version != _currentVersion)
    throw FormatException('Unknown program version: $version');
  final usedIds = <String>{};
  return Program(
    body: _readList(json['body'], usedIds),
    definitions: json['definitions'] == null
        ? const []
        : _readList(json['definitions'], usedIds),
  );
}

Map<String, Object?> programToJson(Program program) => {
  'schemaVersion': program.schemaVersion,
  'body': [for (final node in program.body) _writeNode(node)],
  'definitions': [for (final node in program.definitions) _writeNode(node)],
};

List<Node> _readList(Object? json, Set<String> usedIds) {
  if (json is! List)
    throw FormatException('Expected a list of blocks, found: $json');
  return List.unmodifiable([for (final item in json) _readNode(item, usedIds)]);
}

Node _readNode(Object? json, Set<String> usedIds) {
  if (json is! Map<String, Object?>)
    throw FormatException('Expected a block, found: $json');
  final id = json['id'];
  final type = json['type'];
  if (id is! String || type is! String)
    throw FormatException('A block needs an id and a type: $json');
  if (!usedIds.add(id)) throw FormatException('Two blocks have the id $id');
  return Node(
    id: id,
    type: type,
    fields: _readMap(
      json['fields'],
      (value) => value ?? (throw FormatException('Empty setting in block $id')),
    ),
    inputs: _readMap(
      json['inputs'],
      (value) => value == null ? null : _readNode(value, usedIds),
    ),
    bodies: _readMap(json['bodies'], (value) => _readList(value, usedIds)),
  );
}

Map<String, T> _readMap<T>(Object? json, T Function(Object? value) read) {
  if (json == null) return const {};
  if (json is! Map<String, Object?>)
    throw FormatException('Expected named parts, found: $json');
  return Map.unmodifiable({
    for (final entry in json.entries) entry.key: read(entry.value),
  });
}

Map<String, Object?> _writeNode(Node node) => {
  'id': node.id,
  'type': node.type,
  if (node.fields.isNotEmpty) 'fields': node.fields,
  if (node.inputs.isNotEmpty)
    'inputs': {
      for (final MapEntry(:key, :value) in node.inputs.entries)
        key: value == null ? null : _writeNode(value),
    },
  if (node.bodies.isNotEmpty)
    'bodies': {
      for (final MapEntry(:key, :value) in node.bodies.entries)
        key: [for (final child in value) _writeNode(child)],
    },
};
