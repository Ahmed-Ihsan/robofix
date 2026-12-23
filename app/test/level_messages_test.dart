import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/screens/level/level_messages.dart';
import 'package:robofix/theme/number_style.dart';

void main() {
  const western = NumberStyle.western;
  late AppText english;
  late AppText arabic;
  setUpAll(() async {
    english = await AppText.delegate.load(const Locale('en'));
    arabic = await AppText.delegate.load(const Locale('ar'));
  });

  String failure(AppText text, FailureMessage message, {int room = 0, int? left, NumberStyle style = western}) =>
      failureText(text, style, LevelFailure(message, room: room, repairsLeft: left));

  test('each failure has the words of the specification', () {
    expect(failure(english, FailureMessage.bumped), 'Bump! Something is in the way here.');
    expect(failure(english, FailureMessage.nothingToRepair), 'Nothing to repair here. Check where Bolt is standing.');
    expect(failure(english, FailureMessage.repairsLeft, left: 1), 'Good try! One machine still needs fixing.');
    expect(failure(english, FailureMessage.repairsLeft, left: 2), 'Good try! 2 machines still need fixing.');
    expect(failure(english, FailureMessage.notAtDock), 'Everything works! Now bring Bolt to the dock.');
    expect(failure(english, FailureMessage.otherRoom, room: 1), 'It works in room 1. Now make it work in room 2 too.');
    expect(failure(english, FailureMessage.tooManySteps), 'Bolt is going round in circles! Check your loop.');
    expect(
      failure(english, FailureMessage.internalError),
      'Something went wrong with this block. Your program is safe.',
    );
  });

  test('Arabic numbers and grammar', () {
    expect(failure(arabic, FailureMessage.repairsLeft, left: 2), contains('آلتان'));
    expect(failure(arabic, FailureMessage.repairsLeft, left: 3), contains('3 آلات'));
    expect(failure(arabic, FailureMessage.repairsLeft, left: 3, style: NumberStyle.arabic), contains('٣ آلات'));
    expect(
      failure(arabic, FailureMessage.otherRoom, room: 1, style: NumberStyle.arabic),
      allOf(contains('الغرفة ١'), contains('الغرفة ٢')),
    );
  });

  test('issues and limits', () {
    expect(issueText(english, IssueKind.emptyProgram), 'Add a block first.');
    expect(issueText(english, IssueKind.emptyCondition), 'This If needs a condition.');
    expect(issueText(english, IssueKind.notAllowed), "This block can't be used in this level.");
    expect(refusalText(english, western, EditRefusal.tooManyBlocks, maxBlocks: 3), 'This level has room for 3 blocks.');
    expect(refusalText(arabic, NumberStyle.arabic, EditRefusal.tooManyBlocks, maxBlocks: 3), contains('٣'));
    expect(refusalText(english, western, EditRefusal.tooDeep), "Blocks can't go any deeper here.");
    expect(refusalText(english, western, EditRefusal.notFound), isNull);
  });

  test('no message shows an empty place', () {
    for (final text in [english, arabic]) {
      for (final style in NumberStyle.values) {
        final messages = [
          for (final message in FailureMessage.values) failure(text, message, room: 1, left: 2, style: style),
          for (final kind in IssueKind.values) issueText(text, kind),
          for (final refusal in EditRefusal.values) ?refusalText(text, style, refusal, maxBlocks: 6),
          roomPassedText(text, style, 0),
        ];
        for (final message in messages) {
          expect(message, isNot(contains('[')));
          expect(message.trim(), isNotEmpty);
        }
      }
    }
  });
}
