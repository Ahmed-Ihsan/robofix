import 'package:flutter/widgets.dart';

/// The digits of the interface. Python always keeps 0–9.
enum NumberStyle { western, arabic }

const _arabicZero = 0x0660;

final _digit = RegExp('[0-9]');
final _token = RegExp(r'\[(\w+)\]');

String showDigits(String text, NumberStyle style) => switch (style) {
  NumberStyle.western => text,
  NumberStyle.arabic => text.replaceAllMapped(
    _digit,
    (match) => String.fromCharCode(_arabicZero + int.parse(match[0]!)),
  ),
};

/// Replaces every `[token]` in a translated text.
String fill(String text, Map<String, Object> values, NumberStyle style) => text.replaceAllMapped(_token, (match) {
  final value = values[match[1]];
  if (value == null) throw ArgumentError('No value for ${match[0]} in "$text"');
  return showDigits('$value', style);
});

/// The digits chosen in the settings, for everything below it.
class NumberStyleScope extends InheritedWidget {
  const NumberStyleScope({required this.style, required super.child, super.key});

  final NumberStyle style;

  static NumberStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NumberStyleScope>()?.style ?? NumberStyle.western;

  @override
  bool updateShouldNotify(NumberStyleScope oldWidget) => oldWidget.style != style;
}
