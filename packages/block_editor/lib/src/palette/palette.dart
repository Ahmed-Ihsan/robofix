import 'package:flutter/widgets.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';

/// The blocks the level offers. A tap adds one, except during a run.
class BlockPalette extends StatelessWidget {
  const BlockPalette({required this.controller, required this.theme, super.key});

  static const _sidePadding = 12.0;

  /// Six of these fit across the smallest phone.
  static const _smallestTile = 56.0;
  static const _largestTile = 84.0;

  final EditorController controller;
  final EditorTheme theme;

  @override
  Widget build(BuildContext context) {
    final types = controller.palette;
    if (types.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border(top: BorderSide(color: theme.colors.line)),
      ),
      child: LayoutBuilder(
        builder: (context, box) =>
            ListenableBuilder(listenable: controller, builder: (context, _) => _tiles(types, box.maxWidth)),
      ),
    );
  }

  Widget _tiles(List<String> types, double maxWidth) {
    final width = ((maxWidth - 2 * _sidePadding) / types.length).clamp(_smallestTile, _largestTile);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(_sidePadding, 10, _sidePadding, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final type in types)
            _Tile(
              key: ValueKey('tile $type'),
              type: type,
              width: width,
              theme: theme,
              onTap: controller.isLocked ? null : () => controller.addFromPalette(type),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.type, required this.width, required this.theme, required this.onTap, super.key});

  final String type;
  final double width;
  final EditorTheme theme;

  /// Null while blocks cannot be added.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = theme.appearanceOf(type);
    final label = look.paletteLabel(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 46,
                  margin: const EdgeInsets.fromLTRB(2, 0, 2, 4),
                  padding: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(color: look.edgeColor, borderRadius: BorderRadius.circular(13)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: look.color, borderRadius: BorderRadius.circular(13)),
                    child: Center(child: look.icon(null, theme.colors.onBlock, 24)),
                  ),
                ),
                // Large text shrinks to one line, so a word is never cut.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: theme.styles.palette, maxLines: 1, softWrap: false),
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
