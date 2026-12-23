import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_text_ar.dart';
import 'app_text_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppText
/// returned by `AppText.of(context)`.
///
/// Applications need to include `AppText.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_text.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppText.localizationsDelegates,
///   supportedLocales: AppText.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppText.supportedLocales
/// property.
abstract class AppText {
  AppText(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ar')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RoboFix'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Fix the station. Learn to code.'**
  String get tagline;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @stationName.
  ///
  /// In en, this message translates to:
  /// **'Repair Station'**
  String get stationName;

  /// No description provided for @stationMap.
  ///
  /// In en, this message translates to:
  /// **'Station map'**
  String get stationMap;

  /// No description provided for @playLevel.
  ///
  /// In en, this message translates to:
  /// **'Play level [n]'**
  String get playLevel;

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level [n]'**
  String get levelNumber;

  /// No description provided for @levelWithTitle.
  ///
  /// In en, this message translates to:
  /// **'Level [n]: [title]'**
  String get levelWithTitle;

  /// No description provided for @levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Level [n], locked'**
  String get levelLocked;

  /// No description provided for @levelDone.
  ///
  /// In en, this message translates to:
  /// **'Level [n], fixed'**
  String get levelDone;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room [n]'**
  String get room;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @showPython.
  ///
  /// In en, this message translates to:
  /// **'Show Python'**
  String get showPython;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dropToDelete.
  ///
  /// In en, this message translates to:
  /// **'Drop here to delete'**
  String get dropToDelete;

  /// No description provided for @howMany.
  ///
  /// In en, this message translates to:
  /// **'How many times?'**
  String get howMany;

  /// No description provided for @conditionTitle.
  ///
  /// In en, this message translates to:
  /// **'If what is true?'**
  String get conditionTitle;

  /// No description provided for @conditionEmpty.
  ///
  /// In en, this message translates to:
  /// **'choose one'**
  String get conditionEmpty;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @predictQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where will Bolt stop?'**
  String get predictQuestion;

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check my answer'**
  String get checkAnswer;

  /// No description provided for @predictRight.
  ///
  /// In en, this message translates to:
  /// **'Yes! Bolt stops here.'**
  String get predictRight;

  /// No description provided for @predictWrong.
  ///
  /// In en, this message translates to:
  /// **'Bolt stopped somewhere else. Watch the path again.'**
  String get predictWrong;

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round [n] of [total]'**
  String get roundOf;

  /// No description provided for @hintOf.
  ///
  /// In en, this message translates to:
  /// **'Hint [n] of [total]'**
  String get hintOf;

  /// No description provided for @biggerHint.
  ///
  /// In en, this message translates to:
  /// **'Bigger hint'**
  String get biggerHint;

  /// No description provided for @tryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get tryIt;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @pythonTitle.
  ///
  /// In en, this message translates to:
  /// **'Your program in Python'**
  String get pythonTitle;

  /// No description provided for @backToBlocks.
  ///
  /// In en, this message translates to:
  /// **'Back to blocks'**
  String get backToBlocks;

  /// No description provided for @fixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed!'**
  String get fixed;

  /// No description provided for @tidyCode.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Tidy code: [n] blocks}}'**
  String tidyCode(int count);

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @roomWorks.
  ///
  /// In en, this message translates to:
  /// **'Room [n] works. Now room [next].'**
  String get roomWorks;

  /// No description provided for @worldDone.
  ///
  /// In en, this message translates to:
  /// **'Station restored'**
  String get worldDone;

  /// No description provided for @worldDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You can put steps in order, find bugs, use loops and make decisions. More worlds are planned.'**
  String get worldDoneBody;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Bolt\'s speed'**
  String get speed;

  /// No description provided for @speedSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get speedSlow;

  /// No description provided for @speedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get speedNormal;

  /// No description provided for @speedFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get speedFast;

  /// No description provided for @lessMovement.
  ///
  /// In en, this message translates to:
  /// **'Less movement'**
  String get lessMovement;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get languagePhone;

  /// No description provided for @numberStyle.
  ///
  /// In en, this message translates to:
  /// **'Number style'**
  String get numberStyle;

  /// No description provided for @eraseProgress.
  ///
  /// In en, this message translates to:
  /// **'Erase progress'**
  String get eraseProgress;

  /// No description provided for @eraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all progress?'**
  String get eraseTitle;

  /// No description provided for @eraseBody.
  ///
  /// In en, this message translates to:
  /// **'Every level will be locked again. This cannot be undone.'**
  String get eraseBody;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @forParents.
  ///
  /// In en, this message translates to:
  /// **'For parents'**
  String get forParents;

  /// No description provided for @parentsLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'What your child learns'**
  String get parentsLearnTitle;

  /// No description provided for @parentsLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Putting steps in order, finding mistakes, using loops, and making decisions with if and else.'**
  String get parentsLearnBody;

  /// No description provided for @parentsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get parentsPrivacyTitle;

  /// No description provided for @parentsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'RoboFix works offline. It has no accounts, ads or tracking. Progress stays on this device.'**
  String get parentsPrivacyBody;

  /// No description provided for @parentsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to help'**
  String get parentsHelpTitle;

  /// No description provided for @parentsHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Ask: “What did you expect Bolt to do? What did it do instead?”'**
  String get parentsHelpBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @gateTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get gateTitle;

  /// No description provided for @gateBody.
  ///
  /// In en, this message translates to:
  /// **'This opens a page outside RoboFix. Answer to continue.'**
  String get gateBody;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @gateWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not the answer. Here is a new question.'**
  String get gateWrong;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'This link could not be opened. The address is [address].'**
  String get linkFailed;

  /// No description provided for @failBumped.
  ///
  /// In en, this message translates to:
  /// **'Bump! Something is in the way here.'**
  String get failBumped;

  /// No description provided for @failNothingToRepair.
  ///
  /// In en, this message translates to:
  /// **'Nothing to repair here. Check where Bolt is standing.'**
  String get failNothingToRepair;

  /// No description provided for @failRepairsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Good try! One machine still needs fixing.} other{Good try! [n] machines still need fixing.}}'**
  String failRepairsLeft(int count);

  /// No description provided for @failNotAtDock.
  ///
  /// In en, this message translates to:
  /// **'Everything works! Now bring Bolt to the dock.'**
  String get failNotAtDock;

  /// No description provided for @failOtherRoom.
  ///
  /// In en, this message translates to:
  /// **'It works in room [passed]. Now make it work in room [n] too.'**
  String get failOtherRoom;

  /// No description provided for @failTooManySteps.
  ///
  /// In en, this message translates to:
  /// **'Bolt is going round in circles! Check your loop.'**
  String get failTooManySteps;

  /// No description provided for @failUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with this block. Your program is safe.'**
  String get failUnknown;

  /// No description provided for @issueEmptyProgram.
  ///
  /// In en, this message translates to:
  /// **'Add a block first.'**
  String get issueEmptyProgram;

  /// No description provided for @issueEmptyCondition.
  ///
  /// In en, this message translates to:
  /// **'This If needs a condition.'**
  String get issueEmptyCondition;

  /// No description provided for @issueNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This block can\'t be used in this level.'**
  String get issueNotAllowed;

  /// No description provided for @limitBlocks.
  ///
  /// In en, this message translates to:
  /// **'This level has room for [n] blocks.'**
  String get limitBlocks;

  /// No description provided for @limitDepth.
  ///
  /// In en, this message translates to:
  /// **'Blocks can\'t go any deeper here.'**
  String get limitDepth;

  /// No description provided for @levelBroken.
  ///
  /// In en, this message translates to:
  /// **'This level can\'t open.'**
  String get levelBroken;

  /// No description provided for @saveReset.
  ///
  /// In en, this message translates to:
  /// **'Saved progress could not be read, so the game starts fresh.'**
  String get saveReset;

  /// No description provided for @blockMove.
  ///
  /// In en, this message translates to:
  /// **'Move forward'**
  String get blockMove;

  /// No description provided for @blockTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get blockTurnLeft;

  /// No description provided for @blockTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get blockTurnRight;

  /// No description provided for @blockRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get blockRepair;

  /// No description provided for @blockRepeat.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =2{Repeat [count] times} other{Repeat [count] times}}'**
  String blockRepeat(int count);

  /// No description provided for @chipRepeat.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =2{[n]} other{[n]}}'**
  String chipRepeat(int count);

  /// No description provided for @blockIf.
  ///
  /// In en, this message translates to:
  /// **'If [condition]'**
  String get blockIf;

  /// No description provided for @blockElse.
  ///
  /// In en, this message translates to:
  /// **'Else'**
  String get blockElse;

  /// No description provided for @condOnBroken.
  ///
  /// In en, this message translates to:
  /// **'on a broken machine'**
  String get condOnBroken;

  /// No description provided for @condPathAhead.
  ///
  /// In en, this message translates to:
  /// **'path ahead is clear'**
  String get condPathAhead;

  /// No description provided for @condPathLeft.
  ///
  /// In en, this message translates to:
  /// **'path on the left is clear'**
  String get condPathLeft;

  /// No description provided for @condPathRight.
  ///
  /// In en, this message translates to:
  /// **'path on the right is clear'**
  String get condPathRight;

  /// No description provided for @paletteMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get paletteMove;

  /// No description provided for @paletteTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get paletteTurn;

  /// No description provided for @paletteRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get paletteRepair;

  /// No description provided for @paletteRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get paletteRepeat;

  /// No description provided for @paletteIf.
  ///
  /// In en, this message translates to:
  /// **'If'**
  String get paletteIf;

  /// No description provided for @paletteIfElse.
  ///
  /// In en, this message translates to:
  /// **'If/else'**
  String get paletteIfElse;

  /// No description provided for @a11yBlock.
  ///
  /// In en, this message translates to:
  /// **'[label]. Block [n] of [total], level [depth]'**
  String get a11yBlock;

  /// No description provided for @meanMove.
  ///
  /// In en, this message translates to:
  /// **'move forward'**
  String get meanMove;

  /// No description provided for @meanTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'turn left'**
  String get meanTurnLeft;

  /// No description provided for @meanTurnRight.
  ///
  /// In en, this message translates to:
  /// **'turn right'**
  String get meanTurnRight;

  /// No description provided for @meanRepair.
  ///
  /// In en, this message translates to:
  /// **'repair the machine'**
  String get meanRepair;

  /// No description provided for @meanIfOnBroken.
  ///
  /// In en, this message translates to:
  /// **'if this machine is broken'**
  String get meanIfOnBroken;

  /// No description provided for @meanIfPathAhead.
  ///
  /// In en, this message translates to:
  /// **'if the path ahead is clear'**
  String get meanIfPathAhead;

  /// No description provided for @meanIfPathLeft.
  ///
  /// In en, this message translates to:
  /// **'if the path on the left is clear'**
  String get meanIfPathLeft;

  /// No description provided for @meanIfPathRight.
  ///
  /// In en, this message translates to:
  /// **'if the path on the right is clear'**
  String get meanIfPathRight;

  /// No description provided for @meanIfEmpty.
  ///
  /// In en, this message translates to:
  /// **'if … (no condition yet)'**
  String get meanIfEmpty;

  /// No description provided for @meanElse.
  ///
  /// In en, this message translates to:
  /// **'else'**
  String get meanElse;

  /// No description provided for @meanPass.
  ///
  /// In en, this message translates to:
  /// **'nothing here yet'**
  String get meanPass;

  /// No description provided for @changeDirection.
  ///
  /// In en, this message translates to:
  /// **'Change direction'**
  String get changeDirection;

  /// No description provided for @a11yBolt.
  ///
  /// In en, this message translates to:
  /// **'Bolt is in column [n], row [row], facing [direction]'**
  String get a11yBolt;

  /// No description provided for @a11yBroken.
  ///
  /// In en, this message translates to:
  /// **'Broken machine in column [n], row [row]'**
  String get a11yBroken;

  /// No description provided for @a11yFixed.
  ///
  /// In en, this message translates to:
  /// **'Working machine in column [n], row [row]'**
  String get a11yFixed;

  /// No description provided for @a11yDock.
  ///
  /// In en, this message translates to:
  /// **'Charging dock in column [n], row [row]'**
  String get a11yDock;

  /// No description provided for @a11yRoomDone.
  ///
  /// In en, this message translates to:
  /// **'Room [n], done'**
  String get a11yRoomDone;

  /// No description provided for @a11yRunning.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get a11yRunning;

  /// No description provided for @a11yProblem.
  ///
  /// In en, this message translates to:
  /// **'Look at this block'**
  String get a11yProblem;

  /// No description provided for @a11yTidy.
  ///
  /// In en, this message translates to:
  /// **'tidy code'**
  String get a11yTidy;

  /// No description provided for @a11yHintReady.
  ///
  /// In en, this message translates to:
  /// **'Hint. A new hint can help'**
  String get a11yHintReady;

  /// No description provided for @a11yTile.
  ///
  /// In en, this message translates to:
  /// **'Column [n], row [row]'**
  String get a11yTile;

  /// No description provided for @dirNorth.
  ///
  /// In en, this message translates to:
  /// **'up'**
  String get dirNorth;

  /// No description provided for @dirEast.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get dirEast;

  /// No description provided for @dirSouth.
  ///
  /// In en, this message translates to:
  /// **'down'**
  String get dirSouth;

  /// No description provided for @dirWest.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get dirWest;
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  Future<AppText> load(Locale locale) {
    return SynchronousFuture<AppText>(lookupAppText(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextDelegate old) => false;
}

AppText lookupAppText(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppTextAr();
    case 'en':
      return AppTextEn();
  }

  throw FlutterError(
    'AppText.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
