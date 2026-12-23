import 'package:flutter/foundation.dart';

/// A piece of a block's label.
@immutable
sealed class LabelPart {
  const LabelPart(this._value);

  final String _value;

  @override
  bool operator ==(Object other) => other is LabelPart && other.runtimeType == runtimeType && other._value == _value;

  @override
  int get hashCode => Object.hash(runtimeType, _value);

  @override
  String toString() => '$runtimeType($_value)';
}

final class TextPart extends LabelPart {
  const TextPart(super.text);

  String get text => _value;
}

/// The place of a small control, written as `[count]` in the label.
final class TokenPart extends LabelPart {
  const TokenPart(super.name);

  String get name => _value;
}

final _token = RegExp(r'\[(\w+)\]');

/// Splits `Repeat [count] times` into text and tokens, in the order of the
/// language.
List<LabelPart> splitLabel(String label) {
  final parts = <LabelPart>[];
  var end = 0;
  for (final match in _token.allMatches(label)) {
    if (match.start > end) parts.add(TextPart(label.substring(end, match.start)));
    parts.add(TokenPart(match[1]!));
    end = match.end;
  }
  if (end < label.length) parts.add(TextPart(label.substring(end)));
  return parts;
}
