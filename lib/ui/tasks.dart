import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/review.dart';
import '../data/gloss.dart';
import '../data/notes_blanks.dart';
import '../data/notes_open_speak.dart';
import '../data/notes_open_write.dart';
import '../data/notes_passages.dart';
import '../data/notes_sentences.dart';
import '../data/notes_words.dart';
import '../services/platform.dart';
import 'scenes.dart';
import 'theme.dart';
import 'typing.dart';

class TaskResult {
  const TaskResult(this.score, {this.detail, this.words = const []});
  final double score;
  final Widget? detail;
  final List<(String, bool)> words;
}

/// Base for the nine task screens. The session asks [ready] and calls [check].
abstract class TaskView extends StatefulWidget {
  const TaskView({super.key, required this.task, required this.onChanged});
  final Task task;
  final VoidCallback onChanged;

  static TaskView of(Task t, GlobalKey<TaskViewState> key, VoidCallback onChanged) => switch (t.type) {
        TaskType.rs => ReadSelectView(key: key, task: t, onChanged: onChanged),
        TaskType.rc || TaskType.fb => BlanksView(key: key, task: t, onChanged: onChanged),
        TaskType.lt => ListenTypeView(key: key, task: t, onChanged: onChanged),
        TaskType.ra => ReadAloudView(key: key, task: t, onChanged: onChanged),
        TaskType.ir => InteractiveReadingView(key: key, task: t, onChanged: onChanged),
        TaskType.wp || TaskType.rw => WritingView(key: key, task: t, onChanged: onChanged),
        TaskType.sp => SpeakView(key: key, task: t, onChanged: onChanged),
      };
}

abstract class TaskViewState<T extends TaskView> extends State<T> {
  bool get ready;
  bool checked = false;
  Future<TaskResult> check();
}

const _enStyle = TextStyle(fontSize: 18, height: 1.6, letterSpacing: .1);

Widget _instr(BuildContext c, String s) => Padding(padding: const EdgeInsets.only(top: 4, bottom: 12), child: Text(s, style: TextStyle(color: K.text(c), fontSize: 15, fontWeight: FontWeight.w600)));

// ---------------- review helpers ----------------
Widget _head(BuildContext c, String s) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(s, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: K.mute(c), letterSpacing: .3)),
    );

/// Words with ok/bad colouring, used for both the expected and the given answer.
Widget _marked(BuildContext c, List<(String, bool)> words, {String empty = '（未入力）'}) {
  if (words.isEmpty) return Text(empty, style: TextStyle(color: K.mute(c)));
  return Wrap(spacing: 6, runSpacing: 4, children: [
    for (final (w, ok) in words)
      Text(w,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ok ? K.okDark : K.bad,
            decoration: ok ? null : TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
            decorationColor: K.bad,
          )),
  ]);
}

/// A bullet line: a coloured tag followed by text.
Widget _point(BuildContext c, String tag, Color color, InlineSpan body) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.only(top: 2, right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(8)),
          child: Text(tag, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
        ),
        Expanded(child: Text.rich(body, style: TextStyle(fontSize: 15, height: 1.45, color: K.text(c)))),
      ]),
    );

/// A block of explanation text, e.g. a translation or a study point.
Widget _note(BuildContext c, String head, String? body) => body == null
    ? const SizedBox.shrink()
    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _head(c, head),
        Text(body, style: TextStyle(fontSize: 15, height: 1.55, color: K.text(c))),
      ]);

/// Translation and study point for a Listen and Type / Read Aloud sentence.
Widget _sentenceNotes(String id) => Builder(builder: (c) {
      final n = kSentenceNotes[id];
      if (n == null) return const SizedBox.shrink();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_note(c, '訳', n.$1), _note(c, '解説', n.$2)]);
    });

TextSpan _bad(String s) => TextSpan(text: s, style: const TextStyle(color: K.bad, fontWeight: FontWeight.w700, decoration: TextDecoration.lineThrough, decorationColor: K.bad));
TextSpan _good(String s) => TextSpan(text: s, style: const TextStyle(color: K.okDark, fontWeight: FontWeight.w800));

