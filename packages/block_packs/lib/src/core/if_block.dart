import 'package:execution_engine/execution_engine.dart';
import 'package:program_model/program_model.dart';

/// Runs Then when the condition is true, and otherwise Else if there is one.
class IfExecutor implements BlockExecutor {
  const IfExecutor({this.hasElse = false});

  final bool hasElse;

  @override
  Outcome resume(Frame frame) => switch (frame.stage++) {
    0 => const Evaluate('condition'),
    1 when frame.received.isTrue => const RunBody('then'),
    1 when hasElse => const RunBody('else'),
    _ => const Done(),
  };
}

class IfEmitter implements CodeEmitter {
  const IfEmitter({this.hasElse = false});

  final bool hasElse;

  @override
  void emit(Node node, CodeWriter out) {
    out
      ..line('if ${out.input('condition')}:')
      ..body('then');
    if (!hasElse) return;
    out
      ..line('else:', role: CodeRole.otherwise)
      ..body('else');
  }
}
