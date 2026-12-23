import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../theme/block_appearance.dart';
import '../theme/editor_theme.dart';
import 'block_body.dart';
import 'block_label.dart';
import 'block_toolbar.dart';
import 'editor_scope.dart';
import 'shake.dart';

const _corner = Radius.circular(11);
const _edge = 3.0;

/// One block with everything inside it, drawn from its specification.
class BlockView extends StatelessWidget {
  const BlockView({required this.node, required this.index, required this.total, required this.depth, super.key});

  final Node node;

  /// The place in its own list, counted from 0.
  final int index;
  final int total;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final scope = EditorScope.of(context);
    final look = scope.theme.appearanceOf(node.type);
    final outline = _outline(scope);
    final showsTools = scope.showsToolsFor(node);
    final isContainer = scope.controller.specs[node.type]?.isContainer ?? false;
    final block = Shake(
      serial: scope.controller.problemId == node.id ? scope.controller.problemSerial : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A small tab that joins the block to the next one.
            PositionedDirectional(
              start: 24,
              bottom: -6,
              child: Container(
                width: 24,
                height: 12,
                decoration: BoxDecoration(
                  color: look.edgeColor,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                ),
              ),
            ),
            // Blocks inside this one take their own taps first.
            GestureDetector(
              excludeFromSemantics: true,
              onTap: () => scope.toggle(node),
              child: Container(
                padding: const EdgeInsets.only(bottom: _edge),
                decoration: BoxDecoration(color: look.edgeColor, borderRadius: const BorderRadius.all(_corner)),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: look.color, borderRadius: const BorderRadius.all(_corner)),
                  child: _content(context, scope, look, showsTools: showsTools && isContainer),
                ),
              ),
            ),
            ?outline,
          ],
        ),
      ),
    );
    // Always a column, so the block keeps its state when its tools appear.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [block, if (showsTools && !isContainer) BlockToolbar(node)],
    );
  }

  /// The tools are always directly below the top row, where the player tapped.
  Widget _content(BuildContext context, EditorScope scope, BlockAppearance look, {required bool showsTools}) {
    final bodies = scope.controller.specs[node.type]?.bodies ?? const <BodySpec>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(this),
        if (showsTools) BlockToolbar(node),
        for (final body in bodies) ...[
          if (look.bodyLabel?.call(context, body.name) case final label?) _BodyLabel(label),
          _Well(blocks: node.bodies[body.name] ?? const [], depth: depth + 1),
        ],
        if (bodies.isNotEmpty) const SizedBox(height: 15 - _edge),
      ],
    );
  }

  /// The strongest reason to mark this block, or null.
  Widget? _outline(EditorScope scope) {
    final colors = scope.theme.colors;
    final controller = scope.controller;
    final (color, width, gap) = switch (node.id) {
      final id when id == controller.problemId => (colors.problem, 4.0, 1.0),
      final id when id == controller.activeId => (colors.running, 4.0, 1.0),
      final id when id == controller.selectedId => (colors.ink, 3.0, 2.0),
      _ => (null, 0.0, 0.0),
    };
    if (color == null) return null;
    final distance = -(width + gap);
    return Positioned(
      left: distance,
      right: distance,
      top: distance,
      bottom: distance,
      child: IgnorePointer(
        child: DecoratedBox(
          key: ValueKey('outline ${node.id}'),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: width),
            borderRadius: BorderRadius.all(_corner + Radius.circular(width + gap)),
          ),
        ),
      ),
    );
  }
}

/// The top row: icon, label and grip.
class _Header extends StatelessWidget {
  const _Header(this.block);

  final BlockView block;

  @override
  Widget build(BuildContext context) {
    final scope = EditorScope.of(context);
    final theme = scope.theme;
    final node = block.node;
    final color = theme.colors.onBlock;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      selected: scope.controller.selectedId == node.id,
      onTap: scope.controller.isLocked ? null : () => scope.toggle(node),
      label: theme.texts.blockPosition(
        context,
        label: plainLabel(context, node, theme),
        index: block.index + 1,
        total: block.total,
        depth: block.depth,
      ),
      child: KeyedSubtree(
        key: scope.headerKeys.of(node.id),
        child: ConstrainedBox(
          key: ValueKey('header ${node.id}'),
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
              children: [
                _LeadingIcon(node),
                Expanded(child: BlockLabel(node)),
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(child: theme.icon(EditorIcon.grip, color.withValues(alpha: 0.65), 22)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The block's icon. If the block has a choice, a tap changes it.
class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon(this.node);

  final Node node;

  @override
  Widget build(BuildContext context) {
    final scope = EditorScope.of(context);
    final EditorScope(:controller, :theme) = scope;
    final icon = SizedBox.square(
      dimension: 48,
      child: Center(child: theme.appearanceOf(node.type).icon(node, theme.colors.onBlock, 24)),
    );
    final choice = scope.choiceOf(node);
    if (choice == null) return ExcludeSemantics(child: icon);
    return Semantics(
      container: true,
      button: true,
      enabled: !controller.isLocked,
      label: theme.texts.changeDirection(context),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.isLocked ? null : () => controller.cycleChoice(node.id, choice),
        child: icon,
      ),
    );
  }
}

/// "Else", between two nested areas.
class _BodyLabel extends StatelessWidget {
  const _BodyLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 36),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(label, style: EditorScope.of(context).theme.styles.label),
      ),
    ),
  );
}

/// A nested area. The block's colour stays visible on the reading side.
class _Well extends StatelessWidget {
  const _Well({required this.blocks, required this.depth});

  final List<Node> blocks;
  final int depth;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(start: 14),
    padding: const EdgeInsetsDirectional.only(start: 6, top: 6, bottom: 4),
    constraints: const BoxConstraints(minHeight: 46),
    decoration: BoxDecoration(
      color: EditorScope.of(context).theme.colors.bench,
      borderRadius: const BorderRadiusDirectional.horizontal(start: _corner),
    ),
    child: BlockBody(blocks: blocks, depth: depth),
  );
}
