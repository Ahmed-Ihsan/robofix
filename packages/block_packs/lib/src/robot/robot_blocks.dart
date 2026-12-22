import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';

/// Does one thing in the world, then finishes.
class CommandExecutor implements BlockExecutor {
  const CommandExecutor(this.commandFor);

  final WorldCommand Function(Node node) commandFor;

  @override
  Outcome resume(Frame frame) => frame.stage++ == 0 ? Perform(commandFor(frame.node)) : const Done();
}

/// Asks the world one question and passes on the answer.
class QuestionExecutor implements BlockExecutor {
  const QuestionExecutor(this.questionFor);

  final WorldQuery Function(Node node) questionFor;

  @override
  Outcome resume(Frame frame) => frame.stage++ == 0 ? Ask(questionFor(frame.node)) : Done(frame.received);
}

class CommandEmitter implements CodeEmitter {
  const CommandEmitter(this.codeFor);

  final String Function(Node node) codeFor;

  @override
  void emit(Node node, CodeWriter out) => out.line(codeFor(node));
}

class QuestionEmitter implements CodeEmitter {
  const QuestionEmitter(this.codeFor);

  final String Function(Node node) codeFor;

  @override
  void emit(Node node, CodeWriter out) => out.expression(codeFor(node));
}
