import 'package:flutter/widgets.dart';
import 'package:robot_world/robot_world.dart';

import '../art/vector_art.dart';
import 'workshop_controller.dart';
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
    super.key,
  });

  final WorkshopController controller;
  final VectorArt art;

  /// The room in words, for screen readers.
  final String Function(BuildContext context, WorkshopScene scene) describe;

  /// The largest width of a tile, in dp.
  final double maxTile;

  @override
  State<WorkshopView> createState() => _WorkshopViewState();
}

class _WorkshopViewState extends State<WorkshopView> {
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
        child: Semantics(
          label: widget.describe(context, scene),
          image: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * widget.maxTile, maxHeight: height * widget.maxTile),
            child: AspectRatio(
              aspectRatio: width / height,
              child: RepaintBoundary(child: CustomPaint(painter: WorkshopPainter(scene, widget.art))),
            ),
          ),
        ),
      );
    },
  );
}
