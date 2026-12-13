import 'package:flutter/services.dart';

/// Tidies English typed into sentence fields, whatever the keyboard does.
///
/// Keyboard hints such as [TextCapitalization.sentences] are ignored by some
/// keyboards (for example a Japanese flick keyboard in alphabet mode), so the
/// app fixes the text itself:
/// * capitalises the first letter of each sentence and the pronoun "I";
/// * adds a space after a word the keyboard commits from its composing region
///   (a picked suggestion or a confirmed word) when typing at the end;
/// * drops that space again when the next character is punctuation.
///
/// Text that is still being composed is left alone so the keyboard keeps working.
class EnglishTypingFormatter extends TextInputFormatter {
  const EnglishTypingFormatter();

  static final _letter = RegExp(r'[A-Za-z]');
  static final _punct = RegExp(r'[.,!?;:]');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (_composing(newValue)) return newValue;
    var text = newValue.text;
    var sel = newValue.selection;
    final atEnd = sel.isCollapsed && sel.baseOffset == text.length;

    // A word was just committed from the composing region: add a space after it.
    if (_composing(oldValue) && atEnd && text.length >= oldValue.text.length && text.isNotEmpty && _letter.hasMatch(text[text.length - 1])) {
      text = '$text ';
      sel = TextSelection.collapsed(offset: text.length);
    }

    // Punctuation typed right after a space that follows a word: "stay ." -> "stay."
    if (atEnd && text.length == oldValue.text.length + 1 && text.length >= 3) {
      final n = text.length;
      if (_punct.hasMatch(text[n - 1]) && text[n - 2] == ' ' && _letter.hasMatch(text[n - 3])) {
        text = '${text.substring(0, n - 2)}${text[n - 1]}';
        sel = TextSelection.collapsed(offset: text.length);
      }
    }

    text = capitaliseTyped(text);
    if (text == newValue.text && sel == newValue.selection) return newValue;
    return TextEditingValue(text: text, selection: sel);
  }

  static bool _composing(TextEditingValue v) => v.composing.isValid && !v.composing.isCollapsed;
}

/// Capitalises sentence starts and a finished pronoun "i" (also i'm, i've, i'll, i'd).
/// A trailing "i" is left alone because it may be the start of a longer word.
String capitaliseTyped(String s) {
  var t = s.replaceAllMapped(RegExp(r"\bi(?=[\s.,!?;:]|['’])"), (_) => 'I');
  t = t.replaceAllMapped(RegExp(r'(^\s*|[.!?]\s+)([a-z])'), (m) => '${m[1]}${m[2]!.toUpperCase()}');
  return t;
}
