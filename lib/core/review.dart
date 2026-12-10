import 'dart:math';

import 'engine.dart';

/// Pure helpers that explain what went wrong in an answer. The task screens
/// turn these into the review shown after checking.

enum OpKind { ok, miss, extra, wrong }

/// One step of a word-by-word comparison. [target] is the expected word and
/// [said] the learner's word; either can be empty for [OpKind.miss]/[OpKind.extra].
class WordOp {
  const WordOp(this.kind, {this.target = '', this.said = ''});
  final OpKind kind;
  final String target, said;
  @override
  String toString() => '${kind.name}($target|$said)';
}

String _key(String w) => toks(w).join(' ');

/// Align the learner's words with the expected words. Runs of missing and
/// extra words between two matches are paired up as wrong words.
List<WordOp> alignWords(String target, String answer) {
  final a = target.split(RegExp(r'\s+')).where((w) => _key(w).isNotEmpty).toList();
  final b = answer.split(RegExp(r'\s+')).where((w) => _key(w).isNotEmpty).toList();
  final ka = a.map(_key).toList(), kb = b.map(_key).toList();
  final m = a.length, n = b.length;
  final d = List.generate(m + 1, (_) => List.filled(n + 1, 0));
  for (var i = m - 1; i >= 0; i--) {
    for (var j = n - 1; j >= 0; j--) {
      d[i][j] = ka[i] == kb[j] ? d[i + 1][j + 1] + 1 : max(d[i + 1][j], d[i][j + 1]);
    }
  }
  final out = <WordOp>[];
  final miss = <String>[], extra = <String>[];
  void flush() {
    final k = min(miss.length, extra.length);
    for (var x = 0; x < k; x++) {
      out.add(WordOp(OpKind.wrong, target: miss[x], said: extra[x]));
    }
    for (final t in miss.skip(k)) {
      out.add(WordOp(OpKind.miss, target: t));
    }
    for (final s in extra.skip(k)) {
      out.add(WordOp(OpKind.extra, said: s));
    }
    miss.clear();
    extra.clear();
  }

  var i = 0, j = 0;
  while (i < m || j < n) {
    if (i < m && j < n && ka[i] == kb[j]) {
      flush();
      out.add(WordOp(OpKind.ok, target: a[i], said: b[j]));
      i++;
      j++;
    } else if (j >= n || (i < m && d[i + 1][j] >= d[i][j + 1])) {
      miss.add(a[i++]);
    } else {
      extra.add(b[j++]);
    }
  }
  flush();
  return out;
}

int editDistance(String a, String b) {
  final d = List.generate(a.length + 1, (i) => List.generate(b.length + 1, (j) => i == 0 ? j : (j == 0 ? i : 0)));
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      d[i][j] = min(min(d[i - 1][j] + 1, d[i][j - 1] + 1), d[i - 1][j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
    }
  }
  return d[a.length][b.length];
}

/// Explain a wrong blank. [prefix] is the visible start of the word, [typed]
/// what the learner entered and [missing] the expected rest.
String spellNote(String prefix, String typed, String missing) {
  final t = typed.trim().toLowerCase(), c = missing.toLowerCase();
  if (t.isEmpty) return '未入力でした。';
  if (t == c) return '正解です。';
  final word = '$prefix$missing';
  if (c.startsWith(t)) return '途中まで合っています。残りは「${missing.substring(t.length)}」です。';
  if (t.length == c.length) {
    final diff = [for (var i = 0; i < c.length; i++) if (t[i] != c[i]) i];
    if (diff.length <= 2) {
      final where = diff.map((i) => '${prefix.length + i + 1}文字目（${t[i]} → ${c[i]}）').join('、');
      if (diff.length == 2 && diff[1] == diff[0] + 1 && t[diff[0]] == c[diff[1]] && t[diff[1]] == c[diff[0]]) {
        return '文字の順番が入れ替わっています：$where。';
      }
      return '綴りが違います：$where。';
    }
  }
  final dist = editDistance(t, c);
  if (dist == 1) return t.length < c.length ? '1文字抜けています（正しくは $word）。' : '1文字多いです（正しくは $word）。';
  if (dist <= 2) return '綴りが少し違います（正しくは $word）。';
  return '別の語になっています。文の意味から $word が入ります。';
}

