import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'block_body.dart';
import 'editor_scope.dart';

/// A program to look at. It is as tall as its blocks, and nothing in it can
/// be tapped.
class ProgramPicture extends StatefulWidget {
  const ProgramPicture({required this.program, required this.specs, required this.theme, super.key});

  final Program program;
  final SpecRegistry specs;
  final EditorTheme theme;

  @override
  State<ProgramPicture> createState() => _ProgramPictureState();
}

class _ProgramPictureState extends State<ProgramPicture> {
  final _headerKeys = HeaderKeys();
  late EditorController _controller = _open();

  EditorController _open() => EditorController.readOnly(specs: widget.specs, program: widget.program);

  @override
  void didUpdateWidget(ProgramPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.program == widget.program) return;
    _controller.dispose();
    _controller = _open();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: EditorScope(
      controller: _controller,
      theme: widget.theme,
      headerKeys: _headerKeys,
      child: BlockBody(blocks: widget.program.body, depth: 1),
    ),
  );
}
