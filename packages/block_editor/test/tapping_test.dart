import 'package:block_editor/block_editor.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show IconButton, TextButton;
import 'package:program_model/program_model.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';
import 'support/screen.dart';
import 'support/tap_builder.dart';

bool isEnabled(WidgetTester tester, String tool) =>
    tester
        .widget<IconButton>(find.ancestor(of: find.byTooltip(tool), matching: find.byType(IconButton)).first)
        .onPressed !=
    null;

void main() {
  /// Level 10 with one If/else and one Turn. Returns their ids.
  Future<(EditorController, String, String)> pumpTwoBlocks(WidgetTester tester, {double textScale = 1}) async {
    final controller = controllerFor(loadLevel(10))
      ..addFromPalette('robot.turn')
      ..addFromPalette('core.if_else')
      ..select(null);
    await pumpPhone(tester, editorOf(controller), textScale: textScale);
    final [turn, choice] = [for (final node in controller.program.body) node.id];
    return (controller, turn, choice);
  }

  testWidgets('a tap selects, a second tap and the empty bench deselect', (tester) async {
    final (controller, turn, choice) = await pumpTwoBlocks(tester);
    await touch(tester, findInHeader(turn, find.text('Turn right')));
    expect(controller.selectedId, turn);
    await touch(tester, find.text('Else'));
    expect(controller.selectedId, choice, reason: 'every part of a block belongs to it');
    await touch(tester, findInHeader(choice, findIcon('grip')));
    expect(controller.selectedId, isNull);
    await selectBlock(tester, controller, turn);
    await selectBlock(tester, controller, null);
    expect(controller.selectedId, isNull);
  });

  testWidgets('the tools change the selected block', (tester) async {
    final (controller, turn, _) = await pumpTwoBlocks(tester);
    await selectBlock(tester, controller, turn);
    await touch(tester, find.byTooltip('Copy'));
    expect(controller.program.body, hasLength(3));
    await touch(tester, find.byTooltip('Change direction'));
    expect(controller.program.find(controller.selectedId!)!.fields['direction'], 'left');
    await touch(tester, find.byTooltip('Move up'));
    expect(controller.program.body.first.id, controller.selectedId);
    await touch(tester, find.byTooltip('Move up')); // at the top: nothing to do
    await touch(tester, find.byTooltip('Delete'));
    expect(controller.program.body, hasLength(2));
    expect(controller.program.body.first.id, turn);
    expect(isEnabled(tester, 'Delete'), isFalse, reason: 'nothing is selected now');
  });

  testWidgets('quick taps in one spot keep moving the block', (tester) async {
    final controller = controllerFor(loadLevel(10));
    for (var i = 0; i < 6; i++) {
      controller.addFromPalette('robot.move');
    }
    final id = controller.program.body.first.id;
    controller.select(id);
    await pumpPhone(tester, editorOf(controller));
    final spot = tester.getCenter(find.byTooltip('Move down'));
    // Two taps more than there are places: at the end nothing happens.
    for (var tap = 1; tap <= 7; tap++) {
      await tester.tapAt(spot);
      await tester.pump(const Duration(milliseconds: 120));
      expect(controller.program.body.indexWhere((node) => node.id == id), tap.clamp(0, 5));
      expect(controller.selectedId, id);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('the tools keep their place, whatever is selected', (tester) async {
    final (controller, turn, choice) = await pumpTwoBlocks(tester);
    const tools = ['Move up', 'Move down', 'Copy', 'Delete'];
    List<Rect> places() => [for (final tool in tools) tester.getRect(find.byTooltip(tool))];
    final view = tester.getRect(find.byType(ProgramView));
    final before = places();
    expect([for (final tool in tools) isEnabled(tester, tool)], everyElement(isFalse));
    expect(find.byTooltip('Change direction'), findsNothing);
    for (final id in [turn, choice]) {
      controller.select(id);
      await tester.pumpAndSettle();
      expect(places(), before);
      expect(tester.getRect(find.byType(ProgramView)), view);
      expect(isEnabled(tester, 'Delete'), isTrue);
      expect(find.byTooltip('Change direction'), id == turn ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('a block stays on the screen while it moves', (tester) async {
    final controller = controllerFor(loadLevel(10));
    for (var i = 0; i < 9; i++) {
      controller.addFromPalette('robot.move');
    }
    controller.select(controller.program.body.first.id);
    await pumpPhone(tester, editorOf(controller), size: const Size(360, 380));
    final view = tester.getRect(find.byType(ProgramView));
    final id = controller.selectedId!;

    // Never scrolls by itself, unlike touch().
    Future<void> tapInView(String tool, int index) async {
      expect(view.expandToInclude(tester.getRect(findHeader(id))), view, reason: '$tool, place $index');
      await tester.tap(findIcon(tool));
      await tester.pumpAndSettle();
    }

    for (var i = 0; i < 8; i++) {
      await tapInView('down', i);
    }
    expect(controller.program.body.last.id, id);
    for (var i = 8; i > 0; i--) {
      await tapInView('up', i);
    }
    expect(controller.program.body.first.id, id);
    controller.undo();
    await tester.pumpAndSettle();
    expect(view.expandToInclude(tester.getRect(findHeader(id))), view);
  });

  testWidgets('pickers stay above the navigation bar of the phone', (tester) async {
    await pumpTwoBlocks(tester);
    tester.view
      ..padding = const FakeViewPadding(bottom: 48)
      ..viewPadding = const FakeViewPadding(bottom: 48);
    await tester.pumpAndSettle();
    await touch(tester, find.text('choose one'));
    final cancel = tester.getRect(find.widgetWithText(TextButton, 'Cancel'));
    expect(cancel.bottom, lessThanOrEqualTo(740 - 48));
  });

  group('number picker', () {
    Future<EditorController> open(WidgetTester tester) async {
      final controller = controllerFor(loadLevel(5))..addFromPalette('core.repeat');
      await pumpPhone(tester, editorOf(controller));
      await touch(tester, find.text('3'));
      expect(find.text('How many times?'), findsOneWidget);
      return controller;
    }

    testWidgets('offers 2 to 9', (tester) async {
      final controller = await open(tester);
      for (var number = 0; number <= 12; number++) {
        final isOffered = number >= 2 && number <= 9;
        expect(find.byKey(ValueKey('number $number')), isOffered ? findsOneWidget : findsNothing);
      }
      await touch(tester, find.byKey(const ValueKey('number 6')));
      expect(find.text('How many times?'), findsNothing);
      expect(controller.program.body.single.fields['count'], 6);
      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('Cancel changes nothing', (tester) async {
      final controller = await open(tester);
      await touch(tester, find.text('Cancel'));
      expect(controller.program.body.single.fields['count'], 3);
    });

    testWidgets('a choice after the run started is ignored', (tester) async {
      final controller = await open(tester);
      controller.lock();
      await touch(tester, find.byKey(const ValueKey('number 6')));
      expect(controller.program.body.single.fields['count'], 3);
    });

    testWidgets('a choice for a deleted block is ignored', (tester) async {
      final controller = await open(tester);
      controller.deleteSelected();
      await touch(tester, find.byKey(const ValueKey('number 6')));
      expect(controller.program.body, isEmpty);
      expect(controller.refusal, isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('condition picker', () {
    testWidgets('offers what the level allows, fills and empties the slot', (tester) async {
      final (controller, _, choice) = await pumpTwoBlocks(tester);
      Node? condition() => controller.program.find(choice)!.inputs['condition'];

      await touch(tester, find.text('choose one'));
      expect(find.text('If what is true?'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
      final rows = [find.text('on a broken machine'), find.text('path ahead is clear')];
      expect(tester.getTopLeft(rows[0]).dy, lessThan(tester.getTopLeft(rows[1]).dy));
      await touch(tester, rows[1]);
      expect(condition()!.type, 'robot.path_clear');

      await touch(tester, find.text('path ahead is clear'));
      await touch(tester, find.text('Delete'));
      expect(condition(), isNull);
      expect(find.text('choose one'), findsOneWidget);
    });

    testWidgets('level 9 has one row', (tester) async {
      final controller = controllerFor(loadLevel(9))..addFromPalette('core.if_else');
      await pumpPhone(tester, editorOf(controller));
      await touch(tester, find.text('choose one'));
      expect(find.text('path ahead is clear'), findsOneWidget);
      expect(find.text('on a broken machine'), findsNothing);
    });
  });

  testWidgets('a reorder level has no palette', (tester) async {
    await pumpPhone(tester, editorOf(controllerFor(loadLevel(7))));
    expect(tester.getSize(find.byType(BlockPalette)).height, 0);
  });

  testWidgets('taps change nothing while the program runs', (tester) async {
    final (controller, turn, _) = await pumpTwoBlocks(tester);
    await selectBlock(tester, controller, turn);
    controller.lock();
    await tester.pumpAndSettle();
    final before = controller.program;
    for (final tool in ['Move up', 'Move down', 'Copy', 'Delete', 'Change direction']) {
      expect(isEnabled(tester, tool), isFalse, reason: tool);
      await tester.tap(find.byTooltip(tool));
    }
    await touch(tester, findTile('robot.move'));
    await touch(tester, findInHeader(turn, findIcon('turn right')));
    await touch(tester, find.text('choose one'));
    expect(find.text('If what is true?'), findsNothing);
    await touch(tester, find.text('Else'));
    expect((controller.program, controller.selectedId), (before, turn));
  });

  testWidgets('two quick taps add two blocks', (tester) async {
    final controller = controllerFor(loadLevel(1));
    await pumpPhone(tester, editorOf(controller));
    await tester.tap(findTile('robot.move'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(findTile('robot.move'));
    await tester.pumpAndSettle();
    expect(controller.program.body, hasLength(2));
  });

  testWidgets('six tiles fit across a small phone', (tester) async {
    await pumpTwoBlocks(tester);
    for (final type in controllerFor(loadLevel(10)).palette) {
      final rect = tester.getRect(findTile(type));
      expect((rect.left >= 0, rect.right <= 360, rect.width >= 48), (true, true, true), reason: type);
    }
  });

  testWidgets('a palette with more tiles scrolls', (tester) async {
    final specs = SpecRegistry([
      for (var i = 0; i < 9; i++) BlockSpec(type: 't$i', kind: BlockKind.statement, category: 'motion'),
    ]);
    final controller = EditorController(
      specs: specs,
      starter: const Program(),
      allowed: AllowedBlocks({for (final spec in specs.all) spec.type}),
      palette: [for (final spec in specs.all) spec.type],
    );
    final look = fakeLook('Block');
    await pumpPhone(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: BlockPalette(
          controller: controller,
          theme: withAppearances({for (final spec in specs.all) spec.type: look}),
        ),
      ),
    );
    expect(tester.getRect(findTile('t8')).right, greaterThan(360));
    await touch(tester, findTile('t8'));
    expect(controller.program.body.single.type, 't8');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('every control can be reached at ${scale * 100}% text', (tester) async {
      final semantics = tester.ensureSemantics();
      final (controller, turn, choice) = await pumpTwoBlocks(tester, textScale: scale);
      controller
        ..select(choice)
        ..addFromPalette('core.repeat');
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await touch(tester, find.text('3'));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await touch(tester, find.byKey(const ValueKey('number 9')));
      await touch(tester, find.text('choose one'));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await touch(tester, find.text('Cancel'));
      await selectBlock(tester, controller, turn);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('a screen reader can select a block', (tester) async {
    final semantics = tester.ensureSemantics();
    final (controller, turn, _) = await pumpTwoBlocks(tester);
    final node = tester.getSemantics(find.bySemanticsLabel('Turn right. Block 1 of 2, level 1'));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(type: SemanticsAction.tap, nodeId: node.id, viewId: tester.view.viewId),
    );
    await tester.pump();
    expect(controller.selectedId, turn);
    semantics.dispose();
  });

  testWidgets('the palette is switched off during a run', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = controllerFor(loadLevel(5));
    await pumpPhone(tester, editorOf(controller));
    final tile = tester.getSemantics(findTile('robot.move'));
    expect(
      tile,
      matchesSemantics(label: 'Move', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    controller.lock();
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(findTile('robot.move')),
      matchesSemantics(label: 'Move', isButton: true, hasEnabledState: true),
    );
    await tester.tap(findTile('robot.move'));
    expect(controller.program.body, isEmpty);
    semantics.dispose();
  });
}
