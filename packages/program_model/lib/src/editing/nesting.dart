import '../specs/spec_registry.dart';
import '../tree/node.dart';

/// The agreed nesting limit, so blocks stay readable on a phone.
const defaultMaxDepth = 3;

/// Whether [node], with everything inside it, may sit at [depth]. A block that
/// holds others needs one free level below it.
bool fitsAtDepth(Node node, int depth, SpecRegistry specs, int maxDepth) {
  final isContainer = specs[node.type]?.isContainer ?? false;
  if (depth > (isContainer ? maxDepth - 1 : maxDepth)) return false;
  return node.bodies.values
      .expand((body) => body)
      .every((child) => fitsAtDepth(child, depth + 1, specs, maxDepth));
}
