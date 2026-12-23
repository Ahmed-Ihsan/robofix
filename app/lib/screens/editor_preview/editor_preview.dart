import 'dart:convert';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/services.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_editor_theme.dart';

/// Temporary: level 10's editor without the workshop, to try how tapping
/// feels. The level screen (Task 22) replaces it.
class EditorPreview extends StatefulWidget {
  const EditorPreview({required this.onLanguage, super.key});

  final VoidCallback onLanguage;

  @override
  State<EditorPreview> createState() => _EditorPreviewState();
}

class _EditorPreviewState extends State<EditorPreview> {
  VectorArt? _art;
  EditorTheme? _theme;
  EditorController? _controller;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final art = await VectorArt.load(rootBundle);
    final json = await rootBundle.loadString('assets/levels/world_1/w1_l10.json');
    if (!mounted) return;
    final level = levelFromJson(jsonDecode(json) as Map<String, Object?>, mvpLibrary.specs);
    setState(() {
      _art = art;
      _theme = appEditorTheme(art);
      _controller = EditorController(
        specs: mvpLibrary.specs,
        starter: level.starter,
        allowed: level.allowed,
        palette: [for (final entry in level.palette) entry.type],
        maxBlocks: level.maxBlocks,
        canDelete: level.canDelete,
        canDuplicate: level.canDuplicate,
      );
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (art, theme, controller) = (_art, _theme, _controller);
    if (art == null || theme == null || controller == null) return const Scaffold();
    return Scaffold(
      backgroundColor: AppColors.cobalt,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _tools(context, art, controller),
            Expanded(
              child: ProgramView(controller: controller, theme: theme),
            ),
            ColoredBox(
              color: AppColors.white,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlockToolbar(controller: controller, theme: theme),
                    BlockPalette(controller: controller, theme: theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tools(BuildContext context, VectorArt art, EditorController controller) {
    final text = AppText.of(context);
    Widget button(String icon, String label, VoidCallback? onPressed) => IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: VectorIcon(art, icon, color: AppColors.white.withValues(alpha: onPressed == null ? 0.4 : 1)),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        children: [
          button('undo', text.undo, controller.canUndo ? controller.undo : null),
          button('redo', text.redo, controller.canRedo ? controller.redo : null),
          button('restart', text.startOver, controller.startOver),
          const Spacer(),
          button('globe', text.language, widget.onLanguage),
        ],
      ),
    );
  }
}