/// Review for Listen and Type and Read Aloud: the expected sentence, the
/// learner's version and each kind of mistake.
Widget _sentenceReview(String target, String answer, {required bool spoken}) => Builder(builder: (c) {
      final ops = alignWords(target, answer);
      final wrong = ops.where((o) => o.kind == OpKind.wrong).toList();
      final miss = ops.where((o) => o.kind == OpKind.miss).toList();
      final extra = ops.where((o) => o.kind == OpKind.extra).toList();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _head(c, '正解の文'),
        _marked(c, [for (final o in ops) if (o.kind != OpKind.extra) (o.target, o.kind == OpKind.ok)]),
        _head(c, spoken ? '認識されたあなたの発話' : 'あなたの入力'),
        _marked(c, [for (final o in ops) if (o.kind != OpKind.miss) (o.said, o.kind == OpKind.ok)], empty: spoken ? '（認識されませんでした）' : '（未入力）'),
        _head(c, 'どこが違ったか'),
        if (wrong.isEmpty && miss.isEmpty && extra.isEmpty) const Text('全部合っています。'),
        for (final o in wrong)
          _point(c, spoken ? '言い間違い' : '書き間違い', K.bad, TextSpan(children: [_bad(o.said), const TextSpan(text: '  →  '), _good(o.target)])),
        if (miss.isNotEmpty)
          _point(c, spoken ? '読み飛ばし' : '聞き逃し', K.sunDark, TextSpan(children: [_good(miss.map((o) => o.target).join(' ・ ')), TextSpan(text: spoken ? '  が認識されませんでした' : '  が抜けています')])),
        if (extra.isNotEmpty)
          _point(c, '余分', K.mute(c), TextSpan(children: [_bad(extra.map((o) => o.said).join(' ・ ')), const TextSpan(text: '  は元の文にありません')])),
        const SizedBox(height: 4),
        Text('大文字・小文字と句読点の違いは採点に含めていません。', style: TextStyle(fontSize: 12.5, color: K.mute(c))),
      ]);
    });

// ---------------- word list shown on the task after checking ----------------
class WordEntry {
  const WordEntry({required this.word, required this.missed, this.pos, this.meaning, this.sub, this.real = true});
  final String word;
  final bool missed;
  final String? pos, meaning, sub;

  /// Made-up words have no pronunciation to learn, so they get no play buttons.
  final bool real;
}

/// After checking, lists every word in the task with buttons to hear it and
/// its meaning, mistakes first, so the learner can study them on the task.
class WordList extends StatelessWidget {
  const WordList({super.key, required this.entries});
  final List<WordEntry> entries;
  @override
  Widget build(BuildContext context) {
    final sorted = [...entries.where((e) => e.missed), ...entries.where((e) => !e.missed)];
    return Container(
      key: const ValueKey('word-list'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
      decoration: BoxDecoration(color: K.card(context), borderRadius: BorderRadius.circular(18), border: Border.all(color: K.line(context), width: 2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.volume_up_rounded, size: 18, color: K.sky),
          const SizedBox(width: 6),
          Text('単語の発音と意味', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: K.text(context))),
          const Spacer(),
          Padding(padding: const EdgeInsets.only(right: 8), child: Text('間違えた語が上', style: TextStyle(fontSize: 12, color: K.mute(context)))),
        ]),
        const SizedBox(height: 4),
        for (var i = 0; i < sorted.length; i++) ...[
          if (i > 0) Divider(height: 1, color: K.line(context)),
          _WordRow(e: sorted[i]),
        ],
      ]),
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({required this.e});
  final WordEntry e;
  @override
  Widget build(BuildContext context) {
    final color = e.missed ? K.bad : K.okDark;
    final tagColor = e.real ? K.okDark : K.bad;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.only(top: 9, right: 8),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 2, children: [
              Text(e.word,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: e.real ? K.text(context) : K.bad,
                    decoration: e.real ? null : TextDecoration.lineThrough,
                    decorationColor: K.bad,
                  )),
              if (e.pos != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: tagColor.withValues(alpha: .14), borderRadius: BorderRadius.circular(8)),
                  child: Text(e.pos!, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tagColor)),
                ),
              if (e.missed) const Text('間違えた', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: K.bad)),
            ]),
            if (e.meaning != null) Text(e.meaning!, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: K.text(context), height: 1.4)),
            if (e.sub != null) Text(e.sub!, style: TextStyle(fontSize: 13, color: K.mute(context), height: 1.45)),
          ]),
        ),
        if (e.real) ...[
          _Say(word: e.word, icon: Icons.volume_up_rounded, label: '${e.word} の発音を聞く'),
          _Say(word: e.word, icon: Icons.slow_motion_video_rounded, label: '${e.word} をゆっくり聞く', slow: true),
        ],
      ]),
    );
  }
}

class _Say extends StatelessWidget {
  const _Say({required this.word, required this.icon, required this.label, this.slow = false});
  final String word, label;
  final IconData icon;
  final bool slow;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        visualDensity: VisualDensity.compact,
        icon: Icon(icon, color: K.sky, size: slow ? 22 : 26),
        onPressed: () => Voice.speak(word, slow: slow),
      );
}

