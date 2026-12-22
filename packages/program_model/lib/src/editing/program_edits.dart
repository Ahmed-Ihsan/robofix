import '../specs/block_spec.dart';
import '../specs/spec_registry.dart';
import '../tree/node.dart';
import '../tree/program.dart';
import '../tree/target.dart';
import 'id_source.dart';
import 'nesting.dart';

final class EditLimits {
  const EditLimits({this.maxBlocks, this.maxDepth = defaultMaxDepth});

  /// The most statements the level allows, or null for no limit.
  final int? maxBlocks;
  final int maxDepth;
}

enum EditRefusal {
  notFound,
  intoItself,
  tooDeep,
  tooManyBlocks,
  wrongKind,
  badValue,
}

sealed class EditResult {
  const EditResult();
}

final class Edited extends EditResult {
  const Edited(this.program);

  final Program program;
}

final class Refused extends EditResult {
  const Refused(this.reason);

  final EditRefusal reason;
}

/// Every way a program can change. Dragging, tapping and future editors all
/// use these operations. The original program is never modified.
final class ProgramEdits {
  const ProgramEdits(this.specs, {this.limits = const EditLimits()});

  final SpecRegistry specs;
  final EditLimits limits;

  /// Adds [node]. A value already in the slot is replaced.
  EditResult insert(Program program, Node node, Target at) {
    final refusal = _checkPlace(program, node, at);
    if (refusal != null) return Refused(refusal);
    return _withinBlockLimit(program, _put(program, node, at));
  }

  /// Moves a block with everything inside it. Two filled slots swap values.
  EditResult move(Program program, String nodeId, Target to) {
    final node = program.find(nodeId);
    final from = program.locate(nodeId)?.target;
    if (node == null || from == null)
      return const Refused(EditRefusal.notFound);
    if (from == to) return Edited(program);
    if (_isInside(node, to)) return const Refused(EditRefusal.intoItself);
    final refusal = _checkPlace(program, node, to);
    if (refusal != null) return Refused(refusal);

    final without = _replace(program, nodeId, (_) => null);
    return Edited(switch ((from, to)) {
      (final BodyTarget from, final BodyTarget to) => _put(
        without,
        node,
        _afterRemoving(from, to),
      ),
      (final InputTarget from, final InputTarget to) => _putAndSwap(
        without,
        node,
        from,
        to,
      ),
      _ => program,
    });
  }

  EditResult remove(Program program, String nodeId) {
    if (program.locate(nodeId) == null)
      return const Refused(EditRefusal.notFound);
    return Edited(_replace(program, nodeId, (_) => null));
  }

  /// Copies a statement to the place directly after it.
  EditResult duplicate(Program program, String nodeId, IdSource ids) {
    final node = program.find(nodeId);
    final target = program.locate(nodeId)?.target;
    if (node == null || target == null)
      return const Refused(EditRefusal.notFound);
    if (target is! BodyTarget) return const Refused(EditRefusal.wrongKind);
    final after = BodyTarget(
      target.parentId,
      target.bodyName,
      target.index + 1,
    );
    return _withinBlockLimit(
      program,
      _put(program, _copyWithNewIds(node, ids), after),
    );
  }

  EditResult setField(
    Program program,
    String nodeId,
    String name,
    Object value,
  ) {
    final node = program.find(nodeId);
    if (node == null || program.locate(nodeId) == null)
      return const Refused(EditRefusal.notFound);
    final accepted =
        specs[node.type]?.fields.any(
          (field) => field.name == name && field.accepts(value),
        ) ??
        false;
    if (!accepted) return const Refused(EditRefusal.badValue);
    return Edited(
      _replace(
        program,
        nodeId,
        (node) => node.copyWith(fields: {...node.fields, name: value}),
      ),
    );
  }

  // ---- checks ----

  EditRefusal? _checkPlace(Program program, Node node, Target at) =>
      switch (at) {
        BodyTarget() => _checkBody(program, node, at),
        InputTarget() => _checkInput(program, node, at),
      };

  EditRefusal? _checkBody(Program program, Node node, BodyTarget at) {
    var depth = 1;
    final parentId = at.parentId;
    if (parentId != null) {
      final location = program.locate(parentId);
      final parent = program.find(parentId);
      final hasBody =
          specs[parent?.type ?? '']?.bodies.any(
            (body) => body.name == at.bodyName,
          ) ??
          false;
      if (location == null || !hasBody) return EditRefusal.notFound;
      depth = location.depth + 1;
    } else if (at.bodyName != mainBody) {
      return EditRefusal.notFound;
    }
    if (!specs.isStatement(node)) return EditRefusal.wrongKind;
    return fitsAtDepth(node, depth, specs, limits.maxDepth)
        ? null
        : EditRefusal.tooDeep;
  }

