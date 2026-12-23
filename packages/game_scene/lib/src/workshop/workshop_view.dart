import 'package:flutter/widgets.dart';
import 'package:robot_world/robot_world.dart';

import '../art/vector_art.dart';
import 'workshop_controller.dart';
import 'workshop_motion.dart';
import 'workshop_painter.dart';
import 'workshop_scene.dart';

/// The room with Bolt, as big as fits. It never mirrors: the top left tile is
/// the same in every language.
class WorkshopView extends StatefulWidget {
  const WorkshopView({
    required this.controller,
    required this.art,
    required this.describe,
    this.maxTile = 48,
    this.onTile,
    this.describeTile,
    super.key,
  }) : assert(onTile == null || describeTile != null, 'A tile to tap needs words for screen readers');

  final WorkshopController controller;
  final VectorArt art;

  /// The room in words, for screen readers.
  final String Function(BuildContext context, WorkshopScene scene) describe;

  /// The largest width of a tile, in dp.
  final double maxTile;

  /// Makes every floor tile a button.
  final ValueChanged<Tile>? onTile;

  /// The name of a tile that can be tapped.
  final String Function(BuildContext context, Tile tile)? describeTile;

  @override
  State<WorkshopView> createState() => _WorkshopViewState();
}

class _WorkshopViewState extends State<WorkshopView> with SingleTickerProviderStateMixin {
  // A phone that removes animations would make every step twenty times
  // shorter, and nobody could follow the program. [lessMovement] is for that.
  late final _animation = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve);
  WorkshopMotion? _motion;

  @override
  void initState() {
    super.initState();
    _connect(widget.controller);
  }

  @override
  void didUpdateWidget(WorkshopView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _disconnect(oldWidget.controller);
    _connect(widget.controller);
  }

  @override
  void dispose() {
    _disconnect(widget.controller);
    _animation.dispose();
    super.dispose();
  }

  void _connect(WorkshopController controller) {
    controller
      ..attach()
      ..addListener(_followMotion);
    _followMotion();
  }

  void _disconnect(WorkshopController controller) => controller
    ..removeListener(_followMotion)
    ..detach();

  void _followMotion() {
    final motion = widget.controller.motion;
    if (motion == _motion) return;
    _motion = motion;
    if (motion == null) {
      _animation.stop();
      return;
    }
    _animation.duration = motion.time;
    _animation.forward(from: 0).then((_) => motion.finish());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final scene = widget.controller.scene;
      if (scene == null) return const SizedBox.shrink();
      final RoomMap(:width, :height) = scene.map;
      return Center(
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * widget.maxTile, maxHeight: height * widget.maxTile),
          child: AspectRatio(
            aspectRatio: width / height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  container: true,
                  label: widget.describe(context, scene),
                  image: true,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: WorkshopPainter(
                        scene,
                        widget.art,
                        animation: _animation,
                        motion: widget.controller.motion,
                        lessMovement: widget.controller.lessMovement,
                        picked: widget.controller.picked,
                        isPickWrong: widget.controller.isPickWrong,
                      ),
                    ),
                  ),
                ),
                if (widget.onTile case final onTile?) _tileButtons(context, scene.map, onTile),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _tileButtons(BuildContext context, RoomMap map, ValueChanged<Tile> onTile) => Column(
    children: [
      for (var y = 0; y < map.height; y++)
        Expanded(
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              for (var x = 0; x < map.width; x++) Expanded(child: _tileButton(context, map, (x: x, y: y), onTile)),
            ],
          ),
        ),
    ],
  );

  Widget _tileButton(BuildContext context, RoomMap map, Tile tile, ValueChanged<Tile> onTile) => map.isWall(tile)
      ? const SizedBox.expand()
      : Semantics(
          key: ValueKey('floor ${tile.x},${tile.y}'),
          container: true,
          button: true,
          selected: tile == widget.controller.picked,
          label: widget.describeTile!(context, tile),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTile(tile),
            child: const SizedBox.expand(),
          ),
        );
}