// ---------------- Read and Select ----------------
class ReadSelectView extends TaskView {
  const ReadSelectView({super.key, required super.task, required super.onChanged});
  @override
  State<ReadSelectView> createState() => _ReadSelectState();
}

class _ReadSelectState extends TaskViewState<ReadSelectView> {
  final sel = <int>{};
  @override
  bool get ready => true;

  @override
  Future<TaskResult> check() async {
    setState(() => checked = true);
    final words = widget.task.words;
    final res = [for (var i = 0; i < words.length; i++) (words[i].w, sel.contains(i) == words[i].real)];
    final miss = [for (var i = 0; i < words.length; i++) if (sel.contains(i) != words[i].real) words[i]];
    return TaskResult(
      res.where((r) => r.$2).length / words.length,
      words: res,
      detail: Builder(builder: (c) {
        final reals = words.where((w) => w.real).toList();
        final fakes = words.where((w) => !w.real).toList();
        final missedReal = miss.where((w) => w.real).toList();
        final pickedFake = miss.where((w) => !w.real).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${res.where((r) => r.$2).length} / ${words.length} 語を正しく見分けました。'),
          if (missedReal.isNotEmpty)
            _point(c, '選び忘れ', K.sunDark, TextSpan(children: [_good(missedReal.map((w) => w.w).join('、')), const TextSpan(text: '  は本物の英単語です。')])),
          if (pickedFake.isNotEmpty)
            _point(c, '選びすぎ', K.bad, TextSpan(children: [_bad(pickedFake.map((w) => w.w).join('、')), const TextSpan(text: '  は作り語です。')])),
          Text('すべての語の意味と見分け方は下にあります。', style: TextStyle(fontSize: 12.5, color: K.mute(c))),
          _head(c, '実在する語の意味と例文'),
          for (final w in reals)
            _point(
              c,
              kWordNotes[w.w]?.$1 ?? '実在',
              K.okDark,
              TextSpan(children: [
                TextSpan(text: w.w, style: const TextStyle(fontWeight: FontWeight.w800)),
                TextSpan(text: '「${kGloss[w.w] ?? '—'}」'),
                if (kWordNotes[w.w] != null) ...[
                  TextSpan(text: '\n${kWordNotes[w.w]!.$2}', style: const TextStyle(fontStyle: FontStyle.italic)),
                  TextSpan(text: '\n${kWordNotes[w.w]!.$3}', style: TextStyle(color: K.mute(c), fontSize: 14)),
                ],
              ]),
            ),
          if (fakes.isNotEmpty) _head(c, '架空の語の見分け方'),
          for (final w in fakes)
            _point(
              c,
              '架空',
              K.bad,
              TextSpan(children: [
                TextSpan(text: w.w, style: const TextStyle(fontWeight: FontWeight.w800)),
                TextSpan(text: '  ${kFakeNotes[w.w] ?? '英語に存在しない作り語です。'}'),
              ]),
            ),
        ]);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.task.words;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _instr(context, '実在する英単語をすべて選んでください。'),
      LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth > 520 ? 4 : 2;
        final w = (c.maxWidth - (cols - 1) * 10) / cols;
        return Wrap(spacing: 10, runSpacing: 12, children: [
          for (var i = 0; i < words.length; i++)
            SizedBox(
              width: w,
              child: _WordChip(
                text: words[i].w,
                on: sel.contains(i),
                state: !checked ? null : (sel.contains(i) == words[i].real),
                tag: checked ? (words[i].real ? '実在' : '架空') : null,
                onTap: checked
                    ? (words[i].real ? () => Voice.speak(words[i].w) : null)
                    : () {
                        Sfx.play('tap');
                        setState(() => sel.contains(i) ? sel.remove(i) : sel.add(i));
                        widget.onChanged();
                      },
              ),
            ),
        ]);
      }),
      if (checked)
        WordList(entries: [
          for (var i = 0; i < words.length; i++)
            WordEntry(
              word: words[i].w,
              missed: sel.contains(i) != words[i].real,
              real: words[i].real,
              pos: words[i].real ? kWordNotes[words[i].w]?.$1 : '作り語',
              meaning: words[i].real ? kGloss[words[i].w] : null,
              sub: words[i].real ? kWordNotes[words[i].w]?.$2 : (kFakeNotes[words[i].w] ?? '英語に存在しない作り語です。'),
            ),
        ]),
    ]);
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.text, required this.on, this.state, this.tag, this.onTap});
  final String text;
  final bool on;
  final bool? state;
  final String? tag;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final edge = state == null ? (on ? K.sky : K.line(context)) : (state! ? K.ok : K.bad);
    final fill = state == null ? (on ? K.soft(context) : K.card(context)) : (state! ? K.okSoft(context) : K.badSoft(context));
    final fg = state == null ? (on ? K.sky : K.text(context)) : (state! ? K.okDark : K.badDark);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: edge, width: 2), boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))]),
          // Scales down rather than overflowing with the tag or a large font.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: fg)),
              if (tag != null) Text(tag!, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------- Read and Complete / Fill in the Blanks ----------------
class BlanksView extends TaskView {
  const BlanksView({super.key, required super.task, required super.onChanged});
  @override
  State<BlanksView> createState() => _BlanksState();
}

class _BlanksState extends TaskViewState<BlanksView> {
  late final List<Segment> segs = parseBlanks(widget.task.item.text!);
  late final List<Segment> blanks = segs.where((s) => s.isBlank).toList();
  late final ctrls = [for (final _ in blanks) TextEditingController()];
  late final nodes = [for (final _ in blanks) FocusNode()];
  List<bool> results = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && nodes.isNotEmpty) nodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in ctrls) {
      c.dispose();
    }
    for (final n in nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  bool get ready => ctrls.any((c) => c.text.trim().isNotEmpty);

  @override
  Future<TaskResult> check() async {
    FocusScope.of(context).unfocus();
    results = [for (var i = 0; i < blanks.length; i++) ctrls[i].text.trim().toLowerCase() == blanks[i].missing.toLowerCase()];
    setState(() => checked = true);
    final ok = results.where((r) => r).length;
    final ja = widget.task.item.ja;
    final typed = [for (final c in ctrls) c.text.trim()];
    final wrong = [for (var i = 0; i < blanks.length; i++) if (!results[i]) i];
    final fb = widget.task.type == TaskType.fb;
    return TaskResult(ok / blanks.length, detail: Builder(builder: (c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$ok / ${blanks.length} 語正解。${wrong.isEmpty ? '' : '正しい綴りは問題文にも緑で表示しています。'}'),
          if (wrong.isNotEmpty) _head(c, '間違えた空欄'),
          for (final i in wrong)
            _point(
              c,
              typed[i].isEmpty ? '未入力' : '×',
              typed[i].isEmpty ? K.sunDark : K.bad,
              TextSpan(children: [
                TextSpan(text: blanks[i].prefix, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (typed[i].isNotEmpty) _bad(typed[i]) else const TextSpan(text: '＿＿'),
                const TextSpan(text: '  →  '),
                _good('${blanks[i].prefix}${blanks[i].missing}'),
                TextSpan(text: '\n${spellNote(blanks[i].prefix, typed[i], blanks[i].missing)}'),
              ]),
            ),
          _head(c, '空欄の語の解説'),
          for (var i = 0; i < blanks.length; i++)
            _point(
              c,
              results[i] ? '○' : '×',
              results[i] ? K.okDark : K.bad,
              TextSpan(children: [
                TextSpan(text: '${blanks[i].prefix}${blanks[i].missing}', style: const TextStyle(fontWeight: FontWeight.w800)),
                TextSpan(text: '  ${kBlankNotes['${blanks[i].prefix}${blanks[i].missing}'.toLowerCase()] ?? ''}'),
              ]),
            ),
          if (fb) ...[
            _head(c, '正しい文'),
            Text(widget.task.item.text!.replaceAll(RegExp(r'[\[\]]'), ''), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
          if (ja != null) ...[_head(c, '意味'), Text(ja)],
          _note(c, '本文の訳', kPassageJa[widget.task.item.id]),
        ])));
  }

  Widget _blank(int i) {
    final b = blanks[i];
    final state = checked ? results[i] : null;
    final color = state == null ? K.sky : (state ? K.ok : K.bad);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(b.prefix, style: _enStyle.copyWith(fontWeight: FontWeight.w700, color: K.text(context))),
      Container(
        width: b.missing.length * 13.0 + 14,
        decoration: BoxDecoration(
          color: state == null ? K.soft(context) : (state ? K.okSoft(context) : K.badSoft(context)),
          border: Border(bottom: BorderSide(color: color, width: 3)),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
        child: TextField(
          controller: ctrls[i],
          focusNode: nodes[i],
          enabled: !checked,
          maxLength: b.missing.length,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: i == blanks.length - 1 ? TextInputAction.done : TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]'))],
          style: _enStyle.copyWith(letterSpacing: 2, color: K.text(context), decoration: state == false ? TextDecoration.lineThrough : null),
          decoration: const InputDecoration(counterText: '', isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 3, vertical: 4)),
          onChanged: (v) {
            if (v.length >= b.missing.length && i + 1 < nodes.length) nodes[i + 1].requestFocus();
            widget.onChanged();
          },
        ),
      ),
      if (state == false) Padding(padding: const EdgeInsets.only(left: 3), child: Text(b.missing, style: _enStyle.copyWith(color: K.okDark, fontWeight: FontWeight.w700))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final pieces = <Widget>[];
    var bi = 0;
    for (final s in segs) {
      if (s.isBlank) {
        pieces.add(_blank(bi++));
      } else {
        for (final w in s.text.split(' ').where((w) => w.isNotEmpty)) {
          pieces.add(Text(w, style: _enStyle.copyWith(color: K.text(context))));
        }
      }
    }
    final rc = widget.task.type == TaskType.rc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _instr(context, rc ? '文章中の単語の欠けている文字を入力してください。' : '文が完成するように、単語の残りを入力してください。'),
      if (widget.task.item.title != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(widget.task.item.title!, style: _enStyle.copyWith(fontWeight: FontWeight.w700, color: K.text(context)))),
      Wrap(spacing: 6, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: pieces),
      if (checked)
        WordList(entries: [
          for (var i = 0; i < blanks.length; i++)
            WordEntry(
              word: '${blanks[i].prefix}${blanks[i].missing}',
              missed: !results[i],
              meaning: kBlankNotes['${blanks[i].prefix}${blanks[i].missing}'.toLowerCase()],
            ),
        ]),
    ]);
  }
}

