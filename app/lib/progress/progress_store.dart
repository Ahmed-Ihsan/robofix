import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:program_model/program_model.dart';

import 'progress.dart';
import 'progress_repository.dart';

/// The player's progress while the app runs. Saves every change by itself.
class ProgressStore extends ChangeNotifier {
  ProgressStore({required this._repository, required this._progress, required List<String> levelIds})
    : _levelIds = List.unmodifiable(levelIds);

  static const _delay = Duration(milliseconds: 500);

  final ProgressRepository _repository;
  final List<String> _levelIds;

  Progress _progress;
  bool _isUnsaved = false;
  bool _isDisposed = false;
  Timer? _nextSave;
  Future<void>? _saving;

  Progress get progress => _progress;
  Settings get settings => _progress.settings;
  LevelProgress level(String id) => _progress.level(id);

  /// The first level is open, each one after a level that is done or skipped,
  /// and each one that was done before.
  bool isUnlocked(String id) {
    final index = _levelIds.indexOf(id);
    if (index <= 0) return index == 0;
    final before = level(_levelIds[index - 1]);
    return before.isDone || before.isSkipped || level(id).isDone;
  }

  /// The level to play now: the first that is neither done nor skipped, or the
  /// first skipped one when only those are left. Null when all are done.
  String? get presentLevel =>
      _levelIds.where((id) => !level(id).isDone && !level(id).isSkipped).firstOrNull ??
      _levelIds.where((id) => !level(id).isDone).firstOrNull;

  bool get isNewPlayer => _levelIds.every((id) => !level(id).isDone && !level(id).isSkipped);
  bool get isWorldDone => _levelIds.every((id) => level(id).isDone);

  void solve(String id, {required bool isTidy}) => _changeLevel(id, level(id).solved(isTidy: isTidy), saveNow: true);

  void skip(String id) => _changeLevel(id, level(id).skipped(), saveNow: true);

  void setHints(String id, int shown) {
    if (shown > level(id).hintsShown) _changeLevel(id, level(id).withHints(shown));
  }

  /// Null when there is nothing unfinished.
  void setDraft(String id, Program? program) {
    if (program == null && level(id).draft == null) return;
    _changeLevel(id, level(id).withDraft(program == null ? null : programToJson(program)));
  }

  void changeSettings(Settings settings) => _change(_progress.withSettings(settings));

  /// Forgets every level. The settings stay.
  Future<void> erase() async {
    _change(Progress(settings: settings), saveNow: true);
    await flush();
    try {
      await _repository.forgetDamaged();
    } on Object {
      // The copy is only a leftover. Nothing reads it.
    }
  }

  /// Saves now, and waits until everything is saved or saving has failed.
  Future<void> flush() {
    _nextSave?.cancel();
    _nextSave = null;
    if (_saving case final saving?) return saving;
    if (!_isUnsaved) return Future.value();
    return _saving = _saveAll();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _nextSave?.cancel();
    super.dispose();
  }

  void _changeLevel(String id, LevelProgress level, {bool saveNow = false}) =>
      _change(_progress.withLevel(id, level), saveNow: saveNow);

  void _change(Progress progress, {bool saveNow = false}) {
    if (_isDisposed) return;
    _progress = progress;
    _isUnsaved = true;
    if (saveNow) {
      unawaited(flush());
    } else {
      // Not restarted by later changes, so steady editing is saved too.
      _nextSave ??= Timer(_delay, () => unawaited(flush()));
    }
    notifyListeners();
  }

  /// One save at a time. Changes during a save are saved after it.
  Future<void> _saveAll() async {
    while (_isUnsaved) {
      _isUnsaved = false;
      try {
        await Future.sync(() => _repository.save(_progress));
      } on Object {
        // The next change tries again.
        _isUnsaved = true;
        break;
      }
    }
    _saving = null;
  }
}