  EditRefusal? _checkInput(Program program, Node node, InputTarget at) {
    if (program.locate(at.parentId) == null) return EditRefusal.notFound;
    final inputs =
        specs[program.find(at.parentId)!.type]?.inputs ?? const <InputSpec>[];
    final slot = inputs
        .where((input) => input.name == at.inputName)
        .firstOrNull;
    if (slot == null) return EditRefusal.notFound;
    final spec = specs[node.type];
    final matches =
        spec != null &&
        spec.kind == BlockKind.value &&
        spec.gives == slot.accepts;
    return matches ? null : EditRefusal.wrongKind;
  }

  EditResult _withinBlockLimit(Program before, Program after) {
    final max = limits.maxBlocks;
    final count = specs.countStatements(after);
    if (max != null && count > max && count > specs.countStatements(before)) {
      return const Refused(EditRefusal.tooManyBlocks);
    }
    return Edited(after);
  }

  bool _isInside(Node node, Target target) {
    final parentId = switch (target) {
      BodyTarget(:final parentId) => parentId,
      InputTarget(:final parentId) => parentId,
    };
    return node.withDescendants.any((inside) => inside.id == parentId);
  }

  // ---- changes ----

  /// Corrects an index when the block leaves the same list first.
  BodyTarget _afterRemoving(BodyTarget from, BodyTarget to) =>
      from.isSameListAs(to) && from.index < to.index
      ? BodyTarget(to.parentId, to.bodyName, to.index - 1)
      : to;

  Program _putAndSwap(
    Program without,
    Node node,
    InputTarget from,
    InputTarget to,
  ) {
    final replaced = without.find(to.parentId)!.inputs[to.inputName];
    final moved = _put(without, node, to);
    // If the replaced value contained the moved one, its old slot is gone too.
    final canSwap = replaced != null && moved.locate(from.parentId) != null;
    return canSwap ? _put(moved, replaced, from) : moved;
  }

  Program _put(Program program, Node node, Target at) => switch (at) {
    BodyTarget(parentId: null, :final index) => _withBody(
      program,
      _insertAt(program.body, node, index),
    ),
    BodyTarget(:final parentId?, :final bodyName, :final index) => _replace(
      program,
      parentId,
      (parent) => parent.copyWith(
        bodies: {
          ...parent.bodies,
          bodyName: _insertAt(parent.bodies[bodyName] ?? const [], node, index),
        },
      ),
    ),
    InputTarget(:final parentId, :final inputName) => _replace(
      program,
      parentId,
      (parent) => parent.copyWith(inputs: {...parent.inputs, inputName: node}),
    ),
  };

  List<Node> _insertAt(List<Node> list, Node node, int index) =>
      [...list]..insert(index.clamp(0, list.length), node);

  Program _withBody(Program program, List<Node> body) => Program(
    schemaVersion: program.schemaVersion,
    body: body,
    definitions: program.definitions,
  );

  /// Replaces one block with the result of [change], or removes it if null.
  Program _replace(
    Program program,
    String id,
    Node? Function(Node node) change,
  ) => _withBody(program, _replaceInList(program.body, id, change));

  List<Node> _replaceInList(
    List<Node> list,
    String id,
    Node? Function(Node node) change,
  ) => [for (final node in list) ?_replaceInNode(node, id, change)];

  Node? _replaceInNode(Node node, String id, Node? Function(Node node) change) {
    if (node.id == id) return change(node);
    if (node.inputs.isEmpty && node.bodies.isEmpty) return node;
    return node.copyWith(
      inputs: {
        for (final MapEntry(:key, :value) in node.inputs.entries)
          key: value == null ? null : _replaceInNode(value, id, change),
      },
      bodies: {
        for (final MapEntry(:key, :value) in node.bodies.entries)
          key: _replaceInList(value, id, change),
      },
    );
  }

  Node _copyWithNewIds(Node node, IdSource ids) => node.copyWith(
    id: ids.next(),
    inputs: {
      for (final MapEntry(:key, :value) in node.inputs.entries)
        key: value == null ? null : _copyWithNewIds(value, ids),
    },
    bodies: {
      for (final MapEntry(:key, :value) in node.bodies.entries)
        key: [for (final child in value) _copyWithNewIds(child, ids)],
    },
  );
}