// ---------------- Listen and Type ----------------
class ListenTypeView extends TaskView {
  const ListenTypeView({super.key, required super.task, required super.onChanged});
  @override
  State<ListenTypeView> createState() => _ListenTypeState();
}

class _ListenTypeState extends TaskViewState<ListenTypeView> {
  final ctrl = TextEditingController();
  int plays = 3;
  bool speaking = false, failed = false;

  Future<void> _play(bool slow) async {
    if (plays <= 0 || speaking) return;
    setState(() {
      plays--;
      speaking = true;
    });
    final ok = await Voice.speak(widget.task.item.text!, slow: slow);
    if (mounted) {
      setState(() {
        speaking = false;
        failed = !ok;
      });
    }
  }

  @override
  void dispose() {
    Voice.stop();
    ctrl.dispose();
    super.dispose();
  }

  @override
  bool get ready => ctrl.text.trim().isNotEmpty;

  @override
  Future<TaskResult> check() async {
    setState(() => checked = true);
    final (s, _) = matchScore(widget.task.item.text!, ctrl.text);
    return TaskResult(s, detail: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sentenceReview(widget.task.item.text!, ctrl.text, spoken: false),
      _sentenceNotes(widget.task.item.id),
      TextButton.icon(onPressed: () => Voice.speak(widget.task.item.text!), icon: const Icon(Icons.volume_up_rounded), label: const Text('もう一度聞く')),
    ]));
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _instr(context, '文を聞いて、そのまま入力してください（再生は3回まで）。'),
        Row(children: [
          _BigRound(icon: Icons.volume_up_rounded, pulse: speaking, onTap: checked ? null : () => _play(false), label: '再生'),
          const SizedBox(width: 12),
          _BigRound(icon: Icons.slow_motion_video_rounded, small: true, onTap: checked ? null : () => _play(true), label: 'ゆっくり再生'),
          const SizedBox(width: 12),
          Expanded(child: Text(failed ? '音声エンジンが使えません。端末の設定で英語の読み上げを有効にしてください。' : (plays > 0 ? 'あと$plays回' : '再生終了'), style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)))),
        ]),
        const SizedBox(height: 16),
        _Area(controller: ctrl, enabled: !checked, hint: 'Type the sentence you hear', onChanged: (_) => widget.onChanged()),
      ]);
}

