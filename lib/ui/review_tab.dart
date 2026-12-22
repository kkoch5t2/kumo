import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/state.dart';
import 'kumo.dart';
import 'session.dart';
import 'theme.dart';

const _w = ['月', '火', '水', '木', '金', '土', '日'];

/// What a spaced-repetition id refers to: its format and a one-line preview.
(TaskType, String)? describeItem(String id) {
  if (id.startsWith('w-')) return (TaskType.rs, id.substring(2));
  for (final t in TaskType.values) {
    for (final it in t.pool) {
      if (it.id != id) continue;
      final raw = switch (t) {
        TaskType.rc || TaskType.ir => '${it.title ?? ''}：${it.text ?? ''}',
        TaskType.wp => it.model ?? '',
        TaskType.rw || TaskType.sp => it.prompt ?? '',
        _ => it.text ?? '',
      };
      return (t, raw.replaceAll(RegExp(r'[\[\]]'), ''));
    }
  }
  return null;
}

/// Review tab: what is due now, what comes back this week, and how well things are sticking.
class ReviewTab extends StatelessWidget {
  const ReviewTab({super.key, required this.state, required this.controller, required this.onStart, required this.onLesson});
  final AppState state;
  final ScrollController controller;
  final VoidCallback onStart, onLesson;

  @override
  Widget build(BuildContext context) {
    final due = state.dueIds;
    return SafeArea(
      bottom: false,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TabHeader('復習', subtitle: '忘れかけた頃に、もう一度'),
          Rise(
            delay: 0,
            child: _DueCard(state: state, due: due.length, onStart: onStart, onLesson: onLesson),
          ),
          if (state.srs.isNotEmpty) ...[const SizedBox(height: 14), Rise(delay: 80, child: _Upcoming(state: state)), const SizedBox(height: 14), Rise(delay: 160, child: _Strength(state: state))],
          if (state.srs.isEmpty) ...[const SizedBox(height: 14), const Rise(delay: 80, child: _HowItWorks())],
          if (due.isNotEmpty) ...[
            const SizedBox(height: 22),
            Rise(
              delay: 220,
              child: SectionTitle(
                '復習待ちの問題',
                trailing: Text(
                  '${due.length}件',
                  style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Rise(delay: 260, child: _DueList(ids: due)),
          ],
        ],
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.state, required this.due, required this.onStart, required this.onLesson});
  final AppState state;
  final int due;
  final VoidCallback onStart, onLesson;

  @override
  Widget build(BuildContext context) {
    final empty = state.srs.isEmpty;
    final tomorrow = addDays(state.today, 1);
    final next = state.srs.values.where((c) => c.due == tomorrow).length;
    final (mood, title, body) = due > 0
        ? (Mood.think, '今日の復習', '忘れかけの問題がそろっています。今思い出すと、記憶がぐっと長持ちします。')
        : empty
        ? (Mood.happy, 'まだ復習はありません', 'レッスンで解いた問題が、忘れかけた頃にここへ戻ってきます。')
        : (Mood.joy, '今日の復習は完了！', next > 0 ? '明日は$next件戻ってきます。また会おうね。' : 'しっかり覚えられています。この調子！');
    return KCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              Kumo(mood: mood, size: 92),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: K.text(context)),
                    ),
                    if (due > 0)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$due',
                            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: K.sun, height: 1.1),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '件',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: K.text(context)),
                          ),
                        ],
                      ),
                    const SizedBox(height: 2),
                    Text(body, style: TextStyle(color: K.mute(context), fontSize: 12.5, height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
          if (due > 0 || empty) ...[
            const SizedBox(height: 12),
            due > 0
                ? ChunkyButton(label: '復習をはじめる', icon: const Icon(Icons.play_arrow_rounded), color: K.sun, shadow: K.sunDark, height: 50, onTap: onStart)
                : ChunkyButton(label: 'レッスンをはじめる', icon: const Icon(Icons.play_arrow_rounded), height: 50, onTap: onLesson),
          ],
        ],
      ),
    );
  }
}

