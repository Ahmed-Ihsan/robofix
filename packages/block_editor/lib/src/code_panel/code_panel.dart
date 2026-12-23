import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton;
import 'package:program_model/program_model.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';
import 'code_tokens.dart';

/// The program as Python. A tap on a line selects its block.
///
/// It takes the height its lines need. The screen must limit that height; then
/// the lines scroll, while the title and the button stay.
class CodePanel extends StatefulWidget {
  const CodePanel({
    required this.controller,
    required this.theme,
    required this.emitters,
    required this.showsMeanings,
    required this.onClose,
    super.key,
  });

  final EditorController controller;
  final EditorTheme theme;
  final Map<String, CodeEmitter> emitters;

  /// Whether each line is explained below it.
  final bool showsMeanings;
  final VoidCallback onClose;

  @override
  State<CodePanel> createState() => _CodePanelState();
}

class _CodePanelState extends State<CodePanel> {
  static const _scrollTime = Duration(milliseconds: 200);

  final _lineKeys = <GlobalKey>[];
  late List<CodeLine> _lines;

  /// The first line of the selected block, or -1.
  late int _selectedLine;

  @override
  void initState() {
    super.initState();
    _readProgram();
    widget.controller.addListener(_onChange);
    _scrollToSelection(isAnimated: false);
  }

  @override
  void didUpdateWidget(CodePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChange);
      widget.controller.addListener(_onChange);
    }
    _readProgram();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _readProgram() {
    _lines = codeView(widget.controller.program, widget.emitters);
    _selectedLine = _lines.indexWhere((line) => line.nodeId == widget.controller.selectedId);
    while (_lineKeys.length < _lines.length) {
      _lineKeys.add(GlobalKey());
    }
  }

  void _onChange() {
    final before = _selectedLine;
    setState(_readProgram);
    if (_selectedLine != before) _scrollToSelection();
  }

  void _scrollToSelection({bool isAnimated = true}) {
    if (_selectedLine < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedLine < 0) return;
      final isInstant = !isAnimated || MediaQuery.disableAnimationsOf(context);
      _lineKeys[_selectedLine].currentContext?.findRenderObject()?.showOnScreen(
        duration: isInstant ? Duration.zero : _scrollTime,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final EditorTheme(:colors, :styles, :texts) = widget.theme;
    // The bench shows behind the round corners.
    return ColoredBox(
      color: colors.bench,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: _OneLine(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(texts.codeTitle(context), style: styles.title),
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ColoredBox(
                      color: colors.codeBackground,
                      child: LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: _lines.isEmpty ? _empty(context) : _code(context, box.maxWidth),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _CloseButton(theme: widget.theme, onPressed: widget.onClose),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      widget.theme.texts.codeEmpty(context),
      style: widget.theme.styles.meaning.copyWith(color: widget.theme.colors.codeText),
    ),
  );

  Widget _code(BuildContext context, double width) {
    final controller = widget.controller;
    final style = _codeStyle(context, width - _LineRow.sidePadding * 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, line) in _lines.indexed)
          KeyedSubtree(
            key: _lineKeys[index],
            child: _LineRow(
              index: index,
              line: line,
              meaning: widget.showsMeanings ? _meaningOf(context, line) : null,
              style: style,
              theme: widget.theme,
              isSelected: line.nodeId == controller.selectedId,
              onTap: controller.isLocked ? null : () => controller.toggle(line.nodeId),
            ),
          ),
      ],
    );
  }

  String _meaningOf(BuildContext context, CodeLine line) {
    final node = widget.controller.program.find(line.nodeId)!;
    return widget.theme.appearanceOf(node.type).meaning(context, node, line.role);
  }

  /// One size for all lines: the player's text size, or smaller if the longest
  /// line would not fit. A broken line would not be Python.
  TextStyle _codeStyle(BuildContext context, double room) {
    final style = DefaultTextStyle.of(context).style.merge(widget.theme.styles.code);
    final wanted = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    final painter = TextPainter(
      text: TextSpan(
        text: _lines.join('\n'),
        style: style.copyWith(fontSize: wanted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final widest = painter.width;
    painter.dispose();
    return style.copyWith(fontSize: wanted * min(1, room / widest));
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.index,
    required this.line,
    required this.meaning,
    required this.style,
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  static const sidePadding = 16.0;
  static const _markWidth = 4.0;

  final int index;
  final CodeLine line;
  final String? meaning;

  /// Its size already follows the player's text size.
  final TextStyle style;
  final EditorTheme theme;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final EditorTheme(:colors, :styles) = theme;
    final meaning = this.meaning;
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      label: [line.text, ?meaning].join('\n'),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: ValueKey('code line $index'),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.only(
            start: sidePadding - _markWidth,
            end: sidePadding,
            top: 5,
            bottom: 5,
          ),
          decoration: BoxDecoration(
            color: isSelected ? colors.codeSelected : colors.codeBackground,
            border: BorderDirectional(
              start: BorderSide(color: isSelected ? colors.running : colors.codeBackground, width: _markWidth),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text.rich(
                  TextSpan(
                    text: '    ' * line.indent,
                    children: [
                      for (final (:text, :kind) in codeTokens(line.text))
                        TextSpan(
                          text: text,
                          style: TextStyle(color: _colorOf(kind)),
                        ),
                    ],
                  ),
                  style: style.copyWith(color: colors.codeText),
                  textScaler: TextScaler.noScaling,
                  softWrap: false,
                ),
              ),
              if (meaning != null)
                Text(meaning, style: styles.meaning.copyWith(color: isSelected ? colors.codeText : colors.codeMeaning)),
            ],
          ),
        ),
      ),
    );
  }

  Color _colorOf(CodeTokenKind kind) => switch (kind) {
    CodeTokenKind.keyword => theme.colors.codeKeyword,
    CodeTokenKind.call => theme.colors.codeCall,
    CodeTokenKind.plain => theme.colors.codeText,
  };
}

/// Large text shrinks to one line, so that the code keeps its room.
class _OneLine extends StatelessWidget {
  const _OneLine({required this.child, this.alignment = Alignment.center});

  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child);
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.theme, required this.onPressed});

  final EditorTheme theme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: 4),
    decoration: BoxDecoration(color: theme.colors.mainEdge, borderRadius: BorderRadius.circular(16)),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: theme.colors.running,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: _OneLine(child: Text(theme.texts.closeCode(context), style: theme.styles.title.copyWith(fontSize: 18))),
    ),
  );
}
