/// How long one command takes on the screen.
enum BoltSpeed {
  slow(700),
  normal(400),
  fast(180);

  const BoltSpeed(this.milliseconds);

  final int milliseconds;

  Duration get command => Duration(milliseconds: milliseconds);

  /// For a step that only shows which block has its turn.
  Duration get highlight => command ~/ 2;
}
