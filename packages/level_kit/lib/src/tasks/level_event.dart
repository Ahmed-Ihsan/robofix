import 'package:execution_engine/execution_engine.dart';

import '../goals/level_failure.dart';

/// Something that happened while playing a level. Rooms count from 0.
sealed class LevelEvent {
  const LevelEvent();
}

final class EngineEvent extends LevelEvent {
  const EngineEvent(this.event);

  final ExecutionEvent event;
}

final class RoomPassed extends LevelEvent {
  const RoomPassed(this.room);

  final int room;
}

final class RoomOpened extends LevelEvent {
  const RoomOpened(this.room);

  final int room;
}

final class LevelSolved extends LevelEvent {
  const LevelSolved();
}

final class LevelFailed extends LevelEvent {
  const LevelFailed(this.failure);

  final LevelFailure failure;
}
