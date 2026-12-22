/// Something a value block can produce. Numbers can be added here later.
sealed class Value {
  const Value();
}

final class BoolValue extends Value {
  const BoolValue(this.isTrue);

  final bool isTrue;
}

extension Truth on Value? {
  /// Whether this is a true answer. No answer counts as false.
  bool get isTrue => switch (this) {
    BoolValue(:final isTrue) => isTrue,
    null => false,
  };
}
