import 'dart:convert';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';
import 'package:level_kit/level_kit.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:program_model/program_model.dart';
import 'package:robofix/theme/app_editor_theme.dart';
import 'package:robofix/theme/number_style.dart';

import 'support/art.dart';

/// Compare new pictures with the approved screens before accepting them.
void main() {
  late EditorTheme theme;
  late Level level;
  late Program solution;
  setUpAll(() async {
    theme = appEditorTheme(await loadArt());
    final file = await rootBundle.loadString('assets/levels/world_1/w1_l10.json');
    level = levelFromJson(jsonDecode(file) as Map<String, Object?>, mvpLibrary.specs);
    solution = level.solution!;
  });

  EditorController controllerOf(Program program) => EditorController(
    specs: mvpLibrary.specs,
    starter: program,
    allowed: AllowedBlocks({for (final spec in mvpLibrary.specs.all) spec.type}),
    palette: const [],
  );

  for (final language in ['en', 'ar']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the program of level 10 in $language at ${scale}x text', (tester) async {
        await pumpPhone(
          tester,
          ProgramView(controller: controllerOf(solution), theme: theme),
          language: language,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(ProgramView),
          matchesGoldenFile('goldens/level_10_${language}_${scale.toInt()}x.png'),
        );
      });
    }
  }

  for (final language in ['en', 'ar']) {
    testWidgets('tools, palette and pickers in $language', (tester) async {
      final controller = EditorController(
        specs: mvpLibrary.specs,
        starter: solution,
        allowed: level.allowed,
        palette: [for (final entry in level.palette) entry.type],
      );
      final turn = solution.body.single.bodies['body']!.first.bodies['else']!.single;
      controller.select(turn.id);
      await pumpPhone(
        tester,
        Column(
          children: [
            Expanded(
              child: ProgramView(controller: controller, theme: theme),
            ),
            BlockToolbar(controller: controller, theme: theme),
            BlockPalette(controller: controller, theme: theme),
          ],
        ),
        language: language,
      );
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/tools_$language.png'));
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/number_picker_$language.png'));
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      await tester.tap(find.text(language == 'en' ? 'path ahead is clear' : 'الطريق أمامه سالك'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/condition_picker_$language.png'));
    });
  }

  for (final language in ['en', 'ar']) {
    testWidgets('the palette in $language at 2x text', (tester) async {
      final controller = EditorController(
        specs: mvpLibrary.specs,
        starter: solution,
        allowed: level.allowed,
        palette: [for (final entry in level.palette) entry.type],
      );
      await pumpPhone(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: BlockPalette(controller: controller, theme: theme),
        ),
        language: language,
        textScale: 2,
      );
      Finder inTile(String type, Type part) =>
          find.descendant(of: find.byKey(ValueKey('tile $type')), matching: find.byType(part));
      final words = [for (final type in controller.palette) tester.getRect(inTile(type, Text))]
        ..sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < words.length; i++) {
        expect(words[i].left - words[i - 1].right, greaterThanOrEqualTo(4), reason: 'words $i');
      }
      final tops = {for (final type in controller.palette) tester.getRect(inTile(type, VectorIcon)).top};
      expect(tops, hasLength(1), reason: 'the tiles stand in one line');
      await expectLater(find.byType(BlockPalette), matchesGoldenFile('goldens/palette_${language}_2x.png'));
    });
  }

  for (final (language, scale) in [('en', 1), ('ar', 1), ('ar', 2)]) {
    testWidgets('level 10 as Python in $language at ${scale}x text', (tester) async {
      final repair = solution.body.single.bodies['body']!.last.bodies['then']!.single;
      final controller = controllerOf(solution)..select(repair.id);
      await pumpPhone(
        tester,
        LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              Expanded(
                child: ProgramView(controller: controller, theme: theme),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
                child: CodePanel(
                  controller: controller,
                  theme: theme,
                  emitters: mvpLibrary.emitters,
                  showsMeanings: language == 'ar',
                  onClose: () {},
                ),
              ),
            ],
          ),
        ),
        language: language,
        style: scale == 2 ? NumberStyle.arabic : NumberStyle.western,
        textScale: scale.toDouble(),
      );
      expect(tester.takeException(), isNull);
      if (scale == 2) {
        expect(find.text('كرّر ٨ مرات', skipOffstage: false), findsOneWidget);
        expect(find.textContaining('range(8)', findRichText: true, skipOffstage: false), findsOneWidget);
      }
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/python_${language}_${scale}x.png'));
    });
  }

  testWidgets('titles use the display typeface', (tester) async {
    await pumpPhone(tester, ProgramView(controller: controllerOf(solution), theme: theme));
    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    final title = tester.widget<RichText>(
      find.descendant(of: find.text('How many times?'), matching: find.byType(RichText)),
    );
    expect(title.text.style!.fontFamily, 'Red Hat Display');
    expect(title.text.style!.fontFamilyFallback, ['Droid Arabic Kufi']);
    expect(title.text.style!.fontWeight, FontWeight.w800);
  });

  testWidgets('outlines', (tester) async {
    final controller = controllerOf(solution);
    final [choice, last] = solution.body.single.bodies['body']!;
    controller
      ..select(choice.bodies['then']!.single.id)
      ..showActive(choice.bodies['else']!.single.id);
    await pumpPhone(tester, ProgramView(controller: controller, theme: theme));
    controller.showProblem(last.id);
    await tester.pumpAndSettle();
    await expectLater(find.byType(ProgramView), matchesGoldenFile('goldens/outlines.png'));
  });
}
