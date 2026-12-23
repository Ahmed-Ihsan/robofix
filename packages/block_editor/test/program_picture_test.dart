import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:level_kit/level_kit.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';

void main() {
  testWidgets('an unfinished example is as tall as its blocks, and cannot be tapped', (tester) async {
    final program = (loadLevel(8).hints.last! as ExampleHint).program;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: ProgramPicture(program: program, specs: mvpLibrary.specs, theme: fakeTheme),
        ),
      ),
    );
    expect(find.text('Move forward'), findsOneWidget);
    expect(tester.getSize(find.byType(ProgramPicture)).height, inInclusiveRange(150, 400));
    expect(find.byKey(const ValueKey('header h1')).hitTestable(), findsNothing);
    expect(find.byKey(const ValueKey('header h1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
