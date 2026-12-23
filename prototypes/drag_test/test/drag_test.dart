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

  testWidgets('a block held still at the edge lands where the finger is after scrolling', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DragTestApp());
    final page = tester.state(find.byType(DragTestPage)) as dynamic;
    final program = page.program as List<Block>;
    page.change(() => program.addAll(List.generate(14, (_) => Block(Kind.move))));
    await tester.pump();

    final tile = find.descendant(of: find.byType(ListView), matching: find.byIcon(Kind.repair.icon));
    final hand = await tester.startGesture(tester.getCenter(tile));
    await hand.moveBy(const Offset(0, -30));
    await tester.pump();
    final bench = tester.getRect(find.byKey(page.benchKey as Key));
    final finger = Offset(180, bench.bottom - 20);
    await hand.moveTo(finger);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    double distance(Gap gap) => (tester.getCenter(find.byKey(gap.key)).dy - finger.dy).abs();
    final nearest = (page.gaps as List<Gap>).reduce((a, b) => distance(a) <= distance(b) ? a : b).index;
    expect((page.scroll as ScrollController).offset, greaterThan(100));
    await hand.up();
    await tester.pump(const Duration(milliseconds: 300));

    final landed = program.indexWhere((block) => block.kind == Kind.repair);
    expect(landed, closeTo(nearest, 1));
    await tester.pumpWidget(const SizedBox());
  });

  for (final arabic in [true, false]) {
    for (final longPress in [true, false]) {
      final way = longPress ? 'a long press' : 'its handle';
      testWidgets('a placed block can be moved by $way, ${arabic ? 'Arabic' : 'English'}', (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const DragTestApp());
        if (!arabic) await tester.tap(find.text('English'));
        await tester.pumpAndSettle();
        final page = tester.state(find.byType(DragTestPage)) as dynamic;
        final program = page.program as List<Block>;
        final repeat = Block(Kind.repeat);
        final move = Block(Kind.move);
        page.change(() => program.addAll([repeat, move]));
        await tester.pump();

        // Twice: a drag that fails to end also blocks the next one.
        for (final list in [repeat.bodies[0], program]) {
          final bench = find.byKey(page.benchKey as Key);
          final grip = longPress
              ? find.descendant(of: bench, matching: find.byIcon(Kind.move.icon))
              : find.descendant(
                  of: find
                      .ancestor(
                        of: find.descendant(of: bench, matching: find.byIcon(Kind.move.icon)),
                        matching: find.byType(Row),
                      )
                      .first,
                  matching: find.byIcon(Icons.drag_indicator),
                );
          final hand = await tester.startGesture(tester.getCenter(grip));
          if (longPress) await tester.pump(const Duration(milliseconds: 400));
          await hand.moveBy(const Offset(0, 25));
          await tester.pump();
          expect(tester.takeException(), isNull);
          for (var i = 0; i < 3; i++) {
            final gap = (page.gaps as List<Gap>).firstWhere((gap) => identical(gap.list, list) && gap.index == 0);
            await hand.moveTo(tester.getCenter(find.byKey(gap.key)));
            await tester.pump(const Duration(milliseconds: 120));
          }
          await hand.up();
          await tester.pump(const Duration(milliseconds: 300));

          expect(list.first, same(move));
          expect(page.dragged, isNull);
          // One icon in the palette and one on the bench: no copy floats on the screen.
          expect(find.byIcon(Kind.move.icon), findsNWidgets(2));
        }
        expect(codeOf(program), 'm3()');
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
