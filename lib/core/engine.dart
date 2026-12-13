import 'dart:math';

import '../data/content.dart';
import '../data/models.dart';

/// The nine practice formats. Names follow the public DET task names.
enum TaskType {
  rs('Read and Select', '実在する英単語を選ぶ', Skill.reading, 60, 0xFF2F7BFF),
  rc('Read and Complete', '文章の単語を補う', Skill.reading, 180, 0xFF7A5CFF),
  fb('Fill in the Blanks', '文の空所を埋める', Skill.writing, 60, 0xFFE8590C),
  lt('Listen and Type', '聞いた文を書き取る', Skill.listening, 75, 0xFF0CA678),
  ra('Read Aloud', '英文を音読する', Skill.speaking, 40, 0xFFF03E5A),
  ir('Interactive Reading', '長文を読んで答える', Skill.reading, 300, 0xFF1C7ED6),
  wp('Write About the Photo', '写真を英語で描写する', Skill.writing, 90, 0xFFD6336C),
  rw('Read, Then Write', 'お題について書く', Skill.writing, 300, 0xFF9C36B5),
  sp('Read, Then Speak', 'お題について話す', Skill.speaking, 120, 0xFFF08C00);

  const TaskType(this.en, this.ja, this.skill, this.seconds, this.color);
  final String en;
  final String ja;
  final Skill skill;
  final int seconds;
  final int color;

  List<Item> get pool => switch (this) {
        TaskType.rs => const [],
        TaskType.rc => kReadComplete,
        TaskType.fb => kFillBlanks,
        TaskType.lt => kListenType,
        TaskType.ra => kReadAloud,
        TaskType.ir => kInteractive,
        TaskType.wp => kPhotos,
        TaskType.rw => kReadWrite,
        TaskType.sp => kReadSpeak,
      };

  /// Formats whose misses are re-asked at the end of the same session.
  bool get retryable => const {TaskType.rc, TaskType.fb, TaskType.lt, TaskType.ir, TaskType.ra}.contains(this);
}

enum Skill { reading, listening, writing, speaking }

/// DET-style subscores, each combining two skills.
const kSubscores = <(String, String, List<Skill>)>[
  ('Literacy', '読む＋書く', [Skill.reading, Skill.writing]),
  ('Comprehension', '読む＋聞く', [Skill.reading, Skill.listening]),
  ('Conversation', '聞く＋話す', [Skill.listening, Skill.speaking]),
  ('Production', '書く＋話す', [Skill.writing, Skill.speaking]),
];

class Task {
  Task(this.type, this.item, {this.words = const [], this.review = false, this.retry = false});
  final TaskType type;
  final Item item;
  final List<Word> words;
  final bool review;
  final bool retry;
  Task asRetry() => Task(type, item, words: words, retry: true);
}

/// Spaced-repetition intervals in days, indexed by box.
const kIntervals = [1, 2, 4, 8, 16, 32];

// ---------- text helpers ----------
List<String> toks(String s) => s
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ')
    .split(RegExp(r'\s+'))
    .where((t) => t.isNotEmpty)
    .toList();

int wordCount(String s) => toks(s).length;

/// True when a new partial speech result starts a fresh segment rather than
/// revising [previous]. After a pause the device recogniser restarts its partial
/// results from empty, which would otherwise wipe the words already shown.
bool startsNewSegment(String previous, String next) {
  final a = toks(previous), b = toks(next);
  if (a.isEmpty || b.isEmpty) return false;
  if (b.length < a.length * .6) return true;
  return !b.any(a.contains);
}

/// Tidies speech-recognition output for display: capitalises the first letter
/// of each sentence and the pronoun "I" (also in i'm, i've, i'll, i'd).
String tidyTranscript(String s) {
  var t = s.trim().replaceAll(RegExp(r'\s+'), ' ');
  t = t.replaceAllMapped(RegExp(r"\bi(?=$|[\s.,!?;:]|['’](?:m|ve|ll|d)\b)"), (_) => 'I');
  t = t.replaceAllMapped(RegExp(r'(^|[.!?]\s+)([a-z])'), (m) => '${m[1]}${m[2]!.toUpperCase()}');
  return t;
}

/// Longest common subsequence of word lists. Returns the length and which words of [a] were matched.
(int, List<bool>) lcs(List<String> a, List<String> b) {
  final m = a.length, n = b.length;
  final d = List.generate(m + 1, (_) => List.filled(n + 1, 0));
  for (var i = m - 1; i >= 0; i--) {
    for (var j = n - 1; j >= 0; j--) {
      d[i][j] = a[i] == b[j] ? d[i + 1][j + 1] + 1 : max(d[i + 1][j], d[i][j + 1]);
    }
  }
  final hit = List.filled(m, false);
  var i = 0, j = 0;
  while (i < m && j < n) {
    if (a[i] == b[j]) {
      hit[i] = true;
      i++;
      j++;
    } else if (d[i + 1][j] >= d[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return (d[0][0], hit);
}

/// Score a transcription against a target sentence (0..1).
(double, List<bool>) matchScore(String target, String answer) {
  final a = toks(target), b = toks(answer);
  if (a.isEmpty) return (0, const []);
  final (n, hit) = lcs(a, b);
  return (n / max(a.length, b.length), hit);
}

/// Offline estimate for open writing/speaking answers: length, variety and sentence count.
double heuristic(String ans, int minWords) {
  final t = toks(ans);
  if (t.isEmpty) return 0;
  final uniq = t.toSet().length / t.length;
  final sentences = max(1, RegExp(r'[.!?]').allMatches(ans).length);
  return min(1.0, .65 * min(1.0, t.length / minWords) + .2 * min(1.0, uniq * 1.3) + .15 * min(1.0, sentences / 2));
}

/// A passage segment: plain text, or a word whose second half the learner types.
class Segment {
  const Segment.text(this.text)
      : prefix = '',
        missing = '';
  const Segment.blank(this.prefix, this.missing) : text = '';
  final String text;
  final String prefix;
  final String missing;
  bool get isBlank => missing.isNotEmpty;
}

/// Parse `[word]` markers. The first half (rounded down, at least one letter) stays visible.
List<Segment> parseBlanks(String src) {
  final out = <Segment>[];
  var last = 0;
  for (final m in RegExp(r'\[([a-zA-Z]+)\]').allMatches(src)) {
    if (m.start > last) out.add(Segment.text(src.substring(last, m.start)));
    final w = m.group(1)!;
    final k = max(1, w.length ~/ 2);
    out.add(Segment.blank(w.substring(0, k), w.substring(k)));
    last = m.end;
  }
  if (last < src.length) out.add(Segment.text(src.substring(last)));
  return out;
}
