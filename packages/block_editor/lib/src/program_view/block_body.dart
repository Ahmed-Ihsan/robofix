import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import 'block_view.dart';

/// A list of blocks, one below the other.
class BlockBody extends StatelessWidget {
  const BlockBody({required this.blocks, required this.depth, super.key});

  final List<Node> blocks;
  final int depth;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, node) in blocks.indexed)
        BlockView(key: ValueKey(node.id), node: node, index: index, total: blocks.length, depth: depth),
    ],
  );
}
