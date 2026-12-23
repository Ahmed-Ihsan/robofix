import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../theme/editor_theme.dart';

/// The block's label and place in words, for a screen reader. Null when the
/// program has no such block.
String? describeBlock(BuildContext context, Program program, String nodeId, EditorTheme theme) {
  String? search(List<Node> blocks, int depth) {
    for (final (index, node) in blocks.indexed) {
      if (node.id == nodeId) {
        return theme.texts.blockPosition(
          context,
          label: plainLabel(context, node, theme),
          index: index + 1,
          total: blocks.length,
          depth: depth,
        );
      }
      for (final body in node.bodies.values) {
        if (search(body, depth + 1) case final found?) return found;
      }
    }
    return null;
  }

  return search(program.body, 1);
}
