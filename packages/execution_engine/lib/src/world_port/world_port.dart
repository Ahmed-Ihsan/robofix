import '../values/value.dart';

/// An action in the world. Each world defines its own.
abstract class WorldCommand {
  const WorldCommand();
}

/// A question about the world. Each world defines its own.
abstract class WorldQuery {
  const WorldQuery();
}

sealed class CommandResult {
  const CommandResult();
}

final class CommandOk extends CommandResult {
  const CommandOk();
}

final class CommandFailed extends CommandResult {
  const CommandFailed(this.reason);

  final String reason;
}

/// The only thing the engine knows about the world it runs in.
abstract interface class WorldPort {
  /// May change the world.
  CommandResult perform(WorldCommand command);

  /// Never changes the world.
  Value query(WorldQuery question);
}
