import 'package:program_model/program_model.dart';

import 'events/execution_event.dart';
import 'frames/block_executor.dart';
import 'frames/frame.dart';
import 'frames/outcome.dart';
import 'values/value.dart';
import 'world_port/world_port.dart';

enum ExecutionStatus { ready, running, finished, failed }

/// One run of a program in one world.
///
/// Nested blocks live on a list of our own instead of nested Dart calls, so a
/// run can pause at any block and can never overflow the stack.
final class Execution {
  Execution(Program program, {required this._executors, required this._world, this._resumeLimit = 2000})
    : _stack = [_BodyEntry(program.body)];

  final Map<String, BlockExecutor> _executors;
  final WorldPort _world;
  final int _resumeLimit;
  final List<_StackEntry> _stack;

  ExecutionStatus _status = ExecutionStatus.ready;
  int _resumeCount = 0;

  /// The visible thing found while looking ahead, for the next step.
  _Visible? _pending;

  ExecutionStatus get status => _status;

  /// How many times blocks were resumed. This is what the limit counts.
  int get resumeCount => _resumeCount;

  bool get _isOver => _status == ExecutionStatus.finished || _status == ExecutionStatus.failed;

  /// Runs one visible step: starting a block, or checking a condition again.
  /// After the program has ended, returns nothing.
  List<ExecutionEvent> step() {
    if (_isOver) return const [];
    _status = ExecutionStatus.running;
    final events = <ExecutionEvent>[];
    String? startedId;
    var next = _pending ?? _advance();
    _pending = null;

    while (true) {
      switch (next) {
        case _Start(:final node):
          if (startedId != null) {
            _pending = next;
            return events;
          }
          startedId = node.id;
          _enter(node);
          events.add(BlockStarted(node.id));
          next = _advance();
          continue;
        // An empty block has nothing to show. What comes next belongs to
        // another block, and gets a step of its own.
        case _Act(:final node) || _Check(:final node) when startedId != null && startedId != node.id:
          _pending = next;
          return events;
        case _Act(:final node, :final command):
          final failure = _perform(command);
          if (failure != null) return events..add(_fail(failure, node.id));
          events.add(WorldChanged(node.id, command));
        case _Check(:final node, :final condition):
          _stack.add(_BlockEntry(Frame(condition), isValue: true));
          final checked = _advance();
          if (checked is! _Checked) {
            next = checked;
            continue;
          }
          events.add(ConditionChecked(node.id, result: checked.answer.isTrue));
        case _Checked():
          throw StateError('An answer arrived without a question');
        case _Failure(:final reason, :final nodeId):
          return events..add(_fail(reason, nodeId));
        case _End():
          _status = ExecutionStatus.finished;
          return events..add(const ProgramFinished());
      }

      // Look ahead, so the last visible step also ends the program.
      next = _advance();
      if (next is! _End && next is! _Failure) {
        _pending = next;
        return events;
      }
    }
  }

  void _enter(Node node) {
    (_stack.last as _BodyEntry).position++;
    _stack.add(_BlockEntry(Frame(node), isValue: false));
  }

  /// Does hidden work until there is something visible.
  _Visible _advance() {
    while (_stack.isNotEmpty) {
      final visible = switch (_stack.last) {
        final _BodyEntry entry => _advanceBody(entry),
        final _BlockEntry entry => _advanceBlock(entry),
      };
      if (visible != null) return visible;
    }
    return const _End();
  }

  _Visible? _advanceBody(_BodyEntry entry) {
    if (entry.position < entry.nodes.length) return _Start(entry.nodes[entry.position]);
    _stack.removeLast();
    return null;
  }

  _Visible? _advanceBlock(_BlockEntry entry) {
    final frame = entry.frame;
    final node = frame.node;
    _resumeCount++;
    if (_resumeCount > _resumeLimit) return _Failure(EngineFailure.tooManySteps, node.id);
    try {
      switch (_executors[node.type]!.resume(frame)) {
        case Perform() || RunBody() when entry.isValue:
          throw StateError('A condition can only ask and answer');
        case Perform(:final command):
          return _Act(node, command);
        case Ask(:final question):
          frame.received = _world.query(question);
        case Evaluate(:final inputName):
          final condition = node.inputs[inputName]!;
          if (!entry.isValue) return _Check(node, condition);
          _stack.add(_BlockEntry(Frame(condition), isValue: true));
        case RunBody(:final bodyName):
          _stack.add(_BodyEntry(node.bodies[bodyName] ?? const []));
        case Done(:final value):
          _stack.removeLast();
          if (entry.isValue) return _deliver(value);
      }
      return null;
    } catch (_) {
      // A mistake in one block must never crash the game.
      return _Failure(EngineFailure.internalError, node.id);
    }
  }

  /// Hands an answer to the block that asked for it.
  _Visible? _deliver(Value? value) {
    final asker = _stack.last as _BlockEntry;
    asker.frame.received = value;
    return asker.isValue ? null : _Checked(value);
  }

  String? _perform(WorldCommand command) {
    try {
      return switch (_world.perform(command)) {
        CommandOk() => null,
        CommandFailed(:final reason) => reason,
      };
    } catch (_) {
      return EngineFailure.internalError;
    }
  }

  ProgramFailed _fail(String reason, String nodeId) {
    _status = ExecutionStatus.failed;
    return ProgramFailed(reason, nodeId);
  }
}

sealed class _StackEntry {}

class _BodyEntry extends _StackEntry {
  _BodyEntry(this.nodes);

  final List<Node> nodes;
  int position = 0;
}

class _BlockEntry extends _StackEntry {
  _BlockEntry(this.frame, {required this.isValue});

  final Frame frame;

  /// Whether another block waits for this one's answer.
  final bool isValue;
}

/// What hidden work can lead to.
sealed class _Visible {
  const _Visible();
}

class _Start extends _Visible {
  const _Start(this.node);

  final Node node;
}

class _Act extends _Visible {
  const _Act(this.node, this.command);

  final Node node;
  final WorldCommand command;
}

class _Check extends _Visible {
  const _Check(this.node, this.condition);

  final Node node;
  final Node condition;
}

class _Checked extends _Visible {
  const _Checked(this.answer);

  final Value? answer;
}

class _Failure extends _Visible {
  const _Failure(this.reason, this.nodeId);

  final String reason;
  final String nodeId;
}

class _End extends _Visible {
  const _End();
}