/// Bars for the next seven days.
class _Upcoming extends StatelessWidget {
  const _Upcoming({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = state.today;
    final days = [for (var i = 1; i <= 7; i++) addDays(today, i)];
    final counts = [for (final d in days) state.srs.values.where((c) => c.due == d).length];
    final later = state.srs.values.where((c) => c.due.compareTo(days.last) > 0).length;
    final top = max(1, counts.fold(0, max));
    const barMax = 70.0;
    return KCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'これから7日間',
                  style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
                ),
              ),
              Text(
                'その後 $later件',
                style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        counts[i] > 0 ? '${counts[i]}' : '',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: K.text(context)),
                      ),
                      const SizedBox(height: 3),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: counts[i] / top),
                        duration: Duration(milliseconds: 600 + i * 60),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Container(
                          width: 22,
                          height: max(6, barMax * v),
                          decoration: BoxDecoration(color: counts[i] > 0 ? K.sun : K.soft(context), borderRadius: BorderRadius.circular(7)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        i == 0 ? '明日' : _w[DateTime.parse(days[i]).weekday - 1],
                        style: TextStyle(color: K.mute(context), fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How firmly reviewed items are held, by spaced-repetition box.
class _Strength extends StatelessWidget {
  const _Strength({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final cards = state.srs.values;
    final weak = cards.where((c) => c.box <= 1).length;
    final mid = cards.where((c) => c.box == 2 || c.box == 3).length;
    final strong = cards.where((c) => c.box >= 4).length;
    final total = max(1, weak + mid + strong);
    final parts = [('にがて', weak, K.bad), ('うろ覚え', mid, K.sun), ('定着', strong, K.ok)];
    return KCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '覚え具合',
            style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final (_, n, c) in parts)
                    if (n > 0)
                      Expanded(
                        flex: n * 1000 ~/ total + 1,
                        child: Container(color: c),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (label, n, c) in parts)
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$n',
                        style: TextStyle(color: K.text(context), fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('正解するたびに、次の復習は 1→2→4→8→16→32日後 とのびていきます。まちがえると1日後に戻ります。', style: TextStyle(color: K.mute(context), fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }
}

class _DueList extends StatelessWidget {
  const _DueList({required this.ids});
  final List<String> ids;
  static const _cap = 12;

  @override
  Widget build(BuildContext context) {
    final rows = [for (final id in ids) describeItem(id)].whereType<(TaskType, String)>().toList()..sort((a, b) => a.$1.index.compareTo(b.$1.index));
    final shown = rows.take(_cap).toList();
    return KCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Column(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1.5, color: K.line(context)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: Color(shown[i].$1.color), borderRadius: BorderRadius.circular(10)),
                    child: Icon(typeIcon(shown[i].$1), color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shown[i].$1.ja,
                          style: TextStyle(color: K.mute(context), fontSize: 11.5, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          shown[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: K.en.copyWith(color: K.text(context), fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (rows.length > _cap)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 10),
              child: Text(
                'ほか ${rows.length - _cap}件',
                style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}

/// For learners with nothing to review yet: how items come back.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  static const _steps = [
    (Icons.play_arrow_rounded, K.sky, 'レッスンで解く', '解いた問題と、判定をまちがえた単語が復習の予定に入ります。'),
    (Icons.history_rounded, K.sun, '忘れかけた頃に戻ってくる', 'まちがえた問題（80点未満）は翌日、正解した問題は2日後に出ます。'),
    (Icons.trending_up_rounded, K.ok, '正解するたびに間隔がのびる', '2→4→8→16→32日後。まちがえると翌日からやり直しです。'),
  ];

  @override
  Widget build(BuildContext context) => KCard(
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '復習のしくみ',
          style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
        ),
        const SizedBox(height: 12),
        for (final (i, (icon, color, title, body)) in _steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. $title',
                        style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context), fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(body, style: TextStyle(color: K.mute(context), fontSize: 12.5, height: 1.45)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