// ---------------- speaking helpers ----------------
class _Mic extends StatefulWidget {
  const _Mic({required this.onText, required this.enabled});
  final void Function(String text) onText;
  final bool enabled;
  @override
  State<_Mic> createState() => _MicState();
}

class _MicState extends State<_Mic> {
  bool rec = false, unavailable = false;
  String done = '', partial = '';
  int restarts = 0, session = 0;

  /// Moves the words heard so far into [done] so a pause never loses them.
  void _commit([String t = '']) {
    final words = t.trim().isNotEmpty ? t : partial;
    done = '$done $words'.trim();
    partial = '';
  }

  /// Clears the transcript so the learner can say it again from the start.
  void _clear() {
    setState(() {
      done = '';
      partial = '';
    });
    _emit();
  }

  void _emit() => widget.onText(tidyTranscript('$done $partial'));

  Future<void> _toggle() async {
    if (rec) {
      setState(() {
        rec = false;
        _commit();
      });
      await Ears.stop();
      _emit();
      return;
    }
    Sfx.play('tap');
    restarts = 0;
    setState(() => rec = true);
    final ok = await _listen();
    if (!mounted || ok) return;
    setState(() {
      rec = false;
      unavailable = true;
    });
  }

  Future<bool> _listen() {
    final id = ++session;
    return Ears.listen(
      onWords: (t, fin) {
        // Ignore late results from a stopped or earlier session: their words are already kept.
        if (!mounted || !rec || id != session) return;
        setState(() {
          if (fin) {
            _commit(t);
          } else if (t.trim().isNotEmpty) {
            if (startsNewSegment(partial, t)) _commit();
            partial = t;
          }
        });
        _emit();
      },
      onEnd: _resume,
    );
  }

