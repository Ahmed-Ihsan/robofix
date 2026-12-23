import 'package:flutter/foundation.dart';
import 'package:program_model/program_model.dart';

/// The program being edited, with undo, the selection and the edit lock.
///
/// Tapping and dragging both go through this class, so the rules of a level
/// are the same for both.
class EditorController extends ChangeNotifier {
  /// Pass unfinished work as [program]. Without it, the [starter] is shown.
  EditorController({
    required this.specs,
    required this.starter,
    required this.allowed,
    required List<String> palette,
    Program? program,
    int? maxBlocks,
    this.canDelete = true,
    this.canDuplicate = true,
    this.isReadOnly = false,
  }) : palette = List.unmodifiable(palette.where((type) => specs[type]?.kind == BlockKind.statement)),
       _edits = ProgramEdits(specs, limits: EditLimits(maxBlocks: maxBlocks)),
       _history = EditHistory(program ?? starter);

  /// A [program] that can be run and read, but never changed.
  EditorController.readOnly({required SpecRegistry specs, required Program program})
    : this(
        specs: specs,
        starter: program,
        allowed: AllowedBlocks({for (final node in program.allNodes) node.type}),
        palette: const [],
        canDelete: false,
        canDuplicate: false,
        isReadOnly: true,
      );

  final SpecRegistry specs;
  final Program starter;
  final AllowedBlocks allowed;

  /// The statements the level offers, in the level's order. This is not the
  /// same as [allowed]: a starter may use blocks that cannot be added.
  final List<String> palette;
  final bool canDelete;
  final bool canDuplicate;
  final bool isReadOnly;

  final ProgramEdits _edits;
  final EditHistory _history;

  String? _selectedId;
  String? _activeId;
  String? _problemId;
  int _activeSerial = 0;
  int _problemSerial = 0;
  bool _isLocked = false;
  EditRefusal? _refusal;

  Program get program => _history.current;
  String? get selectedId => _selectedId;

  /// The block that is running now.
  String? get activeId => _activeId;

  /// The block that needs the player's attention.
  String? get problemId => _problemId;

  /// Grow with each [showActive] and [showProblem], because the same block
  /// can run or be a problem several times in a row.
  int get activeSerial => _activeSerial;
  int get problemSerial => _problemSerial;

  /// True while the program runs, and always when it is [isReadOnly].
  /// Nothing can be edited then.
  bool get isLocked => _isLocked || isReadOnly;

  /// Why the last edit was refused. Whatever happens next clears it: an edit,
  /// a selection, a run or a new problem.
  EditRefusal? get refusal => _refusal;

  bool get canUndo => !isLocked && _history.canUndo;
  bool get canRedo => !isLocked && _history.canRedo;
  bool get canMoveUp => _step(stepUp) != null;
  bool get canMoveDown => _step(stepDown) != null;

  // ---- what is shown ----

  void select(String? id) {
    if (isLocked) return;
    _selectedId = _existing(id);
    _refusal = null;
    notifyListeners();
  }

  /// Selects a block, or deselects it if it is selected.
  void toggle(String id) => select(_selectedId == id ? null : id);

  /// Starts a run. The problem of the last run is over.
  void lock() {
    _isLocked = true;
    _problemId = null;
    _refusal = null;
    notifyListeners();
  }

  void unlock() {
    _isLocked = false;
    _activeId = null;
    notifyListeners();
  }

  void showActive(String? id) {
    _activeId = _existing(id);
    _activeSerial++;
    notifyListeners();
  }

  void showProblem(String? id) {
    _problemId = _existing(id);
    _problemSerial++;
    _refusal = null;
    notifyListeners();
  }

  // ---- edits ----

  /// Adds a new block after the selected one, or inside a selected container.
  void addFromPalette(String type) {
    final spec = specs[type];
    if (spec == null || !palette.contains(type)) return;
    final node = _create(spec, _newIds().next());
    _change((program) => _edits.insert(program, node, addTarget(program, specs, _selectedId)), select: node.id);
  }

  /// Moves several blocks as one undo step. Each place is meant for the
  /// program after the moves before it. One refused move cancels them all.
  void applyMoves(List<({String nodeId, BodyTarget to})> moves) => _change((program) {
    EditResult result = Edited(program);
    for (final (:nodeId, :to) in moves) {
      if (result is! Edited) break;
      result = _edits.move(result.program, nodeId, to);
    }
    return result;
  });

  void moveSelectedUp() => _moveSelected(stepUp);

  void moveSelectedDown() => _moveSelected(stepDown);

  void duplicateSelected() {
    final id = _selectedId;
    if (!canDuplicate || id == null) return;
    // The copy is the first block to receive a new id.
    final copyId = _newIds().next();
    _change((program) => _edits.duplicate(program, id, _newIds()), select: copyId);
  }

  void deleteSelected() {
    if (_selectedId case final id?) delete(id);
  }

