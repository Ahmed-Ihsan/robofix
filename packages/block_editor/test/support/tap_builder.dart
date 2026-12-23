import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';

import 'fake_theme.dart';
import 'screen.dart';

/// The editor as in a level: the program, the tools, then the palette.
Widget editorOf(EditorController controller) => Column(
  children: [
    Expanded(child: viewOf(controller)),
    BlockToolbar(controller: controller, theme: fakeTheme),
    BlockPalette(controller: controller, theme: fakeTheme),
  ],
);

Finder findTile(String type) => find.byKey(ValueKey('tile $type'));

Finder findInHeader(String id, Finder finder) => find.descendant(of: findHeader(id), matching: finder);

/// Taps something after scrolling to it, as a player would.
Future<void> touch(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> selectBlock(WidgetTester tester, EditorController controller, String? id) async {
  if (controller.selectedId == id) return;
  if (id != null) return touch(tester, findInHeader(id, findIcon('grip')));
  // The free room at the end of the program.
  await tester.drag(find.byType(ProgramView), const Offset(0, -2000));
  await tester.pumpAndSettle();
  await tester.tapAt(tester.getBottomLeft(find.byType(ProgramView)) + const Offset(180, -20));
  await tester.pumpAndSettle();
}

/// Builds [wanted] with real taps only.
Future<void> buildByTapping(WidgetTester tester, EditorController controller, Program wanted) =>
    _buildList(tester, controller, wanted.body, null, mainBody);

Future<void> _buildList(
  WidgetTester tester,
  EditorController controller,
  List<Node> wanted,
  String? parentId,
  String bodyName,
) async {
  for (final (index, node) in wanted.indexed) {
    // With an inner container selected, a new container would be too deep.
    await selectBlock(tester, controller, parentId);
    expect(controller.selectedId, parentId);
    await touch(tester, findTile(node.type));
    final id = controller.selectedId!;
    final place = BodyTarget(parentId, bodyName, index);
    for (var taps = 0; controller.program.locate(id)!.target != place; taps++) {
      expect(taps, lessThan(20), reason: '$node never reached $place');
      await touch(tester, findIcon('down'));
    }
    await _setUp(tester, controller, id, node);
    for (final MapEntry(key: name, value: body) in node.bodies.entries) {
      await _buildList(tester, controller, body, id, name);
    }
  }
}

/// Sets the number, direction and condition of a new block.
Future<void> _setUp(WidgetTester tester, EditorController controller, String id, Node wanted) async {
  Node now() => controller.program.find(id)!;
  if (wanted.fields['count'] case final count? when now().fields['count'] != count) {
    await touch(tester, findInHeader(id, find.text('${now().fields['count']}')));
    await touch(tester, find.byKey(ValueKey('number $count')));
  }
  if (now().fields['direction'] != wanted.fields['direction']) {
    await touch(tester, findInHeader(id, findIcon('turn ${now().fields['direction']}')));
  }
  if (wanted.inputs['condition'] case final condition?) {
    await touch(tester, findInHeader(id, find.text('choose one')));
    final label = condition.type == mvpLibrary.specs['robot.on_broken']!.type
        ? 'on a broken machine'
        : 'path ${condition.fields['direction']} is clear';
    await touch(tester, find.text(label).last);
  }
}