  /// The engine stops by itself after a short silence. Keep listening until the
  /// learner taps stop, without dropping what was already heard.
  Future<void> _resume() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted || !rec) return;
    setState(_commit);
    _emit();
    if (++restarts > 30 || !await _listen()) {
      if (mounted) setState(() => rec = false);
    }
  }

  @override
  void didUpdateWidget(_Mic old) {
    super.didUpdateWidget(old);
    // The task was checked (which stops the engine): keep the text, end recording.
    if (!widget.enabled && rec) {
      rec = false;
      _commit();
    }
  }

  @override
  void dispose() {
    rec = false;
    Ears.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = tidyTranscript('$done $partial');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _BigRound(icon: rec ? Icons.stop_rounded : Icons.mic_rounded, color: rec ? K.bad : K.sky, pulse: rec, onTap: widget.enabled ? _toggle : null, label: rec ? '録音を止める' : '話す'),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            unavailable ? 'この端末では音声認識が使えません。' : rec ? '聞いています…（もう一度タップで終了）' : (text.isEmpty ? 'タップして話す' : 'タップで続きを追加'),
            style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
          ),
        ),
        if (!rec && text.isNotEmpty && widget.enabled) TextButton.icon(onPressed: _clear, icon: const Icon(Icons.refresh_rounded), label: const Text('やり直す')),
      ]),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: K.soft(context), borderRadius: BorderRadius.circular(14)),
        child: Text(text.isEmpty ? 'ここにあなたの発話が文字で表示されます' : text, style: TextStyle(fontSize: 17, color: text.isEmpty ? K.mute(context) : K.text(context))),
      ),
    ]);
  }
}

// ---------------- Read Aloud ----------------
class ReadAloudView extends TaskView {
  const ReadAloudView({super.key, required super.task, required super.onChanged});
  @override
  State<ReadAloudView> createState() => _ReadAloudState();
}

class _ReadAloudState extends TaskViewState<ReadAloudView> {
  String said = '';
  double? self;

  @override
  bool get ready => said.isNotEmpty || self != null;

  @override
  Future<TaskResult> check() async {
    await Ears.stop();
    setState(() => checked = true);
    final target = widget.task.item.text!;
    final listen = TextButton.icon(onPressed: () => Voice.speak(target), icon: const Icon(Icons.volume_up_rounded), label: const Text('お手本を聞く'));
    if (said.isEmpty) {
      return TaskResult(self ?? 0, detail: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('音声認識を使わない自己評価です。お手本を聞いて、言いにくかった語を確かめましょう。'),
        _sentenceNotes(widget.task.item.id),
        listen,
      ]));
    }
    final (s, _) = matchScore(target, said);
    return TaskResult(s, detail: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_sentenceReview(target, said, spoken: true), _sentenceNotes(widget.task.item.id), listen]));
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _instr(context, '次の文を声に出して読んでください。'),
        KCard(child: Text(widget.task.item.text!, style: _enStyle.copyWith(fontSize: 21, color: K.text(context)))),
        const SizedBox(height: 16),
        _Mic(enabled: !checked, onText: (t) {
          setState(() => said = t);
          widget.onChanged();
        }),
        const SizedBox(height: 14),
        Text('音声認識が使えないときは自己評価：', style: TextStyle(color: K.mute(context), fontSize: 13)),
        const SizedBox(height: 6),
        Row(children: [
          for (final (label, v) in const [('言えた', 1.0), ('つかえた', .6), ('言えなかった', .2)])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ChoiceChip(label: Center(child: Text(label)), selected: self == v, onSelected: checked ? null : (_) {
                  setState(() => self = v);
                  widget.onChanged();
                }),
              ),
            ),
        ]),
      ]);
}

// ---------------- Interactive Reading ----------------
class InteractiveReadingView extends TaskView {
  const InteractiveReadingView({super.key, required super.task, required super.onChanged});
  @override
  State<InteractiveReadingView> createState() => _InteractiveReadingState();
}

class _InteractiveReadingState extends TaskViewState<InteractiveReadingView> {
  final chosen = <int, int>{};
  @override
  bool get ready => chosen.length == widget.task.item.questions.length;

