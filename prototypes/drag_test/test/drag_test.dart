import 'package:drag_test/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final arabic in [true, false]) {
    testWidgets('level 10 can be built by dragging, ${arabic ? 'Arabic' : 'English'}', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const DragTestApp());
      if (!arabic) await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      final page = tester.state(find.byType(DragTestPage)) as dynamic;

      // Drags a palette tile to the middle of a gap, found by its place in the program.
      Future<void> put(Kind kind, List<Block> Function() list, int index) async {
        final tile = find.descendant(of: find.byType(ListView), matching: find.byIcon(kind.icon));
        final wanted = kind == Kind.whenElse ? tile.last : tile.first;
        await tester.ensureVisible(wanted); // the palette scrolls sideways
        await tester.pump();
        final from = tester.getCenter(wanted);
        final hand = await tester.startGesture(from);
        await hand.moveBy(const Offset(0, -30));
        await tester.pump();
        for (var i = 0; i < 3; i++) {
          final gap = (page.gaps as List<Gap>).firstWhere((gap) => identical(gap.list, list()) && gap.index == index);
          await hand.moveTo(tester.getCenter(find.byKey(gap.key)));
          await tester.pump(const Duration(milliseconds: 120));
        }
        await hand.up();
        await tester.pump(const Duration(milliseconds: 300));
      }

      final program = page.program as List<Block>;
      await put(Kind.repeat, () => program, 0);
      await put(Kind.whenElse, () => program[0].bodies[0], 0);
      await put(Kind.move, () => program[0].bodies[0][0].bodies[0], 0);
      await put(Kind.turn, () => program[0].bodies[0][0].bodies[1], 0);
      await put(Kind.when, () => program[0].bodies[0], 1);
      await put(Kind.repair, () => program[0].bodies[0][1].bodies[0], 0);

      expect(codeOf(program), '3(p(m|r)p(f))');
      expect(page.drops, fewestDrops);
      expect(page.dragged, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
