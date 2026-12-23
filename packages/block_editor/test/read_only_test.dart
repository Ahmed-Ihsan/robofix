import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';

void main() {
  final program = loadLevel(10).solution!;
  EditorController readOnly() => EditorController.readOnly(specs: mvpLibrary.specs, program: program);

  test('a program to read can never be changed', () {
    final controller = readOnly();
    final id = program.body.first.id;
    void tryEverything() {
      controller
        ..select(id)
        ..addFromPalette('robot.move')
        ..startOver()
        ..undo();
      expect((controller.isLocked, controller.selectedId, controller.program), (true, null, program));
    }

    tryEverything();
    controller
      ..lock()
      ..showActive(id);
    expect(controller.activeId, id);
    controller.unlock();
    tryEverything();
  });

  for (final isReadOnly in [true, false]) {
    testWidgets('grips are ${isReadOnly ? 'hidden' : 'shown'}', (tester) async {
      final controller = isReadOnly ? readOnly() : (controllerFor(loadLevel(10))..addFromPalette('robot.move'));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ProgramView(controller: controller, theme: fakeTheme),
        ),
      );
      final grips = find.byWidgetPredicate((widget) => widget is FakeIcon && widget.name == EditorIcon.grip.name);
      expect(grips, isReadOnly ? findsNothing : findsWidgets);
    });
  }
}
