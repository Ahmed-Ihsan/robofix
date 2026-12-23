import 'dart:async';

import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;
import 'package:program_model/program_model.dart';

import '../progress/draft_reader.dart';
import '../progress/progress_store.dart';
import '../screens/complete/level_complete.dart';
import '../screens/complete/world_complete.dart';
import '../screens/level/level_screen.dart';
import '../screens/predict/predict_screen.dart';
import '../wiring/game_content.dart';

/// Opens levels and decides what comes after each.
///
/// A page that is not on top any more can ask for nothing. That makes quick
/// taps on one or several buttons do a single thing.
final class LevelFlow {
  LevelFlow({required this.content, required this.progress});

  final GameContent content;
  final ProgressStore progress;

  /// The last level that could not be opened, for the page with the levels.
  final damaged = ValueNotifier<int?>(null);

  bool _isLoading = false;

  /// Opens a level over the page of [context], or in place of it if that page
  /// is a level or came after one. The page [below] is put under the level, for
  /// Back.
  Future<void> open(BuildContext context, int number, {bool isReplay = false, Route<void>? below}) async {
    final from = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    if (_isLoading || !from.isCurrent) return;
    damaged.value = null;
    _isLoading = true;
    final Level level;
    try {
      level = await content.level(number);
    } on FormatException {
      damaged.value = number;
      if (from is _FlowRoute && from.isCurrent) navigator.pop();
      if (below != null && from.isCurrent) unawaited(navigator.push(below));
      return;
    } finally {
      _isLoading = false;
    }
    if (!from.isCurrent) return;
    if (below != null) unawaited(navigator.push(below));
    _show(navigator, from, _levelRoute(level, number, isReplay: isReplay));
  }

  void _show(NavigatorState navigator, Route<Object?> from, _FlowRoute route) =>
      unawaited(from is _FlowRoute ? navigator.pushReplacement<void, void>(route) : navigator.push<void>(route));

  void _goBack(BuildContext context) {
    if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
  }

  _FlowRoute _levelRoute(Level level, int number, {required bool isReplay}) {
    final draft = isReplay ? null : readDraft(level, progress.level(level.id).draft);
    int? tidyBlocks;
    var after = AfterLevel.nothing;

    /// A level where nothing is built has no [program].
    void save([Program? program]) {
      final blocks = program == null ? 0 : mvpLibrary.specs.countStatements(program);
      final isTidy = program != null && blocks <= (level.tidyBlocks ?? 0);
      final wasWorldDone = progress.isWorldDone;
      progress.solve(level.id, isTidy: isTidy);
      tidyBlocks = isTidy ? blocks : null;
      after = _after(number, hasJustDoneWorld: progress.isWorldDone && !wasWorldDone);
    }

    void finish(BuildContext context) {
      final route = ModalRoute.of(context)!;
      if (!route.isCurrent) return;
      _show(Navigator.of(context), route, _completeRoute(number, tidyBlocks: tidyBlocks, after: after));
    }

    if (level.task == TaskType.predict) {
      return _FlowRoute(
        (context) => PredictScreen(
          content: content,
          level: level,
          number: number,
          speed: progress.settings.speed,
          showsStory: !isReplay,
          hintsShown: progress.level(level.id).hintsShown,
          onHintShown: (shown) => progress.setHints(level.id, shown),
          onSkip: _isLast(number) ? null : () => _skip(context, level, number),
          onBack: () => _goBack(context),
          onSolved: save,
          onFinished: () => finish(context),
        ),
      );
    }
    return _FlowRoute(
      (context) => LevelScreen(
        content: content,
        level: level,
        number: number,
        program: draft,
        speed: progress.settings.speed,
        showsStory: draft == null && !isReplay,
        hintsShown: progress.level(level.id).hintsShown,
        onHintShown: (shown) => progress.setHints(level.id, shown),
        onSkip: _isLast(number) ? null : () => _skip(context, level, number),
        onBack: () => _goBack(context),
        onProgram: (program) => progress.setDraft(level.id, program == level.starter ? null : program),
        onSolved: save,
        onFinished: () => finish(context),
      ),
    );
  }

  AfterLevel _after(int number, {required bool hasJustDoneWorld}) {
    final isLast = _isLast(number);
    if (hasJustDoneWorld || (isLast && progress.isWorldDone)) return AfterLevel.worldComplete;
    return isLast ? AfterLevel.nothing : AfterLevel.nextLevel;
  }

  _FlowRoute _completeRoute(int number, {required int? tidyBlocks, required AfterLevel after}) => _FlowRoute(
    (context) => LevelComplete(
      content: content,
      number: number,
      tidyBlocks: tidyBlocks,
      after: after,
      onContinue: () => switch (after) {
        AfterLevel.nextLevel => unawaited(open(context, _next(number))),
        AfterLevel.worldComplete => _completeWorld(context),
        AfterLevel.nothing => null,
      },
      onReplay: () => unawaited(open(context, number, isReplay: true)),
      onMap: () => _goBack(context),
    ),
  );

  void _skip(BuildContext context, Level level, int number) {
    // A level that is fixed already is only left.
    if (!progress.level(level.id).isDone) progress.skip(level.id);
    unawaited(open(context, _next(number)));
  }

  bool _isLast(int number) => number == GameContent.levels.last;

  int _next(int number) => GameContent.levels[GameContent.levels.indexOf(number) + 1];

  void _completeWorld(BuildContext context) {
    final route = ModalRoute.of(context)!;
    if (!route.isCurrent) return;
    _show(
      Navigator.of(context),
      route,
      _FlowRoute((context) => WorldComplete(content: content, onMap: () => _goBack(context))),
    );
  }
}

/// A level, or a page that came after one.
class _FlowRoute extends MaterialPageRoute<void> {
  _FlowRoute(WidgetBuilder builder) : super(builder: builder);
}
