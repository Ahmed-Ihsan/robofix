import '../specs/block_spec.dart';
import '../specs/spec_registry.dart';
import '../tree/node.dart';
import '../tree/program.dart';
import '../tree/target.dart';
import 'nesting.dart';

/// Where a tapped palette block goes: inside a selected container, after any
/// other selected block, or at the end of the program.
Target addTarget(Program program, SpecRegistry specs, String? selectedId) {
  final end = BodyTarget(null, mainBody, program.body.length);
  if (selectedId == null) return end;
  final selected = program.find(selectedId);
  final target = program.locate(selectedId)?.target;
  if (selected == null || target == null) return end;
  if (target is! BodyTarget) return _after(_owner(program, target));

  final spec = specs[selected.type];
  if (spec == null || !spec.isContainer) return _after(target);
  final body = spec.bodies.first.name;
  return BodyTarget(selected.id, body, selected.bodies[body]?.length ?? 0);
}

/// The next place above a block, or null at the top. Together with [stepDown]
/// this reaches every place that dragging can reach.
Target? stepUp(
  Program program,
  SpecRegistry specs,
  String nodeId, {
  int maxDepth = defaultMaxDepth,
}) {
  final place = _Place.find(program, specs, nodeId);
  if (place == null) return null;
  final BodyTarget(:parentId, :bodyName, :index) = place.target;
  if (index > 0) {
    final above = place.siblings[index - 1];
    final body = place.enterableBodies(above, maxDepth).lastOrNull;
    if (body != null)
      return BodyTarget(
        above.id,
        body.name,
        above.bodies[body.name]?.length ?? 0,
      );
    return BodyTarget(parentId, bodyName, index - 1);
  }
  if (parentId == null) return null;
  final parent = program.find(parentId)!;
  final bodies = specs[parent.type]!.bodies;
  final position = bodies.indexWhere((body) => body.name == bodyName);
  if (position > 0) {
    final previous = bodies[position - 1].name;
    return BodyTarget(parentId, previous, parent.bodies[previous]?.length ?? 0);
  }
  return program.locate(parentId)!.target;
}

/// The next place below a block, or null at the bottom.
Target? stepDown(
  Program program,
  SpecRegistry specs,
  String nodeId, {
  int maxDepth = defaultMaxDepth,
}) {
  final place = _Place.find(program, specs, nodeId);
  if (place == null) return null;
  final BodyTarget(:parentId, :bodyName, :index) = place.target;
  if (index < place.siblings.length - 1) {
    final below = place.siblings[index + 1];
    final body = place.enterableBodies(below, maxDepth).firstOrNull;
    if (body != null) return BodyTarget(below.id, body.name, 0);
    return BodyTarget(parentId, bodyName, index + 2);
  }
  if (parentId == null) return null;
  final bodies = specs[program.find(parentId)!.type]!.bodies;
  final position = bodies.indexWhere((body) => body.name == bodyName);
  if (position < bodies.length - 1)
    return BodyTarget(parentId, bodies[position + 1].name, 0);
  return _after(program.locate(parentId)!.target as BodyTarget);
}

BodyTarget _after(BodyTarget target) =>
    BodyTarget(target.parentId, target.bodyName, target.index + 1);

/// The place of the statement that owns a condition slot.
BodyTarget _owner(Program program, Target target) => switch (target) {
  BodyTarget() => target,
  InputTarget(:final parentId) => _owner(
    program,
    program.locate(parentId)!.target,
  ),
};

/// A statement together with its list and depth.
class _Place {
  _Place(this.node, this.target, this.depth, this.siblings, this.specs);

  final Node node;
  final BodyTarget target;
  final int depth;
  final List<Node> siblings;
  final SpecRegistry specs;

  static _Place? find(Program program, SpecRegistry specs, String nodeId) {
    final node = program.find(nodeId);
    final location = program.locate(nodeId);
    final target = location?.target;
    if (node == null || target is! BodyTarget) return null;
    final parentId = target.parentId;
    final siblings = parentId == null
        ? program.body
        : program.find(parentId)!.bodies[target.bodyName]!;
    return _Place(node, target, location!.depth, siblings, specs);
  }

  /// The bodies of [neighbour], or none if this block would be too deep there.
  List<BodySpec> enterableBodies(Node neighbour, int maxDepth) =>
      fitsAtDepth(node, depth + 1, specs, maxDepth)
      ? specs[neighbour.type]?.bodies ?? const []
      : const [];
}
