import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_scene/game_scene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VectorArt art;
  setUpAll(() async => art = await VectorArt.load(rootBundle));

  test('all icons and pictures load', () {
    expect(art.iconNames, hasLength(32));
    expect(art.pictureNames, {'bolt_top', 'bolt_front', 'broken', 'fixed', 'dock'});
  });

  test('an unknown name is an error', () {
    expect(() => VectorIcon(art, 'nothing', color: const Color(0xFF000000)), throwsArgumentError);
    expect(() => VectorPicture(art, 'nothing', size: 24), throwsArgumentError);
  });

  test('short and long colours are read', () {
    final colors = {for (final shape in art.picture('dock').shapes) shape.fill};
    expect(colors, containsAll(const [Color(0xFFFFFFFF), Color(0xFFFFB31F)]));
  });

  testWidgets('a wide picture keeps its shape', (tester) async {
    await tester.pumpWidget(Center(child: VectorPicture(art, 'bolt_front', size: 143)));
    expect(tester.getSize(find.byType(CustomPaint)), const Size(143, 118));
  });

  void useScreen(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget sheet(TextDirection direction, List<Widget> children) => Directionality(
    textDirection: direction,
    child: Container(
      color: const Color(0xFFFFFFFF),
      padding: const EdgeInsets.all(12),
      child: Wrap(spacing: 16, runSpacing: 16, children: children),
    ),
  );

  testWidgets('icons match the approved art', (tester) async {
    useScreen(tester, const Size(540, 520));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            for (final direction in TextDirection.values.reversed)
              Expanded(
                child: sheet(direction, [
                  for (final name in art.iconNames) VectorIcon(art, name, color: const Color(0xFF14204A), size: 48),
                ]),
              ),
          ],
        ),
      ),
    );
    await expectLater(find.byType(Column), matchesGoldenFile('goldens/icons.png'));
  });

  testWidgets('pictures match the approved art', (tester) async {
    useScreen(tester, const Size(720, 144));
    await tester.pumpWidget(
      sheet(TextDirection.rtl, [for (final name in art.pictureNames) VectorPicture(art, name, size: 120)]),
    );
    await expectLater(find.byType(Container), matchesGoldenFile('goldens/pictures.png'));
  });
}
