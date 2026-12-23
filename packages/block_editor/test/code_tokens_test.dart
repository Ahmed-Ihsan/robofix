import 'package:block_editor/src/code_panel/code_tokens.dart';
import 'package:block_packs/block_packs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:program_model/program_model.dart';

import 'support/levels.dart';

void main() {
  test('finds keywords and calls', () {
    expect(codeTokens('for step in range(6):'), [
      (text: 'for', kind: CodeTokenKind.keyword),
      (text: ' step ', kind: CodeTokenKind.plain),
      (text: 'in', kind: CodeTokenKind.keyword),
      (text: ' ', kind: CodeTokenKind.plain),
      (text: 'range', kind: CodeTokenKind.call),
      (text: '(6):', kind: CodeTokenKind.plain),
    ]);
    expect(codeTokens('robot.turn_left()'), [
      (text: 'robot.', kind: CodeTokenKind.plain),
      (text: 'turn_left', kind: CodeTokenKind.call),
      (text: '()', kind: CodeTokenKind.plain),
    ]);
  });

  test('an empty slot is plain, and a keyword inside a name does not count', () {
    expect(codeTokens('if ___:').last, (text: ' ___:', kind: CodeTokenKind.plain));
    expect(codeTokens('information()').first, (text: 'information', kind: CodeTokenKind.call));
    expect(codeTokens(''), isEmpty);
  });

  test('no text is lost', () {
    for (final number in [1, 2, 3, 4, 5, 7, 8, 9, 10]) {
      for (final line in codeView(loadLevel(number).solution!, mvpLibrary.emitters)) {
        expect(codeTokens(line.text).map((token) => token.text).join(), line.text);
      }
    }
  });
}
