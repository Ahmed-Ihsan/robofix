import '../tree/node.dart';

/// The blocks and choices a level offers.
final class AllowedBlocks {
  const AllowedBlocks(this.types, {this.choices = const {}});

  final Set<String> types;

  /// Block type, then setting name, then the values offered. Settings that are
  /// not listed are not limited.
  final Map<String, Map<String, List<Object>>> choices;

  bool allows(Node node) {
    if (!types.contains(node.type)) return false;
    final limits = choices[node.type] ?? const {};
    return limits.entries.every(
      (limit) => limit.value.contains(node.fields[limit.key]),
    );
  }
}
