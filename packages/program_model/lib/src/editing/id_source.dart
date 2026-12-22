import '../tree/program.dart';

/// Hands out ids that a program does not use yet: n1, n2, n3 and so on.
final class IdSource {
  IdSource.after(Program program)
    : _used = {for (final node in program.allNodes) node.id};

  final Set<String> _used;
  int _number = 0;

  String next() {
    do {
      _number++;
    } while (!_used.add('n$_number'));
    return 'n$_number';
  }
}
