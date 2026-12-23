import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/main.dart';

Future<EditorController> openPreview(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(360, 740)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(const RoboFixApp());
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
  return tester.widget<ProgramView>(find.byType(ProgramView)).controller;
}

void main() {
  testWidgets('changing the language keeps the program, selection and undo', (tester) async {
    final controller = await openPreview(tester);

    await tester.tap(find.byKey(const ValueKey('tile core.repeat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    await tester.pumpAndSettle();
    final (program, selected) = (controller.program, controller.selectedId);
    expect(find.text('Move forward'), findsOneWidget);

    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    final view = tester.widget<ProgramView>(find.byType(ProgramView));
    expect(view.controller, same(controller));
    expect((controller.program, controller.selectedId, controller.canUndo), (program, selected, true));
    expect(find.text('Move forward'), findsNothing);
    expect(find.text('كرّر'), findsWidgets);
    expect(Directionality.of(tester.element(find.byType(ProgramView))), TextDirection.rtl);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('تراجع'));
    await tester.pumpAndSettle();
    expect(controller.program.body.single.bodies['body'], isEmpty);
  });

  testWidgets('the Python panel opens, follows the language and closes', (tester) async {
    final controller = await openPreview(tester);
    await tester.tap(find.byKey(const ValueKey('tile robot.move')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show Python'));
    await tester.pumpAndSettle();
    expect(find.byType(BlockToolbar), findsNothing);
    expect(find.byType(BlockPalette), findsNothing);
    expect(find.text('move forward'), findsNothing, reason: 'English hides the meanings');
    controller.select(null);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('code line 0')));
    await tester.pumpAndSettle();
    final selected = controller.selectedId;
    expect(selected, isNotNull);

    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    expect(find.text('برنامجك بلغة بايثون'), findsOneWidget);
    expect(find.descendant(of: find.byType(CodePanel), matching: find.text('تقدّم')), findsOneWidget);
    expect(controller.selectedId, selected);

    await tester.tap(find.text('العودة إلى الأوامر'));
    await tester.pumpAndSettle();
    expect(find.byType(CodePanel), findsNothing);
    expect(find.byType(BlockToolbar), findsOneWidget);
    expect(find.byType(BlockPalette), findsOneWidget);
    expect(controller.selectedId, selected);
  });
}
