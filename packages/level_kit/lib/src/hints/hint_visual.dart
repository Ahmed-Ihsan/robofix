import 'package:program_model/program_model.dart';

/// What a hint shows besides its text.
sealed class HintVisual {
  const HintVisual();
}

/// Part of a solution, drawn inside the hint panel.
final class ExampleHint extends HintVisual {
  const ExampleHint(this.program);

  final Program program;
}

/// Outlines one of the level's own blocks.
final class HighlightHint extends HintVisual {
  const HighlightHint(this.nodeId);

  final String nodeId;
}

typedef PlaceMove = ({String nodeId, BodyTarget to});

/// Moves some of the player's blocks to their right place, in this order.
final class PlaceHint extends HintVisual {
  const PlaceHint(this.moves);

  final List<PlaceMove> moves;
}

/// Shows Bolt at the hint position of the current predict round.
final class RobotAtHint extends HintVisual {
  const RobotAtHint();
}