  @override
  Future<TaskResult> check() async {
    setState(() => checked = true);
    final qs = widget.task.item.questions;
    var ok = 0;
    for (var i = 0; i < qs.length; i++) {
      if (chosen[i] == qs[i].answer) ok++;
    }
    final notes = kQuestionNotes[widget.task.item.id];
    return TaskResult(ok / qs.length, detail: Builder(builder: (c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$ok / ${qs.length} 問正解。'),
          for (var i = 0; i < qs.length; i++) ...[
            _head(c, 'Q${i + 1}  ${chosen[i] == qs[i].answer ? '正解' : '不正解'}'),
            Text(qs[i].q, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (chosen[i] != qs[i].answer) _point(c, 'あなた', K.bad, _bad(chosen[i] == null ? '（未回答）' : qs[i].options[chosen[i]!])),
            _point(c, '正解', K.okDark, _good(qs[i].options[qs[i].answer])),
            _point(c, '解説', K.sky, TextSpan(text: notes != null && i < notes.length ? notes[i] : qs[i].why)),
          ],
          _note(c, '本文の訳', kPassageJa[widget.task.item.id]),
        ])));
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.task.item;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _instr(context, '文章を読んで、3つの質問に答えてください。'),
      KCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(it.title!, style: _enStyle.copyWith(fontWeight: FontWeight.w700, color: K.text(context))),
        const SizedBox(height: 6),
        Text(it.text!, style: TextStyle(fontSize: 16.5, height: 1.7, color: K.text(context))),
      ])),
      for (var qi = 0; qi < it.questions.length; qi++) ...[
        const SizedBox(height: 18),
        Text('${qi + 1}. ${it.questions[qi].q}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: K.text(context))),
        const SizedBox(height: 8),
        for (var oi = 0; oi < it.questions[qi].options.length; oi++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Option(
              text: it.questions[qi].options[oi],
              on: chosen[qi] == oi,
              state: !checked ? null : (oi == it.questions[qi].answer ? true : (chosen[qi] == oi ? false : null)),
              onTap: checked
                  ? null
                  : () {
                      Sfx.play('tap');
                      setState(() => chosen[qi] = oi);
                      widget.onChanged();
                    },
            ),
          ),
      ],
    ]);
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.text, required this.on, this.state, this.onTap});
  final String text;
  final bool on;
  final bool? state;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final edge = state == null ? (on ? K.sky : K.line(context)) : (state! ? K.ok : K.bad);
    final fill = state == null ? (on ? K.soft(context) : K.card(context)) : (state! ? K.okSoft(context) : K.badSoft(context));
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: edge, width: 2), boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 3))]),
          child: Text(text, style: TextStyle(fontSize: 16, color: K.text(context))),
        ),
      ),
    );
  }
}

// ---------------- Write About the Photo / Read, Then Write ----------------
class WritingView extends TaskView {
  const WritingView({super.key, required super.task, required super.onChanged});
  @override
  State<WritingView> createState() => _WritingState();
}

class _WritingState extends TaskViewState<WritingView> {
  final ctrl = TextEditingController();
  bool get photo => widget.task.type == TaskType.wp;
  int get minWords => photo ? 15 : 50;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  bool get ready => wordCount(ctrl.text) > 0;

  @override
  Future<TaskResult> check() async {
    setState(() => checked = true);
    final id = widget.task.item.id;
    if (photo) {
      final n = kPhotoNotes[id];
      return openResult(ctrl.text, minWords, widget.task.item.model, modelJa: n?.$1, tip: n?.$2);
    }
    final n = kWriteNotes[id];
    return openResult(ctrl.text, minWords, n?.$2, promptJa: n?.$1, modelJa: n?.$3, tip: n?.$4);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _instr(context, photo ? '写真に写っているものを、1〜2文の英語で描写してください。' : 'お題を読んで、英語で答えてください。'),
        if (photo) Scene(widget.task.item.scene!) else KCard(child: Text(widget.task.item.prompt!, style: _enStyle.copyWith(color: K.text(context)))),
        const SizedBox(height: 14),
        _Area(controller: ctrl, enabled: !checked, hint: photo ? 'Describe the picture in one or two sentences.' : 'Write your answer here.', onChanged: (_) {
          setState(() {});
          widget.onChanged();
        }),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${wordCount(ctrl.text)} 語', style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w700, fontSize: 13)),
          Text('目安 $minWords語以上', style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      ]);
}

