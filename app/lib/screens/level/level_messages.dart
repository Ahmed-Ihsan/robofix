import 'package:block_editor/block_editor.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';

import '../../l10n/app_text.dart';
import '../../theme/number_style.dart';
import 'run_controller.dart';

/// What the player should read now.
final class LevelMessage {
  const LevelMessage(this.text, {this.isGood = false, this.nodeId});

  final String text;
  final bool isGood;

  /// The block the message is about.
  final String? nodeId;
}

/// The most important message, or null if there is nothing to say.
LevelMessage? levelMessage(
  AppText text,
  NumberStyle style, {
  required RunController run,
  required EditorController editor,
}) {
  switch (run.state) {
    case RunState.failed:
      return LevelMessage(failureText(text, style, run.failure!), nodeId: run.failure!.nodeId);
    case RunState.solved:
      return LevelMessage(text.fixed, isGood: true);
    case RunState.running || RunState.paused:
      final passed = run.passedRoom;
      return passed == null ? null : LevelMessage(roomPassedText(text, style, passed), isGood: true);
    case RunState.editing:
      // A new issue clears an old refusal, so a refusal is always newer.
      final refusal = editor.refusal;
      final refused = refusal == null ? null : refusalText(text, style, refusal, maxBlocks: run.level.maxBlocks ?? 0);
      if (refused != null) return LevelMessage(refused);
      final issue = run.issue;
      return issue == null ? null : LevelMessage(issueText(text, issue.kind), nodeId: issue.nodeId);
  }
}

String failureText(AppText text, NumberStyle style, LevelFailure failure) => switch (failure.message) {
  FailureMessage.tooManySteps => text.failTooManySteps,
  FailureMessage.internalError => text.failUnknown,
  FailureMessage.otherRoom => fill(text.failOtherRoom, {'passed': failure.room, 'n': failure.room + 1}, style),
  FailureMessage.bumped => text.failBumped,
  FailureMessage.nothingToRepair => text.failNothingToRepair,
  FailureMessage.repairsLeft => fill(text.failRepairsLeft(failure.repairsLeft!), {'n': failure.repairsLeft!}, style),
  FailureMessage.notAtDock => text.failNotAtDock,
};

/// [room] counts from 0, and the text from 1.
String roomPassedText(AppText text, NumberStyle style, int room) =>
    fill(text.roomWorks, {'n': room + 1, 'next': room + 2}, style);

String issueText(AppText text, IssueKind kind) => switch (kind) {
  IssueKind.emptyProgram => text.issueEmptyProgram,
  IssueKind.emptyCondition => text.issueEmptyCondition,
  IssueKind.notAllowed => text.issueNotAllowed,
  IssueKind.unknownBlock || IssueKind.badField || IssueKind.wrongKind => text.failUnknown,
};

/// Null for refusals that a tap cannot cause.
String? refusalText(AppText text, NumberStyle style, EditRefusal refusal, {int maxBlocks = 0}) => switch (refusal) {
  EditRefusal.tooManyBlocks => fill(text.limitBlocks, {'n': maxBlocks}, style),
  EditRefusal.tooDeep => text.limitDepth,
  EditRefusal.notFound || EditRefusal.intoItself || EditRefusal.wrongKind || EditRefusal.badValue => null,
};
