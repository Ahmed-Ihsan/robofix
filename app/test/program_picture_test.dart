import 'dart:convert';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/theme/app_editor_theme.dart';

import 'support/art.dart';

/// Compare new pictures with the approved screens before accepting them.
void main() {
  late EditorTheme theme;
  late Program solution;
  setUpAll(() async {
    theme = appEditorTheme(await loadArt());
    final file = await rootBundle.loadString('assets/levels/world_1/w1_l10.json');
    solution = levelFromJson(jsonDecode(file) as Map<String, Object?>, mvpLibrary.specs).solution!;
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
