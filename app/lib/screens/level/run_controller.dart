import 'dart:async';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:execution_engine/execution_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robot_world/robot_world.dart';

import '../../progress/bolt_speed.dart';

enum RunState { editing, running, paused, solved, failed }

/// Runs the program of a level, and keeps the editor and the workshop in step.
class RunController extends ChangeNotifier {
  RunController({
    required this.level,
    required this.editor,
    required this.workshop,
    this.speed = BoltSpeed.normal,
    Map<String, BlockExecutor>? executors,
  }) : _executors = executors ?? mvpLibrary.executors {
    _checkedProgram = editor.program;
    editor.addListener(_followEdits);
    _showStart(0);
  }

  /// Long enough to read that a room works, at every speed.
  static const _roomMessageTime = Duration(milliseconds: 1500);

  final Level level;
  final EditorController editor;
  final WorkshopController workshop;
  final Map<String, BlockExecutor> _executors;

  /// Used from the next step on.
  BoltSpeed speed;

  RunState _state = RunState.editing;
  int _room = 0;
  int? _passedRoom;
  ProgramIssue? _issue;
  LevelFailure? _failure;
  LevelRunner? _runner;
  late Program _checkedProgram;

  /// Grows whenever a run starts or stops. Work that waited for an animation
  /// goes on only if this is still the same.
  int _run = 0;
  int _issueSerial = 0;
  bool _isStepping = false;

  RunState get state => _state;

  /// The room that is shown, counting from 0.
  int get room => _room;

  /// The room that has just been finished, until the next one opens.
  int? get passedRoom => _passedRoom;

  /// Why the program did not start. The next edit clears it.
  ProgramIssue? get issue => _issue;

  /// Grows with each refused start, because the same issue can come again.
  int get issueSerial => _issueSerial;
  LevelFailure? get failure => _failure;

  // ---- buttons ----

  void run() {
    if (_state == RunState.editing && !_start()) return;
    if (_state != RunState.paused) return;
    _state = RunState.running;
    notifyListeners();
    unawaited(_goOn());
  }

  /// One step. During a run it only pauses after the present move.
  void step() {
    switch (_state) {
      case RunState.editing:
        if (_start()) unawaited(_goOn());
      case RunState.paused:
        unawaited(_goOn());
      case RunState.running:
        _state = RunState.paused;
        // Showing the same scene ends the wait after a finished room.
        if (_passedRoom != null) workshop.show(workshop.scene!);
        notifyListeners();
      case RunState.solved || RunState.failed:
        return;
    }
  }

  /// Back to editing. The program stays as it is, and a block with a problem
  /// stays marked until the next edit or run.
  void reset() {
    if (_state == RunState.editing) return;
    _stopWaiting();
    _state = RunState.editing;
    _passedRoom = null;
    _failure = null;
    _runner = null;
    _showStart(0);
    editor.unlock();
    notifyListeners();
  }

  void previewRoom(int room) {
    if (_state != RunState.editing || room < 0 || room >= level.rooms.length) return;
    _showStart(room);
    notifyListeners();
  }

  /// The player cannot see the app any more.
  void interrupt() {
    if (_state == RunState.running || _state == RunState.paused) reset();
  }

  @override
  void dispose() {
    _stopWaiting();
    editor.removeListener(_followEdits);
    super.dispose();
  }

  // ---- a run ----

  /// Checks the program and gets everything ready, paused before the first
  /// step. Returns false if the program cannot start.
  bool _start() {
    final issue = validateProgram(editor.program, editor.specs, allowed: editor.allowed).firstOrNull;
    if (issue != null) {
      _issue = issue;
      _issueSerial++;
      _checkedProgram = editor.program;
      editor.showProblem(issue.nodeId);
      notifyListeners();
      return false;
    }
    _stopWaiting();
    _issue = null;
    _runner = LevelRunner(level: level, program: editor.program, executors: _executors);
    _showStart(0);
    editor.lock();
    _state = RunState.paused;
    notifyListeners();
    return true;
  }

  /// Does one step, and more while the run is not paused.
  Future<void> _goOn() async {
    if (_isStepping) return;
    _isStepping = true;
    final run = _run;
    do {
      await _showStep(_runner!.step(), () => run != _run);
      if (run != _run) return;
    } while (_state == RunState.running);
    _isStepping = false;
  }

  Future<void> _showStep(List<LevelEvent> events, bool Function() isOld) async {
    final world = _runner!.world;
    final engineEvents = events.whereType<EngineEvent>().map((event) => event.event);
    final active = engineEvents.map(_blockOf).nonNulls.firstOrNull;
    if (active != null) editor.showActive(active);

    if (engineEvents.any((event) => event is WorldChanged)) {
      await workshop.moveTo(WorkshopScene.of(world), speed.command);
    } else if (active != null) {
      final isBump = engineEvents.any((event) => event is ProgramFailed && event.reason == RobotFailure.bumped);
      await (isBump ? workshop.bump(speed.command) : workshop.wait(speed.highlight));
    }
    if (isOld()) return;

    switch (events.last) {
      case EngineEvent():
        break;
      case RoomPassed(:final room):
        editor.showActive(null);
        _passedRoom = room;
        notifyListeners();
        // When stepping, the message stays until the next step.
        if (_state == RunState.running) await workshop.wait(_roomMessageTime);
      case RoomOpened(:final room):
        _passedRoom = null;
        _showStart(room);
        notifyListeners();
      case LevelSolved():
        editor.showActive(null);
        _state = RunState.solved;
        notifyListeners();
      case LevelFailed(:final failure):
        final hasProblemTile = engineEvents.any((event) => event is ProgramFailed && _isAboutATile(event.reason));
        if (hasProblemTile) workshop.show(WorkshopScene.of(world, problem: world.position));
        editor
          ..showActive(null)
          ..showProblem(failure.nodeId);
        _failure = failure;
        _state = RunState.failed;
        notifyListeners();
    }
  }

  String? _blockOf(ExecutionEvent event) => switch (event) {
    BlockStarted(:final nodeId) || ConditionChecked(:final nodeId) || WorldChanged(:final nodeId) => nodeId,
    ProgramFinished() || ProgramFailed() => null,
  };

  bool _isAboutATile(String reason) => reason == RobotFailure.bumped || reason == RobotFailure.nothingToRepair;

  // ---- shared parts ----

  void _showStart(int room) {
    _room = room;
    workshop.show(WorkshopScene.of(RobotWorld(level.rooms[room])));
  }

  void _stopWaiting() {
    _run++;
    _isStepping = false;
  }

  void _followEdits() {
    if (_issue == null || identical(editor.program, _checkedProgram)) return;
    _issue = null;
    notifyListeners();
  }
}
