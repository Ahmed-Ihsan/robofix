import '../values/value.dart';
import '../world_port/world_port.dart';

/// What a block wants next.
sealed class Outcome {
  const Outcome();
}

/// Act in the world.
final class Perform extends Outcome {
  const Perform(this.command);

  final WorldCommand command;
}

/// Ask the world. The answer arrives in `frame.received`.
final class Ask extends Outcome {
  const Ask(this.question);

  final WorldQuery question;
}

/// Work out a plugged-in value. The answer arrives in `frame.received`.
final class Evaluate extends Outcome {
  const Evaluate(this.inputName);

  final String inputName;
}

/// Run nested blocks.
final class RunBody extends Outcome {
  const RunBody(this.bodyName);

  final String bodyName;
}

/// The block has finished. Value blocks give their [value].
final class Done extends Outcome {
  const Done([this.value]);

  final Value? value;
}
