import 'package:program_model/program_model.dart';

import '../values/value.dart';

/// One running block, and what it needs to remember.
final class Frame {
  Frame(this.node);

  final Node node;

  /// Free for the block's executor to remember how far it is.
  int stage = 0;

  /// The latest answer to an `Ask` or `Evaluate`.
  Value? received;

  /// Reserved for variables.
  final Map<String, Value> locals = {};
}
