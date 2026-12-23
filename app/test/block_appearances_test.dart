import 'package:block_editor/block_editor.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/theme/app_editor_theme.dart';
import 'package:robofix/theme/number_style.dart';

import 'support/art.dart';

Node _block(String type, [Map<String, Object> fields = const {}, String? condition]) {
  final node = mvpLibrary.specs[type]!.create('n', fields: fields);
  return condition == null
      ? node
      : node.copyWith(inputs: {'condition': mvpLibrary.specs[condition]!.create('c', fields: fields)});
}

void main() {
  late EditorTheme theme;
  setUpAll(() async => theme = appEditorTheme(await loadArt()));

  Future<BuildContext> contextIn(
    WidgetTester tester,
    String language, [
    NumberStyle style = NumberStyle.western,
  ]) async {
    await pumpPhone(
      tester,
      const SizedBox(key: Key('here')),
      language: language,
      style: style,
    );
    return tester.element(find.byKey(const Key('here')));
  }

  test('every block has an appearance', () {
    expect(theme.appearances.keys.toSet(), {for (final spec in mvpLibrary.specs.all) spec.type});
  });

  for (final (language, labels) in [
    (
      'en',
      {
        _block('robot.move'): 'Move forward',
        _block('robot.turn', {'direction': 'left'}): 'Turn left',
        _block('robot.turn'): 'Turn right',
        _block('robot.repair'): 'Repair',
        _block('core.repeat', {'count': 2}): 'Repeat 2 times',
        _block('core.repeat', {'count': 6}): 'Repeat 6 times',
        _block('core.if'): 'If choose one',
        _block('core.if', {}, 'robot.on_broken'): 'If on a broken machine',
        _block('core.if_else', {'direction': 'left'}, 'robot.path_clear'): 'If path on the left is clear',
      },
    ),
    (
      'ar',
      {
        _block('robot.turn', {'direction': 'left'}): 'استدر يسارًا',
        _block('core.repeat', {'count': 2}): 'كرّر مرتين',
        _block('core.repeat', {'count': 6}): 'كرّر 6 مرات',
        _block('core.if'): 'إذا أي شرط؟',
        _block('core.if_else', {}, 'robot.path_clear'): 'إذا الطريق أمامه سالك',
      },
    ),
  ]) {
    testWidgets('labels in $language', (tester) async {
      final context = await contextIn(tester, language);
      for (final MapEntry(key: node, value: label) in labels.entries) {
        expect(plainLabel(context, node, theme), label);
      }
    });

    testWidgets('no token is left in $language', (tester) async {
      final context = await contextIn(tester, language);
      for (final spec in mvpLibrary.specs.all) {
        final node = spec.create('n');
        final look = theme.appearanceOf(spec.type);
        for (final text in [
          plainLabel(context, node, theme),
          look.paletteLabel(context),
          for (final role in CodeRole.values) look.meaning(context, node, role),
        ]) {
          expect(text, isNot(contains('[')));
          expect(text, isNotEmpty);
        }
      }
    });
  }

  testWidgets('Arabic digits', (tester) async {
    final context = await contextIn(tester, 'ar', NumberStyle.arabic);
    expect(plainLabel(context, _block('core.repeat', {'count': 6}), theme), 'كرّر ٦ مرات');
  });

  testWidgets('a loop without its number, as in a hint', (tester) async {
    final context = await contextIn(tester, 'en');
    expect(plainLabel(context, const Node(id: 'n', type: 'core.repeat'), theme), 'Repeat ? times');
  });

  testWidgets('meanings', (tester) async {
    final context = await contextIn(tester, 'en');
    for (final (node, role, meaning) in [
      (_block('robot.move'), CodeRole.head, 'move forward'),
      (_block('robot.turn', {'direction': 'left'}), CodeRole.head, 'turn left'),
      (_block('robot.turn'), CodeRole.head, 'turn right'),
      (_block('robot.repair'), CodeRole.head, 'repair the machine'),
      (_block('core.repeat', {'count': 4}), CodeRole.head, 'Repeat 4 times'),
      (_block('core.repeat'), CodeRole.emptyBody, 'nothing here yet'),
      (_block('core.if'), CodeRole.head, 'if … (no condition yet)'),
      (_block('core.if', {}, 'robot.on_broken'), CodeRole.head, 'if this machine is broken'),
      (_block('core.if', {}, 'robot.path_clear'), CodeRole.head, 'if the path ahead is clear'),
      (_block('core.if', {'direction': 'left'}, 'robot.path_clear'), CodeRole.head, 'if the path on the left is clear'),
      (
        _block('core.if_else', {'direction': 'right'}, 'robot.path_clear'),
        CodeRole.head,
        'if the path on the right is clear',
      ),
      (_block('core.if_else'), CodeRole.otherwise, 'else'),
    ]) {
      expect(theme.appearanceOf(node.type).meaning(context, node, role), meaning);
    }
  });

  testWidgets('what a screen reader says', (tester) async {
    final context = await contextIn(tester, 'ar', NumberStyle.arabic);
    final text = theme.texts.blockPosition(context, label: 'أصلِح', index: 1, total: 2, depth: 3);
    expect(text, 'أصلِح. الأمر ١ من ٢، المستوى ٣');
  });
}
