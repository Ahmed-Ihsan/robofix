import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';

class Go extends WorldCommand {
  const Go();
}

class Fix extends WorldCommand {
  const Fix();
}

class IsBroken extends WorldQuery {
  const IsBroken();
}

class IsClear extends WorldQuery {
  const IsClear();
}

/// A single row of tiles. Bolt starts on the first; `B` is a broken machine.
class LineWorld implements WorldPort {
  LineWorld(this.row)
    : broken = {
        for (var i = 0; i < row.length; i++)
          if (row[i] == 'B') i,
      };

  final String row;
  final Set<int> broken;
  int position = 0;

  @override
  CommandResult perform(WorldCommand command) {
    switch (command) {
      case Go():
        if (position + 1 >= row.length) return const CommandFailed('bumped');
        position++;
        return const CommandOk();
      case Fix():
        return broken.remove(position) ? const CommandOk() : const CommandFailed('nothing_to_repair');
      default:
        throw ArgumentError('Unknown command: $command');
    }
  }

  @override
  Value query(WorldQuery question) => switch (question) {
    IsBroken() => BoolValue(broken.contains(position)),
    IsClear() => BoolValue(position + 1 < row.length),
    _ => throw ArgumentError('Unknown question: $question'),
  };
}

class _Command implements BlockExecutor {
  const _Command(this.command);
  final WorldCommand command;
  @override
  Outcome resume(Frame frame) => frame.stage++ == 0 ? Perform(command) : const Done();
}

class _Question implements BlockExecutor {
  const _Question(this.question);
  final WorldQuery question;
  @override
  Outcome resume(Frame frame) => frame.stage++ == 0 ? Ask(question) : Done(frame.received);
}

class _Always implements BlockExecutor {
  const _Always();
  @override
  Outcome resume(Frame frame) => const Done(BoolValue(true));
}

/// Gives the opposite of the condition inside it.
class _Not implements BlockExecutor {
  const _Not();
  @override
  Outcome resume(Frame frame) => frame.stage++ == 0 ? const Evaluate('value') : Done(BoolValue(!frame.received.isTrue));
}

class _Loop implements BlockExecutor {
  const _Loop();
  @override
  Outcome resume(Frame frame) =>
      frame.stage++ < (frame.node.fields['count']! as int) ? const RunBody('body') : const Done();
}

class _Choose implements BlockExecutor {
  const _Choose();
  @override
  Outcome resume(Frame frame) => switch (frame.stage++) {
    0 => const Evaluate('condition'),
    1 => RunBody(frame.received.isTrue ? 'then' : 'else'),
    _ => const Done(),
  };
}

class _While implements BlockExecutor {
  const _While();
  @override
  Outcome resume(Frame frame) {
    if (frame.stage == 0) {
      frame.stage = 1;
      return const Evaluate('condition');
    }
    frame.stage = 0;
    return frame.received.isTrue ? const RunBody('body') : const Done();
  }
}

/// A statement that asks the world a question before it acts.
class _Jump implements BlockExecutor {
  const _Jump();
  @override
  Outcome resume(Frame frame) => switch (frame.stage++) {
    0 => const Ask(IsClear()),
    1 when frame.received.isTrue => const Perform(Go()),
    _ => const Done(),
  };
}

class _Crash implements BlockExecutor {
  const _Crash();
  @override
  Outcome resume(Frame frame) => throw StateError('broken block');
}

const testExecutors = <String, BlockExecutor>{
  'go': _Command(Go()),
  'fix': _Command(Fix()),
  'broken': _Question(IsBroken()),
  'clear': _Question(IsClear()),
  'always': _Always(),
  'not': _Not(),
  'loop': _Loop(),
  'choose': _Choose(),
  'while': _While(),
  'jump': _Jump(),
  'crash': _Crash(),
};

Node go(String id) => Node(id: id, type: 'go');
Node fix(String id) => Node(id: id, type: 'fix');
Node loop(String id, int count, List<Node> body) =>
    Node(id: id, type: 'loop', fields: {'count': count}, bodies: {'body': body});
Node choose(String id, Node condition, {List<Node> then = const [], List<Node> otherwise = const []}) =>
    Node(id: id, type: 'choose', inputs: {'condition': condition}, bodies: {'then': then, 'else': otherwise});
Node whileTrue(String id, Node condition, List<Node> body) =>
    Node(id: id, type: 'while', inputs: {'condition': condition}, bodies: {'body': body});
