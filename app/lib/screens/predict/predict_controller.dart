import 'dart:async';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/foundation.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:robot_world/robot_world.dart';

import '../../progress/bolt_speed.dart';
import '../level/run_controller.dart';

enum PredictState { choosing, playing, right, wrong, complete }

/// A level where the player reads a program and says where Bolt will stop.
class PredictController extends ChangeNotifier {
  PredictController({required this.level, required this.workshop, required this.speed})
    : _session = PredictSession(level) {
    _openRound();
  }

  /// Long enough to read the message before Bolt moves again.
  static const _beforeReplay = Duration(milliseconds: 1500);

  final Level level;
  final WorkshopController workshop;
  final BoltSpeed speed;
  final PredictSession _session;

  late PredictRound _current;
  late EditorController _editor;
  late RunController _run;
  late int _round;
  PredictState _state = PredictState.choosing;

  PredictState get state => _state;

  /// The round that is shown, from 1 to [total].
  int get round => _round;
  int get total => _session.total;

  /// The program of this round. Nobody can change it.
  EditorController get editor => _editor;
  Tile? get picked => workshop.picked;

  /// Every round has been answered correctly.
  bool get isSolved => _session.isComplete;

  void pick(Tile tile) {
    if (_state != PredictState.choosing) return;
    workshop.pick(tile);
    notifyListeners();
  }

  /// Runs the program. The round is answered when Bolt stops.
  void check() {
    if (_state != PredictState.choosing || picked == null) return;
    _state = PredictState.playing;
    notifyListeners();
    _run.run();
  }

  /// To the next round, or to the end.
  void goOn() {
    if (_state != PredictState.right && _state != PredictState.wrong) return;
    if (_session.isComplete) {
      _state = PredictState.complete;
    } else {
      _closeRound();
      _openRound();
    }
    notifyListeners();
  }

  /// The player cannot see the app any more. A path that was not seen to its
  /// end does not count.
  void interrupt() {
    if (_run.state == RunState.editing) return;
    if (_state == PredictState.playing) _state = PredictState.choosing;
    _run.reset();
    notifyListeners();
  }

  /// Shows Bolt somewhere on its path, until the answer is checked.
  void showHint() {
    if (_state != PredictState.choosing) return;
    final RobotPose(:tile, :facing) = _current.hintAt;
    workshop.show(WorkshopScene(map: level.rooms.single, bolt: tile, facing: facing));
  }

  @override
  void dispose() {
    _closeRound();
    super.dispose();
  }

  void _openRound() {
    _current = _session.current;
    _round = _session.number;
    _state = PredictState.choosing;
    workshop.pick(null);
    _editor = EditorController.readOnly(specs: mvpLibrary.specs, program: _current.program);
    _run = RunController(level: level, editor: _editor, workshop: workshop, speed: speed)..addListener(_followRun);
  }

  void _closeRound() {
    _run
      ..removeListener(_followRun)
      ..dispose();
    _editor.dispose();
  }

  void _followRun() {
    final isOver = _run.state == RunState.solved || _run.state == RunState.failed;
    if (!isOver || _state != PredictState.playing) return;
    final answer = picked!;
    if (_session.answer(answer)) {
      _state = PredictState.right;
    } else {
      _state = PredictState.wrong;
      workshop.pick(answer, isWrong: true);
      unawaited(_showPathAgain(_run));
    }
    notifyListeners();
  }

  Future<void> _showPathAgain(RunController run) async {
    await workshop.wait(_beforeReplay);
    if (run != _run || _state != PredictState.wrong || run.state == RunState.editing) return;
    run
      ..reset()
      ..run();
  }
}