TaskResult openResult(String answer, int minWords, String? model, {bool spoken = false, String? promptJa, String? modelJa, String? tip}) {
  final s = heuristic(answer, minWords);
  final notes = writingNotes(answer, minWords, spoken: spoken);
  return TaskResult(s, detail: Builder(builder: (c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('簡易採点 ${(s * 100).round()}点 ・ ${wordCount(answer)}語 ／ 目安 $minWords語', style: const TextStyle(fontWeight: FontWeight.w800)),
        _note(c, 'お題の訳', promptJa),
        _head(c, spoken ? 'あなたの発話' : 'あなたの答え'),
        Text(answer.trim().isEmpty ? '（未入力）' : answer.trim(), style: const TextStyle(fontSize: 15.5)),
        _head(c, '直すとよいところ'),
        if (notes.isEmpty) const Text('形の上での大きな問題は見つかりませんでした。'),
        for (final n in notes) _point(c, '改善', K.sunDark, TextSpan(text: n)),
        if (model != null) ...[_head(c, spoken ? '模範解答（話す例）' : '模範例'), Text(model, style: const TextStyle(fontSize: 15.5))],
        _note(c, '模範例の訳', modelJa),
        _note(c, spoken ? '話し方のポイント' : '書き方のポイント', tip),
        const SizedBox(height: 4),
        Text('語数・語彙の多様さ・文の数と、文の形をもとにした目安です。文法の正しさまでは判定していません。', style: TextStyle(fontSize: 12.5, color: K.mute(c))),
      ])));
}

// ---------------- Read, Then Speak ----------------
class SpeakView extends TaskView {
  const SpeakView({super.key, required super.task, required super.onChanged});
  @override
  State<SpeakView> createState() => _SpeakState();
}

class _SpeakState extends TaskViewState<SpeakView> {
  String said = '';
  final typed = TextEditingController();
  String get answer => said.isNotEmpty ? said : typed.text;

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }

  @override
  bool get ready => answer.trim().isNotEmpty;

  @override
  Future<TaskResult> check() async {
    await Ears.stop();
    setState(() => checked = true);
    final n = kSpeakNotes[widget.task.item.id];
    return openResult(answer, 45, n?.$2, spoken: said.isNotEmpty, promptJa: n?.$1, modelJa: n?.$3, tip: n?.$4);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _instr(context, 'お題について、30秒以上英語で話してください。'),
        KCard(child: Text(widget.task.item.prompt!, style: _enStyle.copyWith(color: K.text(context)))),
        const SizedBox(height: 16),
        _Mic(enabled: !checked, onText: (t) {
          setState(() => said = t);
          widget.onChanged();
        }),
        const SizedBox(height: 12),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('話せない場所ではタイプで回答', style: TextStyle(fontSize: 14, color: K.mute(context))),
          children: [_Area(controller: typed, enabled: !checked, hint: 'Type what you would say', onChanged: (_) => widget.onChanged())],
        ),
      ]);
}

// ---------------- shared widgets ----------------
class _Area extends StatelessWidget {
  const _Area({required this.controller, required this.enabled, required this.hint, required this.onChanged});
  final TextEditingController controller;
  final bool enabled;
  final String hint;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        enabled: enabled,
        minLines: 4,
        maxLines: 10,
        autocorrect: true,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: const [EnglishTypingFormatter()],
        style: TextStyle(fontSize: 17, height: 1.5, color: K.text(context)),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: K.card(context),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: K.line(context), width: 2)),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: K.line(context), width: 2)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: K.sky, width: 2)),
        ),
        onChanged: onChanged,
      );
}

class _BigRound extends StatefulWidget {
  const _BigRound({required this.icon, required this.onTap, required this.label, this.small = false, this.pulse = false, this.color = K.sky});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final bool small, pulse;
  final Color color;
  @override
  State<_BigRound> createState() => _BigRoundState();
}

class _BigRoundState extends State<_BigRound> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  @override
  void didUpdateWidget(_BigRound old) {
    super.didUpdateWidget(old);
    widget.pulse ? _c.repeat() : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.small ? 60.0 : 92.0;
    final face = widget.small ? K.card(context) : widget.color;
    final fg = widget.small ? widget.color : Colors.white;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: face,
              borderRadius: BorderRadius.circular(widget.small ? 20 : 28),
              border: widget.small ? Border.all(color: K.line(context), width: 2) : null,
              boxShadow: [
                BoxShadow(color: widget.small ? K.line(context) : Color.lerp(widget.color, Colors.black, .2)!, offset: const Offset(0, 5)),
                if (widget.pulse) BoxShadow(color: widget.color.withValues(alpha: .25 * (1 - _c.value)), spreadRadius: 14 * _c.value),
              ],
            ),
            child: child,
          ),
          child: Icon(widget.icon, size: widget.small ? 28 : 44, color: fg),
        ),
      ),
    );
  }
}
