import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';

import '../hints/hint_tracker.dart';
import '../hints/hint_visual.dart';
import 'json_parts.dart';
import 'level.dart';

const _currentVersion = 1;

/// A starter may be empty, and may leave conditions for the player to fill.
const _starterMayHave = {IssueKind.emptyProgram, IssueKind.emptyCondition};

/// An example may leave out what the player should work out, such as a number.
const _exampleMayHave = {IssueKind.emptyCondition, IssueKind.badField};

const _goals = {'all_repaired': Goal.allRepaired, 'at_dock': Goal.atDock};

/// A level file that cannot be used.
final class LevelFormatException implements Exception {
  const LevelFormatException(this.levelId, this.message);

  final String levelId;
  final String message;

  @override
  String toString() => 'Level $levelId: $message';
}

/// Reads and checks one level file. Throws [LevelFormatException].
Level levelFromJson(Map<String, Object?> json, SpecRegistry specs) {
  final id = json['id'];
  try {
    return _LevelReader(JsonParts(json), specs).read();
  } on FormatException catch (error) {
    throw LevelFormatException(id is String ? id : 'without an id', error.message);
  }
}

class _LevelReader {
  _LevelReader(this.parts, this.specs);

  final JsonParts parts;
  final SpecRegistry specs;

  Level read() {
    final version = parts.number('schemaVersion');
    if (version != _currentVersion) throw FormatException('unknown version $version');
    final rooms = _nonEmpty(parts.list('rooms'), 'rooms').map(_readRoom).toList();
    final task = _named(TaskType.values, parts.text('task'), 'task');
    return task == TaskType.predict ? _readPredict(rooms) : _readBuild(task, rooms);
  }

  Level _readBuild(TaskType task, List<RoomMap> rooms) {
    final starter = parts.has('starter') ? _readProgram(parts, 'starter', mayHave: _starterMayHave) : const Program();
    return Level(
      id: parts.text('id'),
      task: task,
      concept: parts.text('concept'),
      textKey: parts.text('textKey'),
      rooms: List.unmodifiable(rooms),
      goals: List.unmodifiable(_readGoals(rooms)),
      palette: List.unmodifiable(parts.list('palette').map(_readPaletteEntry)),
      maxBlocks: _readBlockCount('maxBlocks'),
      tidyBlocks: _readBlockCount('tidyBlocks'),
      starter: starter,
      solution: _readProgram(parts, 'solution'),
      hints: _readHints(starter),
    );
  }

  Level _readPredict(List<RoomMap> rooms) => Level(
    id: parts.text('id'),
    task: TaskType.predict,
    concept: parts.text('concept'),
    textKey: parts.text('textKey'),
    rooms: List.unmodifiable(rooms),
    rounds: List.unmodifiable(_nonEmpty(parts.list('rounds'), 'rounds').map((json) => _readRound(json, rooms.first))),
    hints: _readHints(const Program()),
  );

  RoomMap _readRoom(Object? json) {
    final room = JsonParts.of(json, 'a room');
    final rows = room.list('map');
    if (rows.any((row) => row is! String)) throw const FormatException('every map row must be text');
    return RoomMap.parse(rows.cast<String>(), _named(Facing.values, room.text('facing'), 'facing'));
  }

  List<Goal> _readGoals(List<RoomMap> rooms) {
    final named = {
      for (final name in _nonEmpty(parts.list('goals'), 'goals'))
        _goals[name] ?? (throw FormatException('unknown goal: $name')),
    };
    // The order decides which message the player sees first.
    final goals = Goal.values.where(named.contains).toList();
    if (goals.contains(Goal.atDock) && rooms.any((room) => room.dock == null)) {
      throw const FormatException('the goal is a dock, but a room has none');
    }
    return goals;
  }

  int? _readBlockCount(String key) {
    final count = parts.optionalNumber(key);
    if (count != null && count < 1) throw FormatException('"$key" must be at least 1');
    return count;
  }

