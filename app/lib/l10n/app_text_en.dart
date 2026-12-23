// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_text.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextEn extends AppText {
  AppTextEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RoboFix';

  @override
  String get tagline => 'Fix the station. Learn to code.';

  @override
  String get play => 'Play';

  @override
  String get start => 'Start';

  @override
  String get settings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get stationName => 'Repair Station';

  @override
  String get stationMap => 'Station map';

  @override
  String get playLevel => 'Play level [n]';

  @override
  String get levelNumber => 'Level [n]';

  @override
  String get levelWithTitle => 'Level [n]: [title]';

  @override
  String get levelLocked => 'Level [n], locked';

  @override
  String get levelDone => 'Level [n], fixed';

  @override
  String get room => 'Room [n]';

  @override
  String get run => 'Run';

  @override
  String get step => 'Step';

  @override
  String get reset => 'Reset';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get startOver => 'Start over';

  @override
  String get hint => 'Hint';

  @override
  String get showPython => 'Show Python';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get copy => 'Copy';

  @override
  String get delete => 'Delete';

  @override
  String get dropToDelete => 'Drop here to delete';

  @override
  String get howMany => 'How many times?';

  @override
  String get conditionTitle => 'If what is true?';

  @override
  String get conditionEmpty => 'choose one';

  @override
  String get cancel => 'Cancel';

  @override
  String get predictQuestion => 'Where will Bolt stop?';

  @override
  String get checkAnswer => 'Check my answer';

  @override
  String get predictRight => 'Yes! Bolt stops here.';

  @override
  String get predictWrong => 'Bolt stopped somewhere else. Watch the path again.';

  @override
  String get roundOf => 'Round [n] of [total]';

  @override
  String get hintOf => 'Hint [n] of [total]';

  @override
  String get biggerHint => 'Bigger hint';

  @override
  String get tryIt => 'Try it';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get pythonTitle => 'Your program in Python';

  @override
  String get backToBlocks => 'Back to blocks';

  @override
  String get fixed => 'Fixed!';

  @override
  String tidyCode(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Tidy code: [n] blocks');
    return '$_temp0';
  }

  @override
  String get nextLevel => 'Next level';

  @override
  String get replay => 'Replay';

  @override
  String get roomWorks => 'Room [n] works. Now room [next].';

  @override
  String get worldDone => 'Station restored';

  @override
  String get worldDoneBody =>
      'You can put steps in order, find bugs, use loops and make decisions. More worlds are planned.';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get music => 'Music';

  @override
  String get speed => 'Bolt\'s speed';

  @override
  String get speedSlow => 'Slow';

  @override
  String get speedNormal => 'Normal';

  @override
  String get speedFast => 'Fast';

  @override
  String get lessMovement => 'Less movement';

  @override
  String get language => 'Language';

  @override
  String get languagePhone => 'Same as phone';

  @override
  String get numberStyle => 'Number style';

  @override
  String get eraseProgress => 'Erase progress';

  @override
  String get eraseTitle => 'Erase all progress?';

  @override
  String get eraseBody => 'Every level will be locked again. This cannot be undone.';

  @override
  String get erase => 'Erase';

  @override
  String get forParents => 'For parents';

  @override
  String get parentsLearnTitle => 'What your child learns';

  @override
  String get parentsLearnBody =>
      'Putting steps in order, finding mistakes, using loops, and making decisions with if and else.';

  @override
  String get parentsPrivacyTitle => 'Privacy';

  @override
  String get parentsPrivacyBody =>
      'RoboFix works offline. It has no accounts, ads or tracking. Progress stays on this device.';

  @override
  String get parentsHelpTitle => 'How to help';

  @override
  String get parentsHelpBody => 'Ask: “What did you expect Bolt to do? What did it do instead?”';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactUs => 'Contact us';

  @override
  String get licences => 'Licences';

  @override
  String get gateTitle => 'Ask a grown-up';

  @override
  String get gateBody => 'This opens a page outside RoboFix. Answer to continue.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get gateWrong => 'That is not the answer. Here is a new question.';

  @override
  String get linkFailed => 'This link could not be opened. The address is [address].';

  @override
  String get failBumped => 'Bump! Something is in the way here.';

  @override
  String get failNothingToRepair => 'Nothing to repair here. Check where Bolt is standing.';

  @override
  String failRepairsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Good try! [n] machines still need fixing.',
      one: 'Good try! One machine still needs fixing.',
    );
    return '$_temp0';
  }

  @override
  String get failNotAtDock => 'Everything works! Now bring Bolt to the dock.';

  @override
  String get failOtherRoom => 'It works in room [passed]. Now make it work in room [n] too.';

  @override
  String get failTooManySteps => 'Bolt is going round in circles! Check your loop.';

  @override
  String get failUnknown => 'Something went wrong with this block. Your program is safe.';

  @override
  String get issueEmptyProgram => 'Add a block first.';

  @override
  String get issueEmptyCondition => 'This If needs a condition.';

  @override
  String get issueNotAllowed => 'This block can\'t be used in this level.';

  @override
  String get limitBlocks => 'This level has room for [n] blocks.';

  @override
  String get limitDepth => 'Blocks can\'t go any deeper here.';

  @override
  String get levelBroken => 'This level can\'t open.';

  @override
  String get saveReset => 'Saved progress could not be read, so the game starts fresh.';

  @override
  String get blockMove => 'Move forward';

  @override
  String get blockTurnLeft => 'Turn left';

  @override
  String get blockTurnRight => 'Turn right';

  @override
  String get blockRepair => 'Repair';

  @override
  String blockRepeat(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Repeat [count] times',
      two: 'Repeat [count] times',
    );
    return '$_temp0';
  }

  @override
  String chipRepeat(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '[n]', two: '[n]');
    return '$_temp0';
  }

  @override
  String get blockIf => 'If [condition]';

  @override
  String get blockElse => 'Else';

  @override
  String get condOnBroken => 'on a broken machine';

  @override
  String get condPathAhead => 'path ahead is clear';

  @override
  String get condPathLeft => 'path on the left is clear';

  @override
  String get condPathRight => 'path on the right is clear';

  @override
  String get paletteMove => 'Move';

  @override
  String get paletteTurn => 'Turn';

  @override
  String get paletteRepair => 'Repair';

  @override
  String get paletteRepeat => 'Repeat';

  @override
  String get paletteIf => 'If';

  @override
  String get paletteIfElse => 'If/else';

  @override
  String get a11yBlock => '[label]. Block [n] of [total], level [depth]';

  @override
  String get meanMove => 'move forward';

  @override
  String get meanTurnLeft => 'turn left';

  @override
  String get meanTurnRight => 'turn right';

  @override
  String get meanRepair => 'repair the machine';

  @override
  String get meanIfOnBroken => 'if this machine is broken';

  @override
  String get meanIfPathAhead => 'if the path ahead is clear';

  @override
  String get meanIfPathLeft => 'if the path on the left is clear';

  @override
  String get meanIfPathRight => 'if the path on the right is clear';

  @override
  String get meanIfEmpty => 'if … (no condition yet)';

  @override
  String get meanElse => 'else';

  @override
  String get meanPass => 'nothing here yet';

  @override
  String get changeDirection => 'Change direction';

  @override
  String get a11yBolt => 'Bolt is in column [n], row [row], facing [direction]';

  @override
  String get a11yBroken => 'Broken machine in column [n], row [row]';

  @override
  String get a11yFixed => 'Working machine in column [n], row [row]';

  @override
  String get a11yDock => 'Charging dock in column [n], row [row]';

  @override
  String get a11yRoomDone => 'Room [n], done';

  @override
  String get a11yRunning => 'Running now';

  @override
  String get a11yProblem => 'Look at this block';

  @override
  String get a11yTidy => 'tidy code';

  @override
  String get a11yHintReady => 'Hint. A new hint can help';

  @override
  String get a11yTile => 'Column [n], row [row]';

  @override
  String get dirNorth => 'up';

  @override
  String get dirEast => 'right';

  @override
  String get dirSouth => 'down';

  @override
  String get dirWest => 'left';
}