  void delete(String nodeId) {
    if (canDelete) _change((program) => _edits.remove(program, nodeId));
  }

  void setField(String nodeId, String name, Object value) => _change((program) {
    final node = program.find(nodeId);
    if (node == null) return const Refused(EditRefusal.notFound);
    final field = specs[node.type]?.fields.where((field) => field.name == name).firstOrNull;
    if (field == null || !allowedValues(node.type, field).contains(value)) return const Refused(EditRefusal.badValue);
    return _edits.setField(program, nodeId, name, value);
  });

  /// Changes a setting to the next value the level offers.
  void cycleChoice(String nodeId, String name) {
    final node = program.find(nodeId);
    final field = specs[node?.type ?? '']?.fields.where((field) => field.name == name).firstOrNull;
    if (node == null || field == null) return;
    final values = allowedValues(node.type, field);
    if (values.length < 2) return;
    setField(nodeId, name, values[(values.indexOf(node.fields[name] ?? '') + 1) % values.length]);
  }

  /// Puts a copy of [condition] in a slot and replaces the old one.
  void setCondition(String nodeId, String inputName, Node condition) {
    final node = condition.copyWith(id: _newIds().next());
    _change((program) => _edits.insert(program, node, InputTarget(nodeId, inputName)));
  }

  void undo() {
    if (canUndo) _show(_history.undo);
  }

  void redo() {
    if (canRedo) _show(_history.redo);
  }

  /// Brings back the level's own program. Undo can reverse it.
  void startOver() {
    if (!isLocked) _show(() => _history.push(starter));
  }

  // ---- what the level offers ----

  /// The values of a setting that the level offers, in their usual order.
  List<Object> allowedValues(String type, FieldSpec field) {
    final all = switch (field) {
      IntField(:final min, :final max) => [for (var value = min; value <= max; value++) value],
      ChoiceField(:final options) => options,
    };
    final offered = allowed.choices[type]?[field.name];
    return offered == null ? all : [...all.where(offered.contains)];
  }

  /// The setting of [node] that one tap changes, such as the direction of a
  /// turn. Null when the level offers one value or none.
  String? choiceOf(Node node) => specs[node.type]?.fields
      .whereType<ChoiceField>()
      .where((field) => allowedValues(node.type, field).length > 1)
      .firstOrNull
      ?.name;

  /// Every condition that fits a slot, one for each choice the level offers.
  List<Node> conditionsFor(String nodeId, String inputName) {
    final slots = specs[program.find(nodeId)?.type ?? '']?.inputs ?? const <InputSpec>[];
    final slot = slots.where((slot) => slot.name == inputName).firstOrNull;
    if (slot == null) return const [];
    return [
      for (final spec in allowed.types.map((type) => specs[type]).nonNulls)
        if (spec.kind == BlockKind.value && spec.gives == slot.accepts) ..._variants(spec),
    ];
  }

  Iterable<Node> _variants(BlockSpec spec) {
    var variants = [_create(spec, '')];
    for (final field in spec.fields.whereType<ChoiceField>()) {
      variants = [
        for (final node in variants)
          for (final value in allowedValues(spec.type, field))
            node.copyWith(fields: {...node.fields, field.name: value}),
      ];
    }
    return variants;
  }

  // ---- shared parts ----

  Node _create(BlockSpec spec, String id) {
    Object firstValue(FieldSpec field) {
      final values = allowedValues(spec.type, field);
      return values.contains(field.defaultValue) ? field.defaultValue : values.firstOrNull ?? field.defaultValue;
    }

    return spec.create(id, fields: {for (final field in spec.fields) field.name: firstValue(field)});
  }

  /// A deleted starter id must stay unused, because a hint may point to it.
  IdSource _newIds() => IdSource.after(program, reserved: starter.allNodes.map((node) => node.id));

  String? _existing(String? id) => id == null || program.find(id) == null ? null : id;

  Target? _step(Target? Function(Program program, SpecRegistry specs, String nodeId) find) =>
      _selectedId == null ? null : find(program, specs, _selectedId!);

  void _moveSelected(Target? Function(Program program, SpecRegistry specs, String nodeId) find) {
    final target = _step(find);
    if (target != null) _change((program) => _edits.move(program, _selectedId!, target));
  }

  /// The only way to change the program. Selects [select] if it worked.
  void _change(EditResult Function(Program program) edit, {String? select}) {
    if (isLocked) return;
    switch (edit(program)) {
      case Edited(program: final changed):
        _show(() {
          _history.push(changed);
          _selectedId = select ?? _selectedId;
        });
      case Refused(:final reason):
        _refusal = reason;
        notifyListeners();
    }
  }

  void _show(VoidCallback change) {
    change();
    _refusal = null;
    _problemId = null;
    _selectedId = _existing(_selectedId);
    notifyListeners();
  }
}
