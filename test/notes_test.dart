import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/core/review.dart';
import 'package:kumo/data/content.dart';
import 'package:kumo/data/notes_blanks.dart';
import 'package:kumo/data/notes_open_speak.dart';
import 'package:kumo/data/notes_open_write.dart';
import 'package:kumo/data/notes_passages.dart';
import 'package:kumo/data/notes_sentences.dart';
import 'package:kumo/data/notes_words.dart';

/// Every item must ship with its explanation (Issue #19).
void main() {
  test('every Read and Select word has a note', () {
    for (final w in kWords) {
      if (w.real) {
        final n = kWordNotes[w.w];
        expect(n, isNotNull, reason: w.w);
        final stem = w.w.length > 4 ? w.w.substring(0, w.w.length - 1) : w.w;
        expect(toks(n!.$2).any((t) => t.startsWith(stem)), isTrue, reason: 'example for ${w.w} should use the word');
      } else {
        expect(kFakeNotes[w.w], isNotNull, reason: w.w);
      }
    }
    expect(kWordNotes.length, kWords.where((w) => w.real).length);
    expect(kFakeNotes.length, kWords.where((w) => !w.real).length);
  });

  test('every blank word has a note and every passage a translation', () {
    for (final it in [...kReadComplete, ...kFillBlanks]) {
      for (final b in parseBlanks(it.text!).where((s) => s.isBlank)) {
        expect(kBlankNotes['${b.prefix}${b.missing}'.toLowerCase()], isNotNull, reason: '${it.id} ${b.prefix}${b.missing}');
      }
    }
    for (final it in [...kReadComplete, ...kInteractive]) {
      expect(kPassageJa[it.id], isNotNull, reason: it.id);
    }
    for (final it in kFillBlanks) {
      expect(it.ja, isNotNull, reason: it.id);
    }
  });

  test('every Listen and Type and Read Aloud sentence has a translation and a point', () {
    for (final it in [...kListenType, ...kReadAloud]) {
      final n = kSentenceNotes[it.id];
      expect(n, isNotNull, reason: it.id);
      expect(n!.$1.isNotEmpty && n.$2.isNotEmpty, isTrue, reason: it.id);
    }
  });

  test('every Interactive Reading question has a detailed note', () {
    for (final it in kInteractive) {
      expect(kQuestionNotes[it.id]?.length, it.questions.length, reason: it.id);
    }
  });

  test('every open task has a translation, a model answer and a tip', () {
    for (final it in kPhotos) {
      expect(kPhotoNotes[it.id], isNotNull, reason: it.id);
    }
    for (final (items, notes, minWords) in [(kReadWrite, kWriteNotes, 50), (kReadSpeak, kSpeakNotes, 45)]) {
      for (final it in items) {
        final n = notes[it.id];
        expect(n, isNotNull, reason: it.id);
        expect(wordCount(n!.$2), greaterThanOrEqualTo(minWords), reason: '${it.id} model answer is too short');
        expect(writingNotes(n.$2, minWords).where((s) => s.contains('語数') || s.contains('大文字') || s.contains('ピリオド')), isEmpty,
            reason: '${it.id} model answer should pass the app\'s own checks');
      }
    }
  });
}
