import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';
import 'support/screen.dart';

Finder _line(int index) => find.byKey(ValueKey('code line $index'));

Finder _allLines() => find.byWidgetPredicate(
  (widget) => widget.key is ValueKey<String> && (widget.key! as ValueKey<String>).value.startsWith('code line'),
);

/// The code is the first text of a line, the meaning the second.
Finder _textsOf(int index) => find.descendant(of: _line(index), matching: find.byType(RichText));

String _codeOf(WidgetTester tester, int index) => tester.widgetList<RichText>(_textsOf(index)).first.text.toPlainText();

void main() {
  final solution = loadLevel(10).solution!;
  final solutionLines = codeView(solution, mvpLibrary.emitters);

  EditorController controllerOf(Program program) => EditorController(
    specs: mvpLibrary.specs,
    starter: program,
    allowed: AllowedBlocks({for (final spec in mvpLibrary.specs.all) spec.type}),
    palette: [
      for (final spec in mvpLibrary.specs.all)
        if (spec.kind == BlockKind.statement) spec.type,
    ],
  );

  Future<void> pumpPanel(
    WidgetTester tester,
    EditorController controller, {
    ValueNotifier<bool>? isOpen,
    TextDirection direction = TextDirection.ltr,
    bool showsMeanings = true,
    Size size = const Size(360, 740),
    double textScale = 1,
    VoidCallback? onClose,
  }) async {
    final open = isOpen ?? ValueNotifier(true);
    await pumpPhone(
      tester,
      LayoutBuilder(
        builder: (context, box) => ValueListenableBuilder(
          valueListenable: open,
          builder: (context, isOpen, _) => Column(
            children: [
              Expanded(child: viewOf(controller)),
              if (isOpen)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
                  child: CodePanel(
                    controller: controller,
                    theme: fakeTheme,
                    emitters: mvpLibrary.emitters,
                    showsMeanings: showsMeanings,
                    onClose: onClose ?? () {},
                  ),
                ),
            ],
          ),
        ),
      ),
      direction: direction,
      size: size,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
  }

  bool isInside(WidgetTester tester, Finder part, Finder whole) {
    final outer = tester.getRect(whole);
    return outer.expandToInclude(tester.getRect(part)) == outer;
  }

  Future<void> tapLine(WidgetTester tester, int index) async {
    await tester.ensureVisible(_line(index));
    await tester.pumpAndSettle();
    await tester.tap(_line(index));
    await tester.pumpAndSettle();
  }

  bool isMarked(WidgetTester tester, int index) {
    final box = tester.widget<Container>(_line(index)).decoration! as BoxDecoration;
    return box.color == fakeTheme.colors.codeSelected;
  }

  for (final direction in TextDirection.values) {
    group(direction.name, () {
      testWidgets('shows the program line by line', (tester) async {
        await pumpPanel(tester, controllerOf(solution), direction: direction);
        expect(
          [for (var i = 0; i < solutionLines.length; i++) _codeOf(tester, i)],
          [for (final line in solutionLines) '$line'],
        );
        expect(_allLines(), findsNWidgets(solutionLines.length));
      });

      testWidgets('a tap on a line finds its block, a second tap lets go', (tester) async {
        final controller = controllerOf(solution);
        await pumpPanel(tester, controller, direction: direction);
        for (final (index, line) in solutionLines.indexed) {
          controller.select(null);
          await tapLine(tester, index);
          expect(controller.selectedId, line.nodeId);
          expect(isInside(tester, findHeader(line.nodeId), find.byType(ProgramView)), isTrue, reason: '$line');
          await tapLine(tester, index);
          expect(controller.selectedId, isNull);
        }
      });

      testWidgets('marks only the lines a block writes itself', (tester) async {
        final controller = controllerOf(solution);
        await pumpPanel(tester, controller, direction: direction);
        final choice = solution.body.single.bodies['body']!.first.id;
        controller.select(choice);
        await tester.pumpAndSettle();
        expect(
          [
            for (var i = 0; i < solutionLines.length; i++)
              if (isMarked(tester, i)) solutionLines[i].text,
          ],
          ['if robot.path_ahead():', 'else:'],
        );
      });

      testWidgets('code starts on the left, meanings on the reading side', (tester) async {
        await pumpPanel(tester, controllerOf(solution), direction: direction);
        final panel = tester.getRect(find.byType(CodePanel));
        for (var i = 0; i < solutionLines.length; i++) {
          final [code, meaning] = [for (final text in _textsOf(i).evaluate()) text.renderObject! as RenderBox];
          Offset edge(RenderBox box, Alignment side) => box.localToGlobal(side.alongSize(box.size));
          expect(edge(code, Alignment.topLeft).dx - panel.left, lessThan(48));
          if (direction == TextDirection.rtl) {
            expect(panel.right - edge(meaning, Alignment.topRight).dx, lessThan(48));
          } else {
            expect(edge(meaning, Alignment.topLeft).dx, edge(code, Alignment.topLeft).dx);
          }
          final paragraph = tester.widgetList<RichText>(_textsOf(i)).first;
          expect(Directionality.of(tester.element(find.byWidget(paragraph))), TextDirection.ltr);
        }
      });
    });
  }

  testWidgets('meanings can be hidden', (tester) async {
    await pumpPanel(tester, controllerOf(solution));
    expect(_textsOf(0), findsNWidgets(2));
    await pumpPanel(tester, controllerOf(solution), showsMeanings: false);
    expect(_textsOf(0), findsOneWidget);
  });

  testWidgets('selecting a block scrolls to its line', (tester) async {
    final controller = controllerOf(
      Program(
        body: [for (var i = 0; i < 15; i++) Node(id: 'm$i', type: 'robot.move')],
      ),
    );
    await pumpPanel(tester, controller);
    expect(isInside(tester, _line(14), find.byType(CodePanel)), isFalse);
    controller.select('m14');
    await tester.pumpAndSettle();
    expect(isInside(tester, _line(14), find.byType(CodePanel)), isTrue);
    expect(_line(14).hitTestable(), findsOneWidget);
  });

  testWidgets('opening shows the selected block and its line', (tester) async {
    final controller = controllerOf(
      Program(
        body: [for (var i = 0; i < 12; i++) Node(id: 'm$i', type: 'robot.move')],
      ),
    )..select('m11');
    final isOpen = ValueNotifier(false);
    await pumpPanel(tester, controller, isOpen: isOpen);
    expect(isInside(tester, findHeader('m11'), find.byType(ProgramView)), isTrue);
    isOpen.value = true;
    await tester.pumpAndSettle();
    expect(isInside(tester, findHeader('m11'), find.byType(ProgramView)), isTrue);
    expect(_line(11).hitTestable(), findsOneWidget);
  });

  testWidgets('an empty loop has a pass line that belongs to it', (tester) async {
    final controller = controllerOf(Program(body: [mvpLibrary.specs['core.repeat']!.create('r')]));
    await pumpPanel(tester, controller);
    expect(_codeOf(tester, 1), '    pass');
    await tapLine(tester, 1);
    expect(controller.selectedId, 'r');
    expect((isMarked(tester, 0), isMarked(tester, 1)), (true, true));
  });

  testWidgets('follows every edit, from an empty program on', (tester) async {
    final controller = controllerOf(const Program());
    await pumpPanel(tester, controller);
    expect(find.text('Add a block first.'), findsOneWidget);
    expect(_allLines(), findsNothing);
    controller.addFromPalette('robot.turn');
    await tester.pumpAndSettle();
    expect(find.text('Add a block first.'), findsNothing);
    expect(_codeOf(tester, 0), 'robot.turn_right()');
    controller.setField(controller.selectedId!, 'direction', 'left');
    await tester.pumpAndSettle();
    expect(_codeOf(tester, 0), 'robot.turn_left()');
    controller.undo();
    await tester.pumpAndSettle();
    expect(_codeOf(tester, 0), 'robot.turn_right()');
  });

  testWidgets('a tap does nothing while the program runs', (tester) async {
    final controller = controllerOf(solution)..lock();
    await pumpPanel(tester, controller);
    await tapLine(tester, 1);
    expect(controller.selectedId, isNull);
  });

  for (final (size, scale) in [
    (const Size(360, 740), 1.0),
    (const Size(320, 640), 1.0),
    (const Size(320, 640), 2.0),
    (const Size(740, 312), 2.0),
  ]) {
    testWidgets('fits ${size.width}x${size.height} at ${scale}x text', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPanel(tester, controllerOf(solution), size: size, textScale: scale, direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CodePanel)).height, lessThanOrEqualTo(size.height * 0.6));
      expect(find.text('Back to blocks').hitTestable(), findsOneWidget);
      expect(find.text('Your program in Python').hitTestable(), findsOneWidget);
      final heights = <double>{};
      for (var i = 0; i < solutionLines.length; i++) {
        final code = tester.renderObject<RenderBox>(_textsOf(i).first);
        heights.add(code.size.height);
        expect(code.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(size.width - 32), reason: 'line $i');
      }
      expect(heights, hasLength(1), reason: 'one size, one row each');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('a screen reader hears code, meaning and selection', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = controllerOf(solution);
    await pumpPanel(tester, controller);
    final node = tester.getSemantics(_line(0));
    expect(node.label, 'for step in range(8):\nRepeat [count] times');
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(type: SemanticsAction.tap, nodeId: node.id, viewId: tester.view.viewId),
    );
    await tester.pumpAndSettle();
    expect(controller.selectedId, solutionLines.first.nodeId);
    expect(tester.getSemantics(_line(0)), isSemantics(isSelected: true, isButton: true, hasTapAction: true));
    semantics.dispose();
  });

  testWidgets('"Back to blocks" closes', (tester) async {
    var calls = 0;
    await pumpPanel(tester, controllerOf(solution), onClose: () => calls++);
    await tester.tap(find.text('Back to blocks'));
    expect(calls, 1);
  });
}
