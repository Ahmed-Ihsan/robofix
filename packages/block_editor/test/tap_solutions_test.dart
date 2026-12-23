import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';
import 'support/screen.dart';
import 'support/tap_builder.dart';

/// Every level can be solved without dragging, in both reading directions.
void main() {
  for (final direction in TextDirection.values) {
    group(direction.name, () {
      for (final number in [1, 2, 3, 5, 8, 9, 10]) {
        testWidgets('level $number', (tester) async {
          final level = loadLevel(number);
          final controller = controllerFor(level);
          await pumpPhone(tester, editorOf(controller), direction: direction);
          await buildByTapping(tester, controller, level.solution!);
          expect(python(controller.program), python(level.solution!));
        });
      }

      testWidgets('level 4: turn the one wrong arrow', (tester) async {
        final level = loadLevel(4);
        final controller = controllerFor(level);
        await pumpPhone(tester, editorOf(controller), direction: direction);
        await touch(tester, findIcon('turn left'));
        expect(python(controller.program), python(level.solution!));
      });

      testWidgets('level 7: Move up alone', (tester) async {
        final level = loadLevel(7);
        final controller = controllerFor(level);
        await pumpPhone(tester, editorOf(controller), direction: direction);
        final loop = controller.program.body.first.id;
        final wanted = level.solution!.body.first.bodies['body']!;
        for (final (index, node) in wanted.indexed) {
          final body = controller.program.find(loop)!.bodies['body']!;
          final from = body.indexWhere((b) => b.type == node.type && '${b.fields}' == '${node.fields}', index);
          await selectBlock(tester, controller, body[from].id);
          for (var i = from; i > index; i--) {
            await touch(tester, findIcon('up'));
          }
        }
        expect(python(controller.program), python(level.solution!));
        expect(findIcon('copy'), findsNothing);
        expect(findIcon('bin'), findsNothing);
        expect(find.byType(FakeIcon), findsWidgets);
      });
    });
  }
}
