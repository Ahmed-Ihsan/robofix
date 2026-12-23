import 'package:flutter/widgets.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'block_body.dart';
import 'editor_scope.dart';

/// The program as blocks. Long programs scroll.
class ProgramView extends StatefulWidget {
  const ProgramView({required this.controller, required this.theme, super.key});

  final EditorController controller;
  final EditorTheme theme;

  @override
  State<ProgramView> createState() => _ProgramViewState();
}

class _ProgramViewState extends State<ProgramView> {
  static const _scrollTime = Duration(milliseconds: 200);

  /// Room around a block that is scrolled to, for its outline.
  static const _scrollMargin = 8.0;

  final _headerKeys = HeaderKeys();
  late _Attention _attention;

  /// Infinite before the first layout, so that one counts as shrinking too.
  double _height = double.infinity;

  @override
  void initState() {
    super.initState();
    _attention = _Attention.of(widget.controller);
    widget.controller.addListener(_followAttention);
  }

  @override
  void didUpdateWidget(ProgramView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_followAttention);
    widget.controller.addListener(_followAttention);
    _attention = _Attention.of(widget.controller);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_followAttention);
    super.dispose();
  }

  /// Scrolls to a block that has just become a problem, active or selected,
  /// or that is selected and has moved.
  void _followAttention() {
    final before = _attention;
    final now = _attention = _Attention.of(widget.controller);
    final target = now.newBlockSince(before);
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(target));
  }

  /// Keeps the block in view when something else takes room.
  void _followHeight(double height) {
    final hasShrunk = height < _height;
    _height = height;
    final target = _attention.mostImportant;
    if (hasShrunk && target != null) WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(target));
  }

  void _scrollTo(String nodeId) {
    final header = mounted ? _headerKeys.contextOf(nodeId) : null;
    final box = header?.findRenderObject();
    if (header == null || box is! RenderBox) return;
    box.showOnScreen(
      rect: (Offset.zero & box.size).inflate(_scrollMargin),
      duration: MediaQuery.disableAnimationsOf(header) ? Duration.zero : _scrollTime,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => EditorScope(
    controller: widget.controller,
    theme: widget.theme,
    headerKeys: _headerKeys,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => widget.controller.select(null),
      child: Container(
        color: widget.theme.colors.bench,
        constraints: const BoxConstraints.expand(),
        child: LayoutBuilder(
          builder: (context, box) {
            _followHeight(box.maxHeight);
            return SingleChildScrollView(
              // The room below is always free to tap.
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 60),
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) => BlockBody(blocks: widget.controller.program.body, depth: 1),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// The blocks that the player should see, most important first.
final class _Attention {
  _Attention.of(EditorController controller)
    : _blocks = [
        (controller.problemId, controller.problemSerial),
        (controller.activeId, controller.activeSerial),
        (controller.selectedId, _placeOf(controller, controller.selectedId)),
      ];

  /// Each block's id, with a value that changes when it needs a new look.
  final List<(String? id, Object? change)> _blocks;

  static Object? _placeOf(EditorController controller, String? id) =>
      id == null ? null : controller.program.locate(id)?.target;

  String? get mostImportant => _blocks.map((block) => block.$1).nonNulls.firstOrNull;

  String? newBlockSince(_Attention before) {
    for (final (i, block) in _blocks.indexed) {
      if (block.$1 != null && block != before._blocks[i]) return block.$1;
    }
    return null;
  }
}
