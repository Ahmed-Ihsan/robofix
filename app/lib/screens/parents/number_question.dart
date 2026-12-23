import 'dart:math';

/// A sum that most young children cannot do in their head.
final class NumberQuestion {
  const NumberQuestion(this.first, this.second);

  /// Never the same as the [previous] one.
  factory NumberQuestion.random(Random random, {NumberQuestion? previous}) {
    while (true) {
      final question = NumberQuestion(
        leastFirst + random.nextInt(mostFirst - leastFirst + 1),
        leastSecond + random.nextInt(mostSecond - leastSecond + 1),
      );
      if ((question.first, question.second) != (previous?.first, previous?.second)) return question;
    }
  }

  static const leastFirst = 12;
  static const mostFirst = 19;
  static const leastSecond = 6;
  static const mostSecond = 9;

  final int first;
  final int second;

  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Reads both kinds of digits.
  bool accepts(String answer) {
    final digits = answer.trim().split('').map((letter) {
      final value = _arabicDigits.indexOf(letter);
      return value < 0 ? letter : '$value';
    });
    return int.tryParse(digits.join()) == first * second;
  }
}
