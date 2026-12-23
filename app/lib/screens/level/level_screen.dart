import 'dart:async';
import 'dart:math';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:program_model/program_model.dart';

import '../../l10n/app_text.dart';
import '../../progress/bolt_speed.dart';
import '../../theme/app_colors.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import 'hint_panel.dart';
import 'level_header.dart';
import 'level_messages.dart';
import 'message_card.dart';
import 'room_description.dart';
import 'room_tabs.dart';
import 'run_bar.dart';
import 'run_controller.dart';
import 'story_sheet.dart';

/// One level: the workshop, the program, and what the player can do.
class LevelScreen extends StatefulWidget {
  const LevelScreen({
    required this.content,
    required this.level,
    required this.number,
    required this.onBack,
    this.onSolved,
    this.onFinished,
    this.onProgram,
    this.program,
    this.speed = BoltSpeed.normal,
    this.showsStory = false,
    this.hintsShown = 0,
    this.onHintShown,
    this.onSkip,
    super.key,
  });

  final GameContent content;
  final Level level;
  final int number;

  /// Unfinished work. Without it, the level's own program is shown.
  final Program? program;
  final BoltSpeed speed;
  final VoidCallback onBack;

  /// Called with the program after each change.
  final ValueChanged<Program>? onProgram;

  /// Called as soon as a run solves the level.
  final ValueChanged<Program>? onSolved;

  /// Called when the player has seen the solved level for a moment.
  final VoidCallback? onFinished;

  /// Tells the story before the player starts.
  final bool showsStory;

  /// How many hints the player opened before.
  final int hintsShown;

  /// Hears how many hints are open now.
  final ValueChanged<int>? onHintShown;

  /// Goes on without solving this level. Null after the last one.
  final VoidCallback? onSkip;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  /// The header, the rooms and the map together, on an upright phone.
  static const _workshopShare = 0.4;
  static const _pythonShare = 0.6;

  /// A turned phone has little height, and the panel's title and button need
  /// most of it.
  static const _pythonShareWide = 0.75;
  static const _messageShare = 0.5;

  /// How long Bolt stands on the dock before the level is over.
  static const _solvedTime = Duration(milliseconds: 800);

  /// From this width on, a wide window has two columns.
  static const _twoColumns = 560.0;

  /// With less height than this, everything above the run bar scrolls. Text of
  /// twice the size needs the second amount more.
  static const _smallestHeight = 568.0;
  static const _roomForLargeText = 160.0;

  /// Python needs less, without the map, tools and run bar.
  static const _smallestHeightWithPython = 360.0;

  // The same widgets move between the two layouts, with their scroll position
  // and running animation.
  final _programKey = GlobalKey();
  final _workshopKey = GlobalKey();
  final _runBarKey = GlobalKey();

  final _workshop = WorkshopController();
  late final _hints = HintTracker(shown: widget.hintsShown);
  late final EditorController _editor;
  late final RunController _run;
  late final AppLifecycleListener _lifecycle;

  bool _showsPython = false;
  RunState _lastState = RunState.editing;
  Timer? _finish;
  EditRefusal? _lastRefusal;
  ProgramIssue? _lastIssue;
  int _lastIssueSerial = 0;
  int _lastActiveSerial = 0;
  late Program _lastProgram;

  @override
  void initState() {
    super.initState();
    final level = widget.level;
    _editor =
        EditorController(
            specs: mvpLibrary.specs,
            starter: level.starter,
            program: widget.program,
            allowed: level.allowed,
            palette: [for (final entry in level.palette) entry.type],
            maxBlocks: level.maxBlocks,
            canDelete: level.canDelete,
            canDuplicate: level.canDuplicate,
          )
          ..addListener(_reportProgram)
          ..addListener(_repeatRefusal)
          ..addListener(_sayActiveBlock);
    _lastProgram = _editor.program;
    _run = RunController(level: level, editor: _editor, workshop: _workshop, speed: widget.speed)
      ..addListener(_repeatIssue)
      ..addListener(_followState);
    _lifecycle = AppLifecycleListener(onHide: _run.interrupt);
    if (widget.showsStory) WidgetsBinding.instance.addPostFrameCallback((_) => _tellStory());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _workshop.lessMovement = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _finish?.cancel();
    _lifecycle.dispose();
    _run.dispose();
    _editor.dispose();
    _workshop.dispose();
    super.dispose();
  }

  void _reportProgram() {
    final program = _editor.program;
    if (identical(program, _lastProgram)) return;
    _lastProgram = program;
    widget.onProgram?.call(program);
  }

