import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/screens/parents/number_question.dart';

void main() {
  test('1,000 questions are in range, and never the same twice in a row', () {
    final random = Random(1);
    NumberQuestion? previous;
    for (var i = 0; i < 1000; i++) {
      final question = NumberQuestion.random(random, previous: previous);
      expect(question.first, inInclusiveRange(12, 19));
      expect(question.second, inInclusiveRange(6, 9));
      expect((question.first, question.second), isNot((previous?.first, previous?.second)));
      previous = question;
    }
  });

  test('answers', () {
    const question = NumberQuestion(17, 6);
    for (final right in ['102', '١٠٢', ' 102 ', '1٠2']) {
      expect(question.accepts(right), isTrue, reason: right);
    }
    for (final wrong in ['', ' ', '101', '١٠١', 'abc', '10 2', '1' * 500, '١' * 500, '102.0']) {
      expect(question.accepts(wrong), isFalse, reason: wrong);
    }
  });
}
