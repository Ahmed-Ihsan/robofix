import 'dart:async';

import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show IconButton;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import 'run_controller.dart';

/// Undo, Redo, Step and the main button, which is Run or Reset.
///
/// Every button keeps its place when the state changes.
class RunBar extends StatefulWidget {
  const RunBar({required this.run, required this.editor, required this.art, super.key});

  final RunController run;
  final EditorController editor;
  final VectorArt art;

  @override
  State<RunBar> createState() => _RunBarState();
}

class _RunBarState extends State<RunBar> {
  /// After Run or Reset, the same places mean something else. The second half
  /// of a double tap must not undo the first, or change the program.
  static const _doubleTap = Duration(milliseconds: 400);

  Timer? _justTapped;

  @override
  void dispose() {
    _justTapped?.cancel();
    super.dispose();
  }

  void _unlessDoubleTap(VoidCallback action) {
    if (!(_justTapped?.isActive ?? false)) action();
  }

  void _runOrReset(VoidCallback action) => _unlessDoubleTap(() {
    _justTapped = Timer(_doubleTap, () {});
    action();
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.run, widget.editor]),
    builder: (context, _) {
      final RunBar(:run, :editor) = widget;
      final text = AppText.of(context);
      final isOver = run.state == RunState.solved || run.state == RunState.failed;
      return Container(
        color: AppColors.white,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: run.state == RunState.paused
                  ? QuietButton(label: text.reset, onPressed: () => _runOrReset(run.reset))
                  : Row(
                      children: [
                        _iconButton('undo', text.undo, editor.canUndo ? editor.undo : null),
                        _iconButton('redo', text.redo, editor.canRedo ? editor.redo : null),
                      ],
                    ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: QuietButton(label: text.step, onPressed: isOver ? null : run.step),
            ),
            const SizedBox(width: 6),
            Expanded(flex: 3, child: _main(text)),
          ],
        ),
      );
    },
  );

  Widget _main(AppText text) {
    final run = widget.run;
    final canRun = run.state == RunState.editing || run.state == RunState.paused;
    final icon = VectorIcon(widget.art, canRun ? 'play' : 'stop', color: AppColors.ink, size: 22);
    // A solved level has something better to do next.
    if (run.state == RunState.solved) {
      return QuietButton(label: text.reset, icon: icon, onPressed: () => _runOrReset(run.reset));
    }
    return MainButton(
      label: canRun ? text.run : text.reset,
      icon: icon,
      onPressed: () => _runOrReset(canRun ? run.run : run.reset),
    );
  }

  Widget _iconButton(String icon, String label, VoidCallback? onPressed) => IconButton(
    tooltip: label,
    onPressed: onPressed == null ? null : () => _unlessDoubleTap(onPressed),
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: VectorIcon(widget.art, icon, color: AppColors.ink.withValues(alpha: onPressed == null ? 0.3 : 1)),
  );
}
