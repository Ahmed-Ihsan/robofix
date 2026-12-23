import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/progress/bolt_speed.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/progress/progress_json.dart';
import 'package:robofix/screens/level/level_screen.dart';
import 'package:robofix/screens/settings/settings_screen.dart';
import 'package:robofix/screens/shared/app_sheet.dart';
import 'package:robofix/screens/shared/setting_row.dart';
import 'package:robofix/screens/start/start_screen.dart';
import 'package:robofix/screens/station_map/map_place.dart';
import 'package:robofix/screens/station_map/station_map.dart';
import 'package:robofix/theme/number_style.dart';

import 'progress/fake_storage.dart';
import 'support/app.dart';
import 'support/levels.dart';
import 'support/play.dart';

/// The settings in the whole app.
void main() {
  late FakeStorage storage;
  setUp(() => storage = FakeStorage());

  Settings saved() => progressFromText(storage.save!).settings;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester, {String language = 'en', Size size = const Size(360, 740)}) async {
    await openApp(tester, storage: storage, language: language, size: size);
    await tester.tap(find.byTooltip(language == 'ar' ? 'الإعدادات' : 'Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  String languageOf(WidgetTester tester) =>
      Localizations.localeOf(tester.element(find.byType(SettingsScreen))).languageCode;

  testWidgets('the language changes at once, on the same page', (tester) async {
    await openSettings(tester);
    await tap(tester, 'Language');
    await tap(tester, 'العربية');
    expect(find.byType(AppSheet), findsNothing);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.rtl);
    await tester.pump(const Duration(seconds: 1));
    expect(saved().language, 'ar');
  });

  testWidgets('the phone decides the language until one is chosen', (tester) async {
    await openSettings(tester);
    void phoneSpeaks(String language) => tester.platformDispatcher.localesTestValue = [Locale(language)];
    phoneSpeaks('ar');
    await tester.pumpAndSettle();
    expect(languageOf(tester), 'ar');
    phoneSpeaks('fr');
    await tester.pumpAndSettle();
    expect(languageOf(tester), 'en');
    await tap(tester, 'Language');
    await tap(tester, 'English');
    phoneSpeaks('ar');
    await tester.pumpAndSettle();
    expect(languageOf(tester), 'en');
    await tap(tester, 'Language');
    await tap(tester, 'Same as phone');
    expect(languageOf(tester), 'ar');
  });

  testWidgets('Arabic numbers are only for Arabic, and never in Python', (tester) async {
    storage.texts[FakeStorage.saveKey] = progressToText(withSolution(fixedUpTo(7), 8));
    await openSettings(tester);
    expect(find.text('Number style'), findsNothing);
    await tap(tester, 'Language');
    await tap(tester, 'العربية');
    await tap(tester, '123');
    await tap(tester, '١٢٣');
    expect(saved().numberStyle, NumberStyle.arabic);
    await back(tester);
    await tapAndLoad(tester, find.text('لنبدأ'));
    expect(find.descendant(of: find.byType(MapPlace), matching: find.text('٣')), findsOneWidget);
    expect(find.descendant(of: find.byType(MapPlace), matching: find.text('3')), findsNothing);
    await openLevelNumber(tester, 8);
    expect(find.text('المستوى ٨'), findsOneWidget);
    final player = Player(tester);
    expect(find.text('٦'), findsOneWidget);
    await tester.tap(find.byTooltip(player.text.showPython));
    await tester.pumpAndSettle();
    expect(find.textContaining('range(6)', findRichText: true), findsOneWidget);
    await back(tester);
    await back(tester);

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tap(tester, 'اللغة');
    await tap(tester, 'English');
    await back(tester);
    expect(find.descendant(of: find.byType(MapPlace), matching: find.text('3')), findsOneWidget);
  });

  testWidgets('Bolt gets faster', (tester) async {
    await openSettings(tester);
    await tap(tester, "Bolt's speed");
    await tap(tester, 'Fast');
    expect(find.text('Fast'), findsOneWidget);
    await back(tester);
    await openLevelNumber(tester, 1);
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).speed.command, const Duration(milliseconds: 180));
  });

  testWidgets('less movement here or on the phone', (tester) async {
    await openSettings(tester);
    bool isStill() => MediaQuery.disableAnimationsOf(tester.element(find.byType(SettingsScreen)));
    expect(isStill(), isFalse);
    await tap(tester, 'Less movement');
    expect((isStill(), saved().lessMovement), (true, true));
    await tap(tester, 'Less movement');
    expect((isStill(), saved().lessMovement), (false, false));
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpAndSettle();
    expect((isStill(), saved().lessMovement), (true, false));
  });

  testWidgets('every setting is kept', (tester) async {
    await openSettings(tester, language: 'ar');
    await tap(tester, 'اللغة');
    await tap(tester, 'العربية');
    await tap(tester, '123');
    await tap(tester, '١٢٣');
    await tester.tap(find.byType(SwitchRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SettingRow).first);
    await tester.pumpAndSettle();
    await tap(tester, 'بطيئة');
    await tester.pump(const Duration(seconds: 1));
    await openSettings(tester, language: 'ar');
    final now = tester.widget<SettingsScreen>(find.byType(SettingsScreen)).progress.settings;
    expect(
      (now.speed, now.lessMovement, now.language, now.numberStyle),
      (BoltSpeed.slow, true, 'ar', NumberStyle.arabic),
    );
  });

  group('erasing', () {
    setUp(() {
      final progress = fixedUpTo(3)
          .withLevel(idOf(4), LevelProgress(draft: draftOf([move('a')])))
          .withSettings(const Settings(speed: BoltSpeed.slow));
      storage.texts[FakeStorage.saveKey] = progressToText(progress);
      storage.texts[FakeStorage.damagedKey] = 'old';
    });

    testWidgets('happens only with Erase', (tester) async {
      await openSettings(tester);
      final before = storage.save;
      for (final leave in <Future<void> Function()>[
        () => tap(tester, 'Cancel'),
        () => back(tester),
        () async {
          await tester.tapAt(const Offset(180, 20));
          await tester.pumpAndSettle();
        },
      ]) {
        await tap(tester, 'Erase progress');
        expect(find.text('Erase all progress?'), findsOneWidget);
        await leave();
        expect(find.byType(AppSheet), findsNothing);
        expect(find.byType(SettingsScreen), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(storage.save, before);
      }
      await tap(tester, 'Erase progress');
      await tap(tester, 'Erase');
      expect(find.byType(StartScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);
      expect(progressFromText(storage.save!).levels, isEmpty);
      expect(saved().speed, BoltSpeed.slow);
      expect(storage.texts[FakeStorage.damagedKey], isNull);
      await tapAndLoad(tester, find.text('Play'));
      expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).number, 1);
      await closeTheStory(tester);
      await back(tester);
      final open = tester.widgetList<MapPlace>(find.byType(MapPlace)).where((place) => place.look != PlaceLook.locked);
      expect(open.map((place) => place.number), [1]);
    });

    testWidgets('from the map, just after an edit', (tester) async {
      await openApp(tester, storage: storage);
      await openLevelNumber(tester, 4);
      await tester.tap(find.byKey(const ValueKey('tile robot.move')));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.byTooltip('Back'));
      await tester.pump(const Duration(milliseconds: 20));
      // The page is still leaving. The draft is not saved yet.
      await tester.pump(const Duration(milliseconds: 320));
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tap(tester, 'Erase progress');
      await tap(tester, 'Erase');
      await tester.pump(const Duration(seconds: 2));
      expect(progressFromText(storage.save!).levels, isEmpty);
      expect(find.byType(StationMap), findsNothing);
    });
  });

  testWidgets('a screen reader hears each value', (tester) async {
    final semantics = tester.ensureSemantics();
    await openSettings(tester);
    expect(
      tester.getSemantics(find.byType(SettingRow).first),
      isSemantics(label: "Bolt's speed", value: 'Normal', isButton: true, hasTapAction: true),
    );
    Matcher less({required bool isOn}) =>
        isSemantics(label: 'Less movement', hasToggledState: true, isToggled: isOn, hasTapAction: true);
    expect(tester.getSemantics(find.byType(SwitchRow)), less(isOn: false));
    await tap(tester, 'Less movement');
    expect(tester.getSemantics(find.byType(SwitchRow)), less(isOn: true));
    await tap(tester, 'Language');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Same as phone').last),
      isSemantics(hasCheckedState: true, isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    semantics.dispose();
  });

  testWidgets('the clock and battery are dark on white, and light again on blue', (tester) async {
    await openSettings(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
    await back(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('quick taps open one sheet and one page', (tester) async {
    await openApp(tester);
    final gear = tester.getCenter(find.byTooltip('Settings'));
    await tester.tapAt(gear);
    await tester.tapAt(gear);
    await tester.pumpAndSettle();
    final row = tester.getCenter(find.text('Language'));
    await tester.tapAt(row);
    await tester.tapAt(row);
    await tester.pumpAndSettle();
    final cancel = tester.getCenter(find.text('Cancel'));
    await tester.tapAt(cancel);
    await tester.tapAt(cancel);
    await tester.pumpAndSettle();
    expect(find.byType(AppSheet), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await back(tester);
    expect(find.byType(StartScreen), findsOneWidget);
  });

  for (final (size, scale) in const [(Size(320, 640), 2.0), (Size(740, 360), 1.0)]) {
    testWidgets('everything can be reached at $size and $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final language in ['en', 'ar']) {
        await openSettings(tester, language: language, size: size);
        for (final row in [...find.byType(SettingRow).evaluate(), ...find.byType(SwitchRow).evaluate()]) {
          expect(row.size!.height, greaterThanOrEqualTo(48));
        }
        final count = find.byType(SettingRow).evaluate().length;
        for (var i = 0; i < count; i++) {
          final row = find.byType(SettingRow).at(i);
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          await tester.tap(row);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await back(tester);
          expect(find.byType(SettingsScreen), findsOneWidget);
        }
      }
    });
  }
}