const _stop = {
  'the', 'a', 'an', 'and', 'or', 'but', 'to', 'of', 'in', 'on', 'at', 'for', 'with', 'is', 'are', 'was', 'were', 'be', 'it',
  'i', 'you', 'he', 'she', 'we', 'they', 'my', 'your', 'his', 'her', 'our', 'their', 'this', 'that', 'there', 'have', 'has',
  'do', 'not', 'so', 'as', 'me', 'them', 'us', 'can', 'will', 'would', 'because', 'if', 'when', 'from', 'by', 'about', 'also',
};

const _alt = {
  'good': 'great, helpful, enjoyable', 'nice': 'pleasant, lovely', 'very': 'really, extremely', 'like': 'enjoy, prefer',
  'many': 'a lot of, plenty of', 'thing': 'item, idea, point', 'things': 'items, ideas, points', 'think': 'believe, feel',
  'big': 'large, huge', 'happy': 'glad, pleased', 'important': 'essential, valuable', 'interesting': 'fascinating, engaging',
  'people': 'others, everyone', 'fun': 'enjoyable, exciting', 'bad': 'harmful, unpleasant',
};

const _linkers = ['because', 'so ', 'for example', 'however', 'also', 'such as', 'therefore', 'first', 'finally', 'although', 'but '];

/// Concrete, offline notes on an open answer. Grammar itself is not judged.
List<String> writingNotes(String text, int minWords, {bool spoken = false}) {
  final notes = <String>[];
  final words = toks(text);
  if (words.length < minWords) {
    notes.add('語数が目安に足りません（${words.length} / $minWords語）。理由や具体例をあと${max(1, ((minWords - words.length) / 12).ceil())}文ほど足しましょう。');
  }
  if (!spoken) {
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final low = sentences.where((s) => RegExp(r'^[a-z]').hasMatch(s)).toList();
    if (low.isNotEmpty) {
      final head = low.first.split(RegExp(r'\s+')).take(3).join(' ');
      notes.add('文の最初は大文字にします：「$head …」${low.length > 1 ? 'ほか${low.length - 1}か所' : ''}。');
    }
    if (RegExp(r"(^|[^A-Za-z'])i([^A-Za-z]|$)").hasMatch(text)) notes.add('「i」は文の途中でも大文字の「I」にします。');
    if (text.trim().isNotEmpty && !RegExp(r'[.!?]["”’)]*$').hasMatch(text.trim())) notes.add('最後の文にピリオド（.）がありません。');
    final long = sentences.where((s) => wordCount(s) > 35).length;
    if (long > 0) notes.add('35語を超える長い文があります。2文に分けると読みやすくなります。');
    if (minWords >= 45 && sentences.length == 1 && words.length >= 10) notes.add('1文だけになっています。意見・理由・例を別々の文にしましょう。');
  }
  final counts = <String, int>{};
  for (final w in words.where((w) => !_stop.contains(w) && w.length > 2)) {
    counts[w] = (counts[w] ?? 0) + 1;
  }
  final rep = counts.entries.where((e) => e.value >= (words.length >= 60 ? 4 : 3)).toList()..sort((a, b) => b.value - a.value);
  for (final e in rep.take(2)) {
    final alt = _alt[e.key];
    notes.add('「${e.key}」を${e.value}回使っています。${alt != null ? '言い換えの例：$alt。' : '別の言い方も混ぜましょう。'}');
  }
  final lower = ' ${text.toLowerCase()} ';
  if (minWords >= 45 && words.length >= 15 && !_linkers.any(lower.contains)) {
    notes.add('理由をつなぐ語（because, so, for example など）を使うと説得力が増します。');
  }
  return notes;
}
