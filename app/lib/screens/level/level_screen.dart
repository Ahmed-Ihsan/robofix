import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:program_model/program_model.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import 'level_header.dart';
import 'level_messages.dart';
import 'message_card.dart';
import 'room_description.dart';
import 'room_tabs.dart';
import 'run_bar.dart';
import 'run_controller.dart';

/// One level: the workshop, the program, and what the player can do.
class LevelScreen extends StatefulWidget {
  const LevelScreen({
    required this.content,
    required this.level,
    required this.number,
    required this.onBack,
    this.onNext,
    this.program,
    super.key,
  });

  final GameContent content;
  final Level level;
  final int number;

  /// Unfinished work. Without it, the level's own program is shown.
  final Program? program;
  final VoidCallback onBack;

  /// Null after the last level.
  final VoidCallback? onNext;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  /// The header, the rooms and the map together, on an upright phone.
  static const _workshopShare = 0.4;
  static const _pythonShare = 0.6;
  static const _messageShare = 0.5;

  /// From this width on, a wide window has two columns.
  static const _twoColumns = 560.0;

  // The same widgets move between the two layouts, with their scroll position
  // and running animation.
  final _programKey = GlobalKey();
  final _workshopKey = GlobalKey();
  final _runBarKey = GlobalKey();

  final _workshop = WorkshopController();
  late final EditorController _editor;
  late final RunController _run;
  late final AppLifecycleListener _lifecycle;

  bool _showsPython = false;
  bool _hasAskedForNext = false;
  EditRefusal? _lastRefusal;
  ProgramIssue? _lastIssue;

  @override
  void initState() {
    super.initState();
    final level = widget.level;
    _editor = EditorController(
      specs: mvpLibrary.specs,
      starter: level.starter,
      program: widget.program,
      allowed: level.allowed,
      palette: [for (final entry in level.palette) entry.type],
      maxBlocks: level.maxBlocks,
      canDelete: level.canDelete,
      canDuplicate: level.canDuplicate,
    )..addListener(_repeatRefusal);
    _run = RunController(level: level, editor: _editor, workshop: _workshop)..addListener(_repeatIssue);
    _lifecycle = AppLifecycleListener(onHide: _run.interrupt);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _workshop.lessMovement = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _run.dispose();
    _editor.dispose();
    _workshop.dispose();
    super.dispose();
  }

  // ---- what a screen reader says again ----

  // A message that has not changed is silent, but the player has just tried
  // the same thing once more.

  void _repeatRefusal() {
    final refusal = _editor.refusal;
    if (refusal != null && refusal == _lastRefusal) _sayAgain();
    _lastRefusal = refusal;
  }

  void _repeatIssue() {
    final issue = _run.issue;
    if (issue != null && issue == _lastIssue) _sayAgain();
    _lastIssue = issue;
  }

  void _sayAgain() {
    final message = _message(context);
    if (message == null) return;
    SemanticsService.sendAnnouncement(View.of(context), message.text, Directionality.of(context));
  }

  LevelMessage? _message(BuildContext context) =>
      levelMessage(AppText.of(context), NumberStyleScope.of(context), run: _run, editor: _editor);

  // ---- buttons ----

  void _setPython({required bool isShown}) => setState(() => _showsPython = isShown);

  void _goBack() => _showsPython ? _setPython(isShown: false) : widget.onBack();

  void _goNext() {
    if (_hasAskedForNext) return;
    _hasAskedForNext = true;
    widget.onNext!();
  }

  // ---- layout ----

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_showsPython,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _setPython(isShown: false);
    },
    child: Scaffold(
      backgroundColor: AppColors.cobalt,
      body: ListenableBuilder(
        listenable: Listenable.merge([_run, _editor]),
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) => box.maxWidth > box.maxHeight && box.maxWidth >= _twoColumns
              ? _wide(context)
              : _upright(context, box.maxHeight),
        ),
      ),
    ),
  );

  Widget _upright(BuildContext context, double height) => Column(
    children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * _workshopShare),
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(context),
              if (!_showsPython) ...[
                if (_hasRooms) RoomTabs(run: _run, art: _art),
                Flexible(
                  child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), child: _map()),
                ),
              ],
            ],
          ),
        ),
      ),
      Expanded(child: _work(context)),
      if (!_showsPython)
        ColoredBox(
          color: AppColors.white,
          child: SafeArea(top: false, child: _runBar()),
        ),
    ],
  );

  Widget _wide(BuildContext context) => SafeArea(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 9,
          child: Column(
            children: [
              _header(context),
              if (_hasRooms) RoomTabs(run: _run, art: _art),
              Expanded(
                child: Center(
                  child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), child: _map()),
                ),
              ),
              if (!_showsPython) _runBar(),
            ],
          ),
        ),
        Expanded(flex: 11, child: _work(context)),
      ],
    ),
  );

  VectorArt get _art => widget.content.art;
  EditorTheme get _theme => widget.content.editorTheme;
  bool get _hasRooms => widget.level.rooms.length > 1;
  bool get _isEditing => _run.state == RunState.editing;
  bool get _isOver => _run.state == RunState.solved || _run.state == RunState.failed;

  Widget _header(BuildContext context) => LevelHeader(
    art: _art,
    number: widget.number,
    title: widget.content.text(widget.number, Localizations.localeOf(context)).title,
    onBack: _goBack,
    onStartOver: _isEditing ? _editor.startOver : null,
    onPython: _isEditing && !_showsPython ? () => _setPython(isShown: true) : null,
  );

  Widget _map() => WorkshopView(
    key: _workshopKey,
    controller: _workshop,
    art: _art,
    describe: (context, scene) => describeRoom(AppText.of(context), NumberStyleScope.of(context), scene),
  );

  Widget _runBar() => RunBar(key: _runBarKey, run: _run, editor: _editor, art: _art);

  /// The program, and below it Python, a message, or the tools and palette.
  Widget _work(BuildContext context) {
    final message = _message(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => ColoredBox(
              color: AppColors.cobalt,
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      child: ProgramView(key: _programKey, controller: _editor, theme: _theme),
                    ),
                  ),
                  if (_showsPython)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight * _pythonShare),
                      child: _python(context),
                    )
                  else if (message != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight * _messageShare),
                      child: ColoredBox(
                        color: AppColors.bench,
                        child: MessageCard(message: message, art: _art, action: _nextButton(context)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!_showsPython && !_isOver) ...[
          BlockToolbar(controller: _editor, theme: _theme),
          BlockPalette(controller: _editor, theme: _theme),
        ],
      ],
    );
  }

  Widget _python(BuildContext context) => CodePanel(
    controller: _editor,
    theme: _theme,
    emitters: mvpLibrary.emitters,
    showsMeanings: Localizations.localeOf(context).languageCode == 'ar',
    onClose: () => _setPython(isShown: false),
  );

  Widget? _nextButton(BuildContext context) => _run.state == RunState.solved && widget.onNext != null
      ? MainButton(label: AppText.of(context).nextLevel, onPressed: _goNext)
      : null;
}
