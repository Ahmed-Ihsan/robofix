import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';

class RepeatExecutor implements BlockExecutor {
  const RepeatExecutor();

  @override
  Outcome resume(Frame frame) {
    final count = frame.node.fields['count']! as int;
    return frame.stage++ < count ? const RunBody('body') : const Done();
  }
}

class RepeatEmitter implements CodeEmitter {
  const RepeatEmitter();

  @override
  void emit(Node node, CodeWriter out) => out
    // Hints show a loop without its number, so the player works it out.
    ..line('for step in range(${node.fields['count'] ?? '___'}):')
    ..body('body');
}
