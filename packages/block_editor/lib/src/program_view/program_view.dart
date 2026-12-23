import 'package:flutter/widgets.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'block_body.dart';
import 'block_toolbar.dart';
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
  late _Attention _attention = _Attention.of(widget.controller);

  @override
  void initState() {
    super.initState();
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

  /// Scrolls to a block that has just become a problem, active or selected.
  void _followAttention() {
    final before = _attention;
    final now = _attention = _Attention.of(widget.controller);
    final target = now.newBlockSince(before);
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(target));
  }

  void _scrollTo(String nodeId) {
    final header = mounted ? _headerKeys.contextOf(nodeId) : null;
    final box = header?.findRenderObject();
    if (header == null || box is! RenderBox) return;
    final hasTools = widget.controller.selectedId == nodeId && !widget.controller.isLocked;
    final height = box.size.height + (hasTools ? BlockToolbar.height : 0);
    box.showOnScreen(
      rect: (Offset.zero & Size(box.size.width, height)).inflate(_scrollMargin),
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
        child: SingleChildScrollView(
          // The room below is always free to tap.
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 60),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => BlockBody(blocks: widget.controller.program.body, depth: 1),
          ),
        ),
      ),
    ),
  );
}

/// The blocks that the player should see, most important first.
final class _Attention {
  _Attention.of(EditorController controller)
    : _ids = [controller.problemId, controller.activeId, controller.selectedId];

  final List<String?> _ids;

  String? newBlockSince(_Attention before) {
    for (final (i, id) in _ids.indexed) {
      if (id != null && id != before._ids[i]) return id;
    }
    return null;
  }
}
