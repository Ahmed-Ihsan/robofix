import 'dart:async';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:robot_world/robot_world.dart';

import '../../l10n/app_text.dart';
import '../../progress/bolt_speed.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import '../level/hint_panel.dart';
import '../level/level_header.dart';
import '../level/level_messages.dart';
import '../level/message_card.dart';
import '../level/room_description.dart';
import '../level/story_sheet.dart';
import '../shared/short_window.dart';
import 'predict_controller.dart';

/// A level where the player taps the tile on which Bolt will stop.
class PredictScreen extends StatefulWidget {
  const PredictScreen({
    required this.content,
    required this.level,
    required this.number,
    required this.onBack,
    this.onSolved,
    this.onFinished,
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
  final BoltSpeed speed;
  final bool showsStory;

  /// How many hints the player opened before.
  final int hintsShown;

  /// Hears how many hints are open now.
  final ValueChanged<int>? onHintShown;

  /// Goes on without solving this level. Null after the last one.
  final VoidCallback? onSkip;
  final VoidCallback onBack;

  /// Called as soon as every round is right.
  final VoidCallback? onSolved;

  /// Called when the player goes on after the last round.
  final VoidCallback? onFinished;

  @override
  State<PredictScreen> createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  static const _twoColumns = 560.0;
  static const _pythonShare = 0.6;
  static const _messageShare = 0.5;

  /// For the header, tiles of [_tile] and three blocks of the program.
  static const _smallestHeight = 460.0;
  static const _roomForLargeText = 140.0;
  static const _tile = 48.0;
  static const _bigTile = 56.0;

  /// From this height on, there is room for bigger tiles.
  static const _heightForBigTiles = 680.0;

  final _mapKey = GlobalKey();
  final _programKey = GlobalKey();
  final _workshop = WorkshopController();
  late final _hints = HintTracker(shown: widget.hintsShown);
  PredictState _lastState = PredictState.choosing;
  late final PredictController _game;
  late final AppLifecycleListener _lifecycle;
  bool _showsPython = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _game = PredictController(level: widget.level, workshop: _workshop, speed: widget.speed)..addListener(_followGame);
    _lifecycle = AppLifecycleListener(onHide: _game.interrupt);
    if (widget.showsStory) WidgetsBinding.instance.addPostFrameCallback((_) => _tellStory());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _workshop.lessMovement = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _game.dispose();
    _workshop.dispose();
    super.dispose();
  }

  void _tellStory() {
    if (mounted) unawaited(showStory(context, content: widget.content, number: widget.number));
  }

  void _followGame() {
    final state = _game.state;
    if (state == PredictState.wrong && _lastState != PredictState.wrong) _hints.recordFailure();
    _lastState = state;
    if (_game.isSolved && !_isSaved) {
      _isSaved = true;
      widget.onSolved?.call();
    }
    if (_game.state == PredictState.complete) widget.onFinished?.call();
  }

  Future<void> _openHints() async {
    if (!ModalRoute.of(context)!.isCurrent) return;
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
    if (choice case TryHint(visual: RobotAtHint())) _game.showHint();
    if (choice is SkipLevel) widget.onSkip?.call();
  }

  void _setPython({required bool isShown}) => setState(() => _showsPython = isShown);

  void _check() {
    _setPython(isShown: false);
    _game.check();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_showsPython,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _setPython(isShown: false);
    },
    child: Scaffold(
      backgroundColor: AppColors.cobalt,
      body: ListenableBuilder(
        listenable: _game,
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
    final tile = height < _heightForBigTiles ? _tile : _bigTile;
    return Column(
      children: [
        Expanded(
          child: ScrollsWhenShort(
            smallest: _smallestHeight + _roomForLargeText * (textScale - 1).clamp(0, 1),
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      _header(context),
                      if (!_showsPython) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), child: _map(tile)),
                    ],
                  ),
                ),
                Expanded(child: _work(context)),
              ],
            ),
          ),
        ),
        ColoredBox(
          color: AppColors.white,
          child: SafeArea(top: false, child: _button(context)),
        ),
      ],
    );
  }

  Widget _wide(BuildContext context) => SafeArea(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            children: [
              _header(context),
              Expanded(
                child: Center(
                  child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), child: _map(_bigTile)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(child: _work(context)),
              ColoredBox(color: AppColors.white, child: _button(context)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _header(BuildContext context) => LevelHeader(
    art: widget.content.art,
    number: widget.number,
    title: widget.content.text(widget.number, Localizations.localeOf(context)).title,
    onBack: () => _showsPython ? _setPython(isShown: false) : widget.onBack(),
    hasStartOver: false,
    onPython: _game.state == PredictState.choosing && !_showsPython ? () => _setPython(isShown: true) : null,
    onHint: _game.state == PredictState.playing ? null : _openHints,
    isHintReady: _hints.glows,
  );

  Widget _map(double tile) => WorkshopView(
    key: _mapKey,
    controller: _workshop,
    art: widget.content.art,
    maxTile: tile,
    describe: (context, scene) => describeRoom(AppText.of(context), NumberStyleScope.of(context), scene),
    onTile: _game.pick,
    describeTile: _describeTile,
  );

  String _describeTile(BuildContext context, Tile tile) =>
      fill(AppText.of(context).a11yTile, {'n': tile.x + 1, 'row': tile.y + 1}, NumberStyleScope.of(context));

  /// The question or its answer, the program, and Python below it.
  Widget _work(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: ColoredBox(
        color: AppColors.bench,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_showsPython)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * _messageShare),
                child: _question(context),
              ),
            Expanded(
              child: ProgramView(key: _programKey, controller: _game.editor, theme: widget.content.editorTheme),
            ),
            if (_showsPython)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * _pythonShare),
                child: _python(context),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _question(BuildContext context) {
    final text = AppText.of(context);
    final round = fill(text.roundOf, {'n': _game.round, 'total': _game.total}, NumberStyleScope.of(context));
    final result = switch (_game.state) {
      PredictState.choosing || PredictState.playing => null,
      PredictState.right || PredictState.complete => LevelMessage(text.predictRight, isGood: true),
      PredictState.wrong => LevelMessage(text.predictWrong),
    };
    if (result != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: MessageCard(message: result, spoken: result.text, art: widget.content.art),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(round, style: const TextStyle(fontSize: 14, color: AppColors.soft)),
            Text(text.predictQuestion, style: _questionStyle),
          ],
        ),
      ),
    );
  }

  static const _questionStyle = TextStyle(
    fontFamily: titleFamily,
    fontFamilyFallback: titleFallback,
    fontSize: 19,
    fontWeight: FontWeight.w800,
  );

  Widget _python(BuildContext context) => CodePanel(
    controller: _game.editor,
    theme: widget.content.editorTheme,
    emitters: mvpLibrary.emitters,
    showsMeanings: Localizations.localeOf(context).languageCode == 'ar',
    onClose: () => _setPython(isShown: false),
  );

  Widget _button(BuildContext context) {
    final text = AppText.of(context);
    final isAnswered = _game.state == PredictState.right || _game.state == PredictState.wrong;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: isAnswered
          ? MainButton(label: text.continueLabel, onPressed: _game.goOn)
          : MainButton(
              label: text.checkAnswer,
              onPressed: _game.state == PredictState.choosing && _game.picked != null ? _check : null,
            ),
    );
  }
}
