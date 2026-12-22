import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';

import '../format/level.dart';
import '../goals/level_failure.dart';
import 'level_event.dart';

/// Plays one program through every room of a level. Each room starts fresh,
/// and the first room that fails ends the level.
final class LevelRunner {
  LevelRunner({required this._level, required this._program, required this._executors, this._resumeLimit = 2000}) {
    _openRoom(0);
  }

  final Level _level;
  final Program _program;
  final Map<String, BlockExecutor> _executors;
  final int _resumeLimit;

  late int _roomIndex;
  late RobotWorld _world;
  late Execution _execution;
  bool _roomIsDone = false;
  bool _isOver = false;

  int get roomIndex => _roomIndex;

  /// The world of the current room.
  RobotWorld get world => _world;

  bool get isOver => _isOver;

  /// Runs one visible step. After a room is finished, the next step only opens
  /// the next room. After the level has ended, returns nothing.
  List<LevelEvent> step() {
    if (_isOver) return const [];
    if (_roomIsDone) {
      _openRoom(_roomIndex + 1);
      return [RoomOpened(_roomIndex)];
    }
    final events = _execution.step();
    return [
      for (final event in events) EngineEvent(event),
      ...switch (events.last) {
        ProgramFinished() => _finishRoom(),
        final ProgramFailed event => _fail(failureDuringRun(event, _roomIndex)),
        _ => const [],
      },
    ];
  }

  List<LevelEvent> _finishRoom() {
    final failure = unreachedGoal(_level.goals, _world, _roomIndex);
    if (failure != null) return _fail(failure);
    _roomIsDone = true;
    _isOver = _roomIndex == _level.rooms.length - 1;
    return [RoomPassed(_roomIndex), if (_isOver) const LevelSolved()];
  }

  List<LevelEvent> _fail(LevelFailure failure) {
    _isOver = true;
    return [LevelFailed(failure)];
  }

  void _openRoom(int index) {
    _roomIndex = index;
    _roomIsDone = false;
    _world = RobotWorld(_level.rooms[index]);
    _execution = Execution(_program, executors: _executors, world: _world, resumeLimit: _resumeLimit);
  }
}
