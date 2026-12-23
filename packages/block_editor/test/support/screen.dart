import 'package:block_editor/block_editor.dart';
import 'package:block_editor/src/program_view/block_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_theme.dart';

/// Shows [child] on a small phone.
Future<void> pumpPhone(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  Size size = const Size(360, 740),
  double textScale = 1,
  bool animations = true,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: !animations),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Scaffold(body: child),
    ),
  );
}

Widget viewOf(EditorController controller) => ProgramView(controller: controller, theme: fakeTheme);

Finder findBlock(String id) => find.byWidgetPredicate((widget) => widget is BlockView && widget.node.id == id);

/// The top row of a block, without the blocks inside it.
Finder findHeader(String id) => find.byKey(ValueKey('header $id'));

Finder findIcon(String name) => find.byWidgetPredicate((widget) => widget is FakeIcon && widget.name == name);
