import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/theme/number_style.dart';

void main() {
  test('Arabic digits', () => expect(showDigits('المستويين 8 و9', NumberStyle.arabic), 'المستويين ٨ و٩'));
  test('western digits stay', () => expect(showDigits('Level 10', NumberStyle.western), 'Level 10'));
  test('fill replaces every token', () {
    expect(fill('Hint [n] of [total]', {'n': 1, 'total': 3}, NumberStyle.western), 'Hint 1 of 3');
  });
  test('fill uses the digit style', () => expect(fill('الغرفة [n]', {'n': 2}, NumberStyle.arabic), 'الغرفة ٢'));
  test('a missing value is an error', () {
    expect(() => fill('Level [n]', const {}, NumberStyle.western), throwsArgumentError);
  });
}
