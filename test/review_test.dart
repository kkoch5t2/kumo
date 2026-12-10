import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/review.dart';
import 'package:kumo/data/content.dart';
import 'package:kumo/data/gloss.dart';

String ops(String t, String a) => alignWords(t, a).where((o) => o.kind != OpKind.ok).join(' ');

void main() {
  group('alignWords', () {
    test('an exact answer is all ok, ignoring case and punctuation', () {
      expect(alignWords('The bus was late.', 'the bus was late').every((o) => o.kind == OpKind.ok), isTrue);
    });

    test('pairs a substituted word and reports missing and extra words', () {
      expect(ops('I left my keys on the table.', 'I left the keys on table'), 'wrong(my|the) miss(the|)');
      expect(ops('We had pasta.', 'We had some pasta.'), 'extra(|some)');
      expect(ops('Could you pass the salt?', ''), 'miss(Could|) miss(you|) miss(pass|) miss(the|) miss(salt?|)');
    });

    test('keeps the order of the target sentence', () {
      final a = alignWords('one two three four', 'one too three for');
      expect(a.map((o) => o.target), ['one', 'two', 'three', 'four']);
      expect(a.where((o) => o.kind == OpKind.wrong).map((o) => o.said), ['too', 'for']);
    });
  });

  group('spellNote', () {
    test('explains each kind of blank mistake', () {
      expect(spellNote('rem', '', 'ember'), contains('未入力'));
      expect(spellNote('rem', 'em', 'ember'), contains('「ber」'));
      expect(spellNote('rem', 'embar', 'ember'), allOf(contains('7文字目'), contains('a → e')));
      expect(spellNote('rem', 'embre', 'ember'), contains('入れ替わ'));
      expect(spellNote('rem', 'embr', 'ember'), contains('1文字抜け'));
      expect(spellNote('rem', 'emberr', 'ember'), contains('1文字多い'));
      expect(spellNote('rem', 'ain', 'ember'), contains('remember'));
    });
  });

  group('writingNotes', () {
    test('flags short answers, lower-case starts, lone i and a missing period', () {
      final n = writingNotes('i like my park. it is quiet', 50);
      expect(n.join('\n'), allOf(contains('語数'), contains('大文字'), contains('「i」'), contains('ピリオド')));
    });

    test('flags heavy repetition and suggests alternatives', () {
      final text = List.filled(4, 'The food was good and the service was good too.').join(' ');
      expect(writingNotes(text, 20).join('\n'), contains('「good」'));
    });

    test('a tidy answer gets no notes, and spoken answers skip punctuation checks', () {
      const tidy = 'My favorite place to relax is the small park near my home. I go there after work because it is quiet. '
          'For example, I often read a book under a tall tree. Sometimes I meet my neighbors and we talk about our day. '
          'It helps me forget my stress and sleep better.';
      expect(writingNotes(tidy, 50), isEmpty);
      expect(writingNotes('i think it is fun', 5, spoken: true).where((n) => n.contains('大文字') || n.contains('ピリオド')), isEmpty);
    });
  });

  test('every real word in Read and Select has a Japanese meaning', () {
    for (final w in kWords.where((w) => w.real)) {
      expect(kGloss[w.w], isNotNull, reason: w.w);
    }
  });
}
