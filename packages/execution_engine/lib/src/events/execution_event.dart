import '../world_port/world_port.dart';

/// Something that happened during a step.
sealed class ExecutionEvent {
  const ExecutionEvent();
}

final class BlockStarted extends ExecutionEvent {
  const BlockStarted(this.nodeId);

  final String nodeId;
}

final class ConditionChecked extends ExecutionEvent {
  const ConditionChecked(this.nodeId, {required this.result});

  /// The block that asked, not the condition inside it.
  final String nodeId;
  final bool result;
}

final class WorldChanged extends ExecutionEvent {
  const WorldChanged(this.nodeId, this.command);

  final String nodeId;
  final WorldCommand command;
}

final class ProgramFinished extends ExecutionEvent {
  const ProgramFinished();
}

final class ProgramFailed extends ExecutionEvent {
  const ProgramFailed(this.reason, this.nodeId);

  /// One of [EngineFailure], or a reason given by the world.
  final String reason;
  final String nodeId;
}

abstract final class EngineFailure {
  static const tooManySteps = 'too_many_steps';
  static const internalError = 'internal_error';
}
