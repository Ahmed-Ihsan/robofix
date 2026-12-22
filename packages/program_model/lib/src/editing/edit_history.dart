import '../tree/program.dart';

/// Undo and redo. Programs never change, so the history is a list of them.
final class EditHistory {
  EditHistory(Program initial) : _programs = [initial];

  static const _mostSteps = 100;

  final List<Program> _programs;
  int _position = 0;

  Program get current => _programs[_position];
  bool get canUndo => _position > 0;
  bool get canRedo => _position < _programs.length - 1;

  void push(Program program) {
    if (program == current) return;
    _programs
      ..removeRange(_position + 1, _programs.length)
      ..add(program);
    if (_programs.length > _mostSteps + 1) _programs.removeAt(0);
    _position = _programs.length - 1;
  }

  void undo() {
    if (canUndo) _position--;
  }

  void redo() {
    if (canRedo) _position++;
  }
}
