import 'package:block_editor/block_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/main.dart';

void main() {
  testWidgets('changing the language keeps the program, selection and undo', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(const RoboFixApp());
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    final controller = tester.widget<ProgramView>(find.byType(ProgramView)).controller;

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
}