  void _followState() {
    final state = _run.state;
    if (state == _lastState) return;
    _lastState = state;
    _finish?.cancel();
    if (state == RunState.failed) _hints.recordFailure();
    if (state != RunState.solved) return;
    widget.onSolved?.call(_editor.program);
    _finish = Timer(_solvedTime, () => widget.onFinished?.call());
  }

  void _tellStory() {
    if (mounted) unawaited(showStory(context, content: widget.content, number: widget.number));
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
    final (issue, serial) = (_run.issue, _run.issueSerial);
    if (issue != null && issue == _lastIssue && serial != _lastIssueSerial) _sayAgain();
    _lastIssue = issue;
    _lastIssueSerial = serial;
  }

  void _sayAgain() {
    final message = _message(context);
    if (message != null) _say(_spoken(context, message));
  }

  /// Someone who steps wants to know which block it was. A full run is too
  /// fast to say each one.
  void _sayActiveBlock() {
    final serial = _editor.activeSerial;
    if (serial == _lastActiveSerial) return;
    _lastActiveSerial = serial;
    final id = _editor.activeId;
    if (id == null || _run.state != RunState.paused) return;
    final block = describeBlock(context, _editor.program, id, _theme);
    if (block != null) _say(block);
  }

  void _say(String words) => SemanticsService.sendAnnouncement(View.of(context), words, Directionality.of(context));

  /// The message, and the block it is about.
  String _spoken(BuildContext context, LevelMessage message) =>
      [message.text, if (message.nodeId case final id?) ?describeBlock(context, _editor.program, id, _theme)].join(' ');

  LevelMessage? _message(BuildContext context) =>
      levelMessage(AppText.of(context), NumberStyleScope.of(context), run: _run, editor: _editor);

  // ---- buttons ----

  void _setPython({required bool isShown}) => setState(() => _showsPython = isShown);

  void _goBack() => _showsPython ? _setPython(isShown: false) : widget.onBack();

  Future<void> _openHints() async {
    if (!ModalRoute.of(context)!.isCurrent) return;
    // Pauses it, so the player can look at both.
    if (_run.state == RunState.running) _run.step();
    final choice = await showHints(
      context,
      content: widget.content,
      level: widget.level,
      number: widget.number,
      hints: _hints,
      canSkip: widget.onSkip != null,
      onShown: (shown) => widget.onHintShown?.call(shown),
    );
    if (!mounted) return;
    setState(() {}); // The button may not be marked any more.
    switch (choice) {
      case TryHint(:final visual):
        _tryHint(visual);
      case SkipLevel():
        widget.onSkip?.call();
      case null:
        break;
    }
  }

  void _tryHint(HintVisual? visual) {
    switch (visual) {
      case HighlightHint(:final nodeId) when _editor.program.find(nodeId) != null:
        _run.reset();
        _editor.showProblem(nodeId);
      case PlaceHint(:final moves):
        _run.reset();
        _editor.applyMoves(moves);
      case HighlightHint() || ExampleHint() || RobotAtHint() || null:
        break;
    }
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

  Widget _upright(BuildContext context, double height) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final forLargeText = _roomForLargeText * (textScale - 1).clamp(0, 1);
    final parts = _showsPython ? _smallestHeightWithPython : _smallestHeight;
    final smallest = parts + forLargeText + MediaQuery.paddingOf(context).vertical;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: SizedBox(
                height: box.maxHeight + max(0, smallest - height),
                child: _aboveRunBar(context, max(height, smallest)),
              ),
            ),
          ),
        ),
        if (!_showsPython)
          ColoredBox(
            color: AppColors.white,
            child: SafeArea(top: false, child: _runBar()),
          ),
      ],
    );
  }

  /// For a screen of [height], with the run bar.
  Widget _aboveRunBar(BuildContext context, double height) => Column(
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
      Expanded(child: _work(context, pythonShare: _pythonShare)),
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
        Expanded(flex: 11, child: _work(context, pythonShare: _pythonShareWide)),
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
    onHint: _run.state == RunState.solved ? null : _openHints,
    isHintReady: _hints.glows,
  );

  Widget _map() => WorkshopView(
    key: _workshopKey,
    controller: _workshop,
    art: _art,
    describe: (context, scene) => describeRoom(AppText.of(context), NumberStyleScope.of(context), scene),
  );

  Widget _runBar() => RunBar(key: _runBarKey, run: _run, editor: _editor, art: _art);

  /// The program, and below it Python, a message, or the tools and palette.
  Widget _work(BuildContext context, {required double pythonShare}) {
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
                      constraints: BoxConstraints(maxHeight: box.maxHeight * pythonShare),
                      child: _python(context),
                    )
                  else if (message != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight * _messageShare),
                      child: ColoredBox(
                        color: AppColors.bench,
                        child: MessageCard(message: message, spoken: _spoken(context, message), art: _art),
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
}
