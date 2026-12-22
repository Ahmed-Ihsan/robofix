import '../tree/program.dart';

/// Hands out ids that a program does not use yet: n1, n2, n3 and so on.
final class IdSource {
  /// Pass the ids of a level's own blocks as [reserved]. A hint can point to
  /// one of them, and must not find a new block after it was deleted.
  IdSource.after(Program program, {Iterable<String> reserved = const []})
    : _used = {for (final node in program.allNodes) node.id, ...reserved};

  final Set<String> _used;
  int _number = 0;

  String next() {
    do {
      _number++;
    } while (!_used.add('n$_number'));
    return 'n$_number';
  }
}
