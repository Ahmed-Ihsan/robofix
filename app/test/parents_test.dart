import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show LicensePage, SelectableText, TextField;
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/screens/parents/grown_up_check.dart';
import 'package:robofix/screens/parents/number_question.dart';
import 'package:robofix/screens/parents/parents_page.dart';
import 'package:robofix/theme/font_licences.dart';
import 'package:robofix/theme/main_button.dart';
import 'package:robofix/theme/number_style.dart';
import 'package:robofix/wiring/outside_links.dart';
import 'package:url_launcher/url_launcher.dart';

import 'support/app.dart';
import 'support/art.dart';

void main() {
  late VectorArt art;
  setUpAll(() async => art = await loadArt());

  final policy = Uri.parse('https://example.com/privacy2');
  final contact = Uri.parse('mailto:hello@example.com');
  late List<Uri> opened;
  late bool canOpen;
  setUp(() {
    opened = [];
    canOpen = true;
  });

  Future<AppText> open(
    WidgetTester tester, {
    String language = 'en',
    NumberStyle style = NumberStyle.western,
    Size size = const Size(360, 740),
    double textScale = 1,
  }) async {
    await tester.pumpWidget(const SizedBox());
    await pumpPhone(
      tester,
      ParentsPage(
        art: art,
        privacyPolicy: policy,
        contact: contact,
        random: Random(3),
        openLink: (link) async {
          opened.add(link);
          return canOpen;
        },
      ),
      language: language,
      style: style,
      size: size,
      textScale: textScale,
    );
    return AppText.of(tester.element(find.byType(ParentsPage)));
  }

  final sum = find.textContaining('×');
  final sheet = find.byType(GrownUpCheck);

  NumberQuestion shown(WidgetTester tester) {
    final numbers = RegExp(r'\d+').allMatches(tester.widget<Text>(sum).data!).map((match) => int.parse(match[0]!));
    return NumberQuestion(numbers.first, numbers.last);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tapText(tester, 'Continue');
  }

  String right(WidgetTester tester) => '${shown(tester).first * shown(tester).second}';

  testWidgets('the right answer opens the link, and each link asks again', (tester) async {
    await open(tester);
    await tapText(tester, 'Privacy policy');
    await answer(tester, right(tester));
    expect(opened, [policy]);
    expect(sheet, findsNothing);
    await tapText(tester, 'Contact us');
    expect((opened.length, sheet.evaluate().length), (1, 1));
    await answer(tester, right(tester));
    expect(opened, [policy, contact]);
  });

  testWidgets('a wrong answer brings a new question', (tester) async {
    await open(tester);
    await tapText(tester, 'Privacy policy');
    final before = tester.widget<Text>(sum).data;
    for (final wrong in ['5', '', '999999']) {
      await answer(tester, wrong);
      expect(find.text('That is not the answer. Here is a new question.'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    }
    expect(tester.widget<Text>(sum).data, isNot(before));
    expect(opened, isEmpty);
    await tester.enterText(find.byType(TextField), right(tester));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(opened, [policy]);
  });

  testWidgets('Cancel and Back open nothing', (tester) async {
    await open(tester);
    await tapText(tester, 'Privacy policy');
    await tapText(tester, 'Cancel');
    expect(sheet, findsNothing);
    await tapText(tester, 'Privacy policy');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(sheet, findsNothing);
    expect(find.byType(ParentsPage), findsOneWidget);
  });

  testWidgets('two quick taps open one link', (tester) async {
    await open(tester);
    await tapText(tester, 'Privacy policy');
    await tester.enterText(find.byType(TextField), right(tester));
    await tester.pumpAndSettle();
    final button = tester.getCenter(find.text('Continue'));
    await tester.tapAt(button);
    await tester.tapAt(button);
    await tester.pumpAndSettle();
    expect(opened, [policy]);
    expect(find.byType(ParentsPage), findsOneWidget);
  });

  testWidgets('a link that cannot open shows its address', (tester) async {
    canOpen = false;
    await open(tester);
    await tapText(tester, 'Privacy policy');
    await answer(tester, right(tester));
    String words() => tester.widget<SelectableText>(find.byType(SelectableText)).data!;
    expect(words(), allOf(contains('could not be opened'), contains('$policy')));
    await tapText(tester, 'Contact us');
    await answer(tester, right(tester));
    expect(words(), allOf(contains('hello@example.com'), isNot(contains('mailto'))));
    canOpen = true;
    await tapText(tester, 'Contact us');
    await answer(tester, right(tester));
    expect(find.byType(SelectableText), findsNothing);
  });

  test('links open outside the game', () async {
    LaunchMode? used;
    Future<bool> launch(Uri link, {LaunchMode mode = LaunchMode.platformDefault}) async {
      used = mode;
      return true;
    }

    expect(await openOutside(policy, launch: launch), isTrue);
    expect(used, LaunchMode.externalApplication);
    Future<bool> fail(Uri link, {LaunchMode mode = LaunchMode.platformDefault}) =>
        throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    expect(await openOutside(policy, launch: fail), isFalse);
  });

  testWidgets('without addresses there are no links', (tester) async {
    await pumpPhone(tester, ParentsPage(art: art));
    expect((OutsideLinks.privacyPolicy, OutsideLinks.contact), (null, null));
    expect(find.text('Privacy policy'), findsNothing);
    expect(find.text('Contact us'), findsNothing);
    expect(find.text('Licences'), findsOneWidget);
  });

  testWidgets('the licences have all five typefaces', (tester) async {
    LicenseRegistry.reset();
    registerFontLicences();
    await openApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'For parents');
    await tester.runAsync(() async {
      await tester.tap(find.text('Licences'));
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    for (final family in fontLicences.keys) {
      expect(find.text(family), findsOneWidget);
    }
  });

  testWidgets('the sum is written from left to right in both digit styles', (tester) async {
    for (final style in NumberStyle.values) {
      final text = await open(tester, language: 'ar', style: style);
      await tapText(tester, text.privacyPolicy);
      final words = tester.widget<Text>(sum).data!;
      final paragraph = tester.renderObject<RenderParagraph>(sum);
      double at(int index) =>
          paragraph.getBoxesForSelection(TextSelection(baseOffset: index, extentOffset: index + 1)).single.left;
      final digits = [
        for (var i = 0; i < words.length; i++)
          if (RegExp('[0-9٠-٩]').hasMatch(words[i])) i,
      ];
      expect(digits, hasLength(3));
      final places = [at(digits[0]), at(digits[1]), at(words.indexOf('×')), at(digits[2]), at(words.indexOf('?'))];
      expect(places, [...places]..sort(), reason: '$style');
      await tester.enterText(find.byType(TextField), '5');
      await tapText(tester, text.cancel);
    }
  });

  for (final language in ['en', 'ar']) {
    testWidgets('everything can be reached above the number keys in $language', (tester) async {
      final text = await open(tester, language: language, size: const Size(360, 640), textScale: 2);
      await tapText(tester, text.privacyPolicy);
      tester.view.viewInsets = const FakeViewPadding(bottom: 270);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final target in [sum, find.byType(TextField), find.byType(MainButton)]) {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
        expect(tester.getRect(target).bottom, lessThanOrEqualTo(370));
      }
    });

    testWidgets('pictures in $language', (tester) async {
      Future<void> compare(String name) =>
          expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/parents_${name}_$language.png'));
      final text = await open(tester, language: language);
      await compare('page');
      await tapText(tester, text.privacyPolicy);
      await compare('check');
    });
  }
}
