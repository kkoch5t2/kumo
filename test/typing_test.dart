import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/ui/typing.dart';

TextEditingValue v(String t, {TextRange composing = TextRange.empty}) => TextEditingValue(
  text: t,
  selection: TextSelection.collapsed(offset: t.length),
  composing: composing,
);

String type(String before, String after, {bool wasComposing = false, bool isComposing = false}) {
  final old = v(before, composing: wasComposing ? TextRange(start: 0, end: before.length) : TextRange.empty);
  final now = v(after, composing: isComposing ? TextRange(start: 0, end: after.length) : TextRange.empty);
  final out = const EnglishTypingFormatter().formatEditUpdate(old, now);
  expect(out.selection.baseOffset, lessThanOrEqualTo(out.text.length));
  return out.text;
}

void main() {
  test('capitalises the first letter typed letter by letter', () {
    expect(type('We ', 'We i'), 'We i'); // may become "it"
    expect(type('i', 'i '), 'I ');
    expect(type('', 'w'), 'W');
    expect(type('The bus is late. t', 'The bus is late. th'), 'The bus is late. Th');
    expect(type('', "i'm here"), "I'm here");
  });

  test('leaves composing text alone and spaces a committed word', () {
    expect(type('', 'would', isComposing: true), 'would');
    expect(type('would', 'would', wasComposing: true), 'Would ');
    expect(type('I would ', 'I would rather', wasComposing: true), 'I would rather ');
    expect(type('I ', 'I i', wasComposing: true), 'I I ');
  });

  test('does not add a space after punctuation or when editing mid-text', () {
    expect(type('Stay', 'Stay.', wasComposing: true), 'Stay.');
    final old = TextEditingValue(text: 'ab cd', selection: const TextSelection.collapsed(offset: 2), composing: const TextRange(start: 0, end: 2));
    final now = TextEditingValue(text: 'abx cd', selection: const TextSelection.collapsed(offset: 3));
    expect(const EnglishTypingFormatter().formatEditUpdate(old, now).text, 'Abx cd');
  });

  test('drops the auto space before punctuation', () {
    expect(type('I would rather stay ', 'I would rather stay .'), 'I would rather stay.');
    expect(type('Yes ', 'Yes ,'), 'Yes,');
  });
}