  PaletteEntry _readPaletteEntry(Object? json) {
    if (json is String) return PaletteEntry(_knownSpec(json).type);
    final entry = JsonParts.of(json, 'a palette entry');
    final spec = _knownSpec(entry.text('type'));
    final allow = entry.object('allow');
    return PaletteEntry(
      spec.type,
      allow: Map.unmodifiable({for (final name in allow.json.keys) name: _readChoices(spec, name, allow.list(name))}),
    );
  }

  List<Object> _readChoices(BlockSpec spec, String name, List<Object?> values) {
    final field = spec.fields.where((field) => field.name == name).firstOrNull;
    if (field == null) throw FormatException('${spec.type} has no setting called $name');
    return List.unmodifiable([
      for (final value in _nonEmpty(values, name))
        if (value != null && field.accepts(value))
          value
        else
          throw FormatException('${spec.type} does not accept $name $value'),
    ]);
  }

  Program _readProgram(JsonParts parent, String key, {Set<IssueKind> mayHave = const {}}) {
    final program = programFromJson(parent.object(key).json);
    final problem = validateProgram(program, specs).where((issue) => !mayHave.contains(issue.kind)).firstOrNull;
    if (problem != null) {
      throw FormatException('"$key" has the problem ${problem.kind.name} in block ${problem.nodeId}');
    }
    return program;
  }

  PredictRound _readRound(Object? json, RoomMap room) {
    final round = JsonParts.of(json, 'a round');
    final hintAt = round.object('hintAt');
    return PredictRound(
      program: _readProgram(round, 'program'),
      answer: _readTile(round.list('answer'), room),
      hintAt: RobotPose(_readTile(hintAt.list('tile'), room), _named(Facing.values, hintAt.text('facing'), 'facing')),
    );
  }

  Tile _readTile(List<Object?> json, RoomMap room) {
    if (json case [final int x, final int y] when !room.isWall((x: x, y: y))) return (x: x, y: y);
    throw FormatException('$json is not a floor tile, written as [column, row]');
  }

  List<HintVisual?> _readHints(Program starter) {
    final hints = parts.list('hints');
    if (hints.length != HintTracker.total) throw FormatException('needs ${HintTracker.total} hints');
    return List.unmodifiable([
      for (final hint in hints.map((hint) => JsonParts.of(hint, 'a hint')))
        hint.has('show') ? _readVisual(hint.object('show'), starter) : null,
    ]);
  }

  HintVisual _readVisual(JsonParts show, Program starter) => switch (show.text('kind')) {
    'example' => ExampleHint(_readProgram(show, 'program', mayHave: _exampleMayHave)),
    'highlight' => HighlightHint(_blockIn(starter, show.text('node'))),
    'place' => PlaceHint(
      List.unmodifiable([
        for (final move in show.list('moves').map((move) => JsonParts.of(move, 'a move')))
          (nodeId: _blockIn(starter, move.text('node')), to: _readPlace(move, starter)),
      ]),
    ),
    'robot_at' => const RobotAtHint(),
    final kind => throw FormatException('unknown kind of hint: $kind'),
  };

  BodyTarget _readPlace(JsonParts move, Program starter) {
    final parentId = _blockIn(starter, move.text('parent'));
    final body = move.text('body');
    if (!starter.find(parentId)!.bodies.containsKey(body)) {
      throw FormatException('block $parentId has no body called $body');
    }
    return BodyTarget(parentId, body, move.number('index'));
  }

  String _blockIn(Program starter, String nodeId) =>
      starter.find(nodeId) != null ? nodeId : throw FormatException('a hint needs block $nodeId, which is not there');

  BlockSpec _knownSpec(String type) => specs[type] ?? (throw FormatException('unknown block: $type'));

  static List<Object?> _nonEmpty(List<Object?> list, String name) =>
      list.isNotEmpty ? list : throw FormatException('"$name" is empty');

  static T _named<T extends Enum>(List<T> values, String name, String what) =>
      values.asNameMap()[name] ?? (throw FormatException('unknown $what: $name'));
}
