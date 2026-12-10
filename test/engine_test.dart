import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/data/content.dart';

void main() {
  group('text helpers', () {
    test('toks normalises case, punctuation and curly apostrophes', () {
      expect(toks('It’s a SUNNY day, isn\'t it?'), ["it's", 'a', 'sunny', 'day', "isn't", 'it']);
      expect(wordCount('  one two\nthree  '), 3);
    });

    test('lcs marks matched target words', () {
      final (n, hit) = lcs(['the', 'cat', 'sat', 'down'], ['the', 'dog', 'sat', 'down']);
      expect(n, 3);
      expect(hit, [true, false, true, true]);
    });

    test('matchScore is 1 for an exact transcription and penalises extra words', () {
      expect(matchScore('The bus was late.', 'the bus was late').$1, 1);
      expect(matchScore('The bus was late.', 'the bus was very late').$1, closeTo(.8, 1e-9));
      expect(matchScore('', 'anything').$1, 0);
    });

    test('heuristic grows with length and stays within 0..1', () {
      expect(heuristic('', 50), 0);
      final short = heuristic('I like it.', 50);
      final long = heuristic(List.filled(6, 'My family often walks in the park after dinner because it is quiet.').join(' '), 50);
      expect(short, lessThan(long));
      expect(long, lessThanOrEqualTo(1));
    });
  });

  group('parseBlanks', () {
    test('keeps the first half of each word visible', () {
      final s = parseBlanks('We [visited] a [museum] in [a] town.');
      final blanks = s.where((x) => x.isBlank).toList();
      expect(blanks.map((b) => '${b.prefix}|${b.missing}'), ['vis|ited', 'mus|eum']);
      // A one-letter word keeps its letter and has nothing to type, so it is plain text.
      expect(s.where((x) => !x.isBlank).map((x) => x.text).join(), contains('town.'));
    });
  });

  group('content', () {
    test('every task type has a pool and ids are unique', () {
      final ids = <String>{};
      for (final t in TaskType.values.where((t) => t != TaskType.rs)) {
        expect(t.pool, isNotEmpty, reason: t.name);
        for (final it in t.pool) {
          expect(ids.add(it.id), isTrue, reason: 'duplicate id ${it.id}');
          expect(it.lvl, inInclusiveRange(1, 3));
        }
      }
    });

    test('word list is balanced between real and invented words', () {
      final real = kWords.where((w) => w.real).length;
      expect(real, kWords.length - real);
      expect(kWords.map((w) => w.w).toSet().length, kWords.length);
    });

    test('fill-in-the-blank passages all contain blanks', () {
      for (final it in kFillBlanks) {
        expect(parseBlanks(it.text!).where((s) => s.isBlank), isNotEmpty, reason: it.id);
      }
    });
  });
}
