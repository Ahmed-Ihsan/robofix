/// The name of the list that holds the main program.
const mainBody = 'main';

/// A place where a block can be put.
sealed class Target {
  const Target();
}

/// A position in a list of blocks. The main program has no parent and is
/// called [mainBody].
final class BodyTarget extends Target {
  const BodyTarget(this.parentId, this.bodyName, this.index);

  final String? parentId;
  final String bodyName;

  /// The position as the list is *before* the edit.
  final int index;

  bool isSameListAs(BodyTarget other) =>
      other.parentId == parentId && other.bodyName == bodyName;

  @override
  bool operator ==(Object other) =>
      other is BodyTarget && isSameListAs(other) && other.index == index;

  @override
  int get hashCode => Object.hash(parentId, bodyName, index);

  @override
  String toString() => 'BodyTarget($parentId, $bodyName, $index)';
}

/// A slot for a plugged-in value, such as the condition of an If.
final class InputTarget extends Target {
  const InputTarget(this.parentId, this.inputName);

  final String parentId;
  final String inputName;

  @override
  bool operator ==(Object other) =>
      other is InputTarget &&
      other.parentId == parentId &&
      other.inputName == inputName;

  @override
  int get hashCode => Object.hash(parentId, inputName);

  @override
  String toString() => 'InputTarget($parentId, $inputName)';
}
