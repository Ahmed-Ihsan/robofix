import 'package:block_editor/block_editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a token in the middle', () {
    expect(splitLabel('Repeat [count] times'), const [TextPart('Repeat '), TokenPart('count'), TextPart(' times')]);
  });
  test('a token at the end', () => expect(splitLabel('كرّر [count]'), const [TextPart('كرّر '), TokenPart('count')]));
  test('no token', () => expect(splitLabel('Repair'), const [TextPart('Repair')]));
}
