import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/data/content.dart';

void main() {
  group('text helpers', () {
    test('toks normalises case, punctuation and curly apostrophes', () {
      expect(toks('It’s a SUNNY day, isn\'t it?'), ["it's", 'a', 'sunny', 'day', "isn't", 'it']);
      expect(wordCount('  one two\nthree  '), 3);
    });

    test('tidyTranscript capitalises sentence starts and the pronoun I', () {
      expect(tidyTranscript('  i think   i\'m ready. it is fine '), "I think I'm ready. It is fine");
      expect(tidyTranscript('yes i’ve seen it! is it in the box? i'), 'Yes I’ve seen it! Is it in the box? I');
      expect(tidyTranscript('it is in the city'), 'It is in the city');
      expect(tidyTranscript(''), '');
    });

    test('startsNewSegment tells a restarted partial from a revision', () {
      expect(startsNewSegment('learning to cook is a useful', 'skill'), isTrue);
      expect(startsNewSegment('learning to cook', 'students living alone'), isTrue);
      expect(startsNewSegment('running running to cook', 'learning to cook is'), isFalse);
      expect(startsNewSegment('learning to', 'learning to cook'), isFalse);
      expect(startsNewSegment('', 'hello'), isFalse);
      expect(startsNewSegment('hello', ''), isFalse);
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

    test('every format has plenty of items at every level', () {
      const minPerLevel = {TaskType.rc: 6, TaskType.fb: 12, TaskType.lt: 15, TaskType.ra: 9, TaskType.ir: 3, TaskType.wp: 1, TaskType.rw: 5, TaskType.sp: 5};
      for (final e in minPerLevel.entries) {
        for (final lvl in [1, 2, 3]) {
          expect(e.key.pool.where((x) => x.lvl == lvl).length, greaterThanOrEqualTo(e.value), reason: '${e.key.name} lvl $lvl');
        }
      }
      for (final lvl in [1, 2, 3]) {
        expect(kWords.where((w) => w.lvl == lvl && w.real).length, greaterThanOrEqualTo(50));
        expect(kWords.where((w) => w.lvl == lvl && !w.real).length, greaterThanOrEqualTo(50));
      }
    });

    test('items carry the fields their format needs', () {
      for (final it in kReadComplete) {
        expect(it.title, isNotNull);
        expect(parseBlanks(it.text!).where((s) => s.isBlank).length, greaterThanOrEqualTo(8), reason: it.id);
      }
      for (final it in [...kListenType, ...kReadAloud]) {
        expect(wordCount(it.text!), greaterThanOrEqualTo(5), reason: it.id);
      }
      for (final it in [...kFillBlanks]) {
        expect(it.ja, isNotEmpty, reason: it.id);
      }
      for (final it in [...kReadWrite, ...kReadSpeak]) {
        expect(it.prompt, isNotEmpty, reason: it.id);
      }
      const scenes = {'park', 'kitchen', 'rain', 'beach', 'cafe', 'snow', 'library', 'market', 'station', 'classroom', 'camping', 'office'};
      for (final it in kPhotos) {
        expect(scenes, contains(it.scene), reason: it.id);
        expect(wordCount(it.model!), greaterThanOrEqualTo(25), reason: it.id);
      }
      expect(kPhotos.map((x) => x.scene).toSet().length, kPhotos.length);
      for (final it in kInteractive) {
        expect(it.questions, hasLength(3), reason: it.id);
        for (final q in it.questions) {
          expect(q.options, hasLength(4), reason: it.id);
          expect(q.answer, inInclusiveRange(0, 3), reason: it.id);
          expect(q.options.toSet(), hasLength(4), reason: it.id);
        }
      }
    });

    test('fill-in-the-blank passages all contain blanks', () {
      for (final it in kFillBlanks) {
        expect(parseBlanks(it.text!).where((s) => s.isBlank), isNotEmpty, reason: it.id);
      }
    });
  });
}
