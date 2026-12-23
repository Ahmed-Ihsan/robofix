import 'dart:io';

import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';

import 'support/fake_theme.dart';
import 'support/levels.dart';
import 'support/screen.dart';

EditorController _controller(Program program) => EditorController(
  specs: mvpLibrary.specs,
  starter: program,
  allowed: AllowedBlocks({for (final spec in mvpLibrary.specs.all) spec.type}),
  palette: const [],
);

Node _move(String id) => Node(id: id, type: 'robot.move');

/// As deep as the rules allow, with the longest label.
final _deepest = Program(
  body: [
    Node(
      id: 'loop',
      type: 'core.repeat',
      fields: const {'count': 9},
      bodies: {
        'body': [
          Node(
            id: 'choice',
            type: 'core.if_else',
            inputs: const {
              'condition': Node(id: 'c', type: 'robot.path_clear', fields: {'direction': 'right'}),
            },
            bodies: {
              'then': [
                const Node(id: 'turn', type: 'robot.turn', fields: {'direction': 'left'}),
              ],
              'else': const [],
            },
          ),
        ],
      },
    ),
  ],
);

void main() {
  for (final direction in TextDirection.values) {
    group(direction.name, () {
      double start(Rect rect) => direction == TextDirection.ltr ? rect.left : -rect.right;
      double end(Rect rect) => direction == TextDirection.ltr ? rect.right : -rect.left;

      testWidgets('nested blocks move in from the reading side', (tester) async {
        final solution = loadLevel(10).solution!;
        await pumpPhone(tester, viewOf(_controller(solution)), direction: direction);
        final outer = solution.body.single;
        final inner = outer.bodies['body']!.first;
        final outerRect = tester.getRect(findBlock(outer.id));
        expect(start(tester.getRect(findBlock(inner.id))) - start(outerRect), greaterThanOrEqualTo(14));
        final grip = find.descendant(of: findHeader(outer.id), matching: findIcon('grip'));
        expect(end(outerRect) - end(tester.getRect(grip)), lessThan(24));
        for (final node in solution.allNodes.where(mvpLibrary.specs.isStatement)) {
          expect(tester.getSize(findHeader(node.id)).height, greaterThanOrEqualTo(48));
        }
      });

      for (final scale in [1.0, 2.0]) {
        testWidgets('nothing is cut off at ${scale * 100}% text', (tester) async {
          await pumpPhone(tester, viewOf(_controller(_deepest)), direction: direction, textScale: scale);
          expect(tester.takeException(), isNull);
          for (final id in ['loop', 'choice', 'turn']) {
            final header = tester.getRect(findHeader(id));
            final texts = find.descendant(of: findHeader(id), matching: find.byType(RichText));
            expect(texts, findsWidgets);
            for (final text in texts.evaluate()) {
              final rect = tester.getRect(find.byWidget(text.widget));
              expect(header.expandToInclude(rect), header, reason: id);
            }
          }
        });
      }
    });
  }

  testWidgets('the running block is scrolled into view', (tester) async {
    final controller = _controller(Program(body: [for (var i = 0; i < 12; i++) _move('m$i')]));
    await pumpPhone(tester, viewOf(controller), size: const Size(360, 200));
    controller
      ..lock()
      ..showActive('m10');
    await tester.pumpAndSettle();
    final rect = tester.getRect(findHeader('m10'));
    expect((rect.top >= 0, rect.bottom <= 200), (true, true));
    controller.showActive('m0');
    await tester.pumpAndSettle();
    expect(tester.getRect(findHeader('m0')).top, greaterThanOrEqualTo(0));
  });

  testWidgets('a block that is already selected is in view from the start', (tester) async {
    final controller = _controller(Program(body: [for (var i = 0; i < 12; i++) _move('m$i')]))..select('m10');
    await pumpPhone(tester, viewOf(controller), size: const Size(360, 200));
    await tester.pumpAndSettle();
    final rect = tester.getRect(findHeader('m10'));
    expect((rect.top >= 0, rect.bottom <= 200), (true, true));
  });

  testWidgets('a new block is scrolled into view', (tester) async {
    final controller = EditorController(
      specs: mvpLibrary.specs,
      starter: const Program(),
      allowed: const AllowedBlocks({'robot.move'}),
      palette: const ['robot.move'],
    );
    await pumpPhone(tester, viewOf(controller), size: const Size(360, 200));
    for (var i = 0; i < 8; i++) {
      controller.addFromPalette('robot.move');
      await tester.pumpAndSettle();
    }
    expect(tester.getRect(findHeader(controller.selectedId!)).bottom, lessThanOrEqualTo(200));
  });

  testWidgets('a problem below the edge is scrolled into view, and again when it is shown again', (tester) async {
    final controller = _controller(Program(body: [for (var i = 0; i < 12; i++) _move('m$i')]));
    await pumpPhone(tester, viewOf(controller), size: const Size(360, 200));
    for (var run = 0; run < 2; run++) {
      controller.showProblem('m10');
      await tester.pumpAndSettle();
      final rect = tester.getRect(findHeader('m10'));
      expect((rect.top >= 0, rect.bottom <= 200), (true, true), reason: 'run $run');
      await tester.drag(find.byType(ProgramView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(findHeader('m10')).top, greaterThan(200));
    }
  });

  testWidgets('a block that runs again is scrolled into view again', (tester) async {
    final controller = _controller(Program(body: [for (var i = 0; i < 12; i++) _move('m$i')]))..lock();
    await pumpPhone(tester, viewOf(controller), size: const Size(360, 200));
    controller.showActive('m10');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ProgramView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    controller.showActive('m10');
    await tester.pumpAndSettle();
    expect(tester.getRect(findHeader('m10')).bottom, lessThanOrEqualTo(200));
  });

  Color? outline(WidgetTester tester, String id) {
    final finder = find.byKey(ValueKey('outline $id'));
    if (finder.evaluate().isEmpty) return null;
    final box = tester.widget<DecoratedBox>(finder).decoration as BoxDecoration;
    return (box.border! as Border).top.color;
  }

  testWidgets('a problem is stronger than running, and running than selected', (tester) async {
    final controller = _controller(Program(body: [_move('a')]));
    await pumpPhone(tester, viewOf(controller), animations: false);
    expect(outline(tester, 'a'), isNull);
    controller.select('a');
    await tester.pump();
    expect(outline(tester, 'a'), fakeTheme.colors.ink);
    controller.showActive('a');
    await tester.pump();
    expect(outline(tester, 'a'), fakeTheme.colors.running);
    controller.showProblem('a');
    await tester.pump();
    expect(outline(tester, 'a'), fakeTheme.colors.problem);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a problem block shakes and comes to rest', (tester) async {
    final controller = _controller(Program(body: [_move('a')]));
    await pumpPhone(tester, viewOf(controller));
    final rest = tester.getTopLeft(findHeader('a'));
    controller.showProblem('a');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getTopLeft(findHeader('a')), isNot(rest));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(findHeader('a')), rest);
  });

  testWidgets('the same problem shakes again, also right after it was cleared', (tester) async {
    final controller = _controller(Program(body: [_move('a')]));
    await pumpPhone(tester, viewOf(controller));
    final rest = tester.getTopLeft(findHeader('a'));
    for (final show in [
      () => controller.showProblem('a'),
      () => controller.showProblem('a'),
      () => controller
        ..showProblem(null)
        ..showProblem('a'),
    ]) {
      show();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.getTopLeft(findHeader('a')), isNot(rest));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(findHeader('a')), rest);
    }
  });

  testWidgets('an empty slot asks for a condition', (tester) async {
    await pumpPhone(tester, viewOf(_controller(Program(body: [mvpLibrary.specs['core.if']!.create('i')]))));
    expect(find.text('choose one'), findsOneWidget);
  });

  testWidgets('a screen reader hears the place of each block', (tester) async {
    final semantics = tester.ensureSemantics();
    final solution = loadLevel(10).solution!;
    await pumpPhone(tester, viewOf(_controller(solution)));
    final labels = <String>[];
    void collect(SemanticsNode node) {
      if (node.label.isNotEmpty) labels.add(node.label);
      node.visitChildren((child) {
        collect(child);
        return true;
      });
    }

    collect(tester.getSemantics(find.byType(ProgramView)));
    expect(labels, contains('Repeat 8 times. Block 1 of 1, level 1'));
    expect(labels, contains('If path ahead is clear. Block 1 of 2, level 2'));
    expect(labels, contains('Repair. Block 1 of 1, level 3'));
    semantics.dispose();
  });

  test('the editor names no block type', () {
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      expect(file.readAsStringSync(), isNot(matches(RegExp("['\"](core|robot)\\."))), reason: file.path);
    }
  });
}
