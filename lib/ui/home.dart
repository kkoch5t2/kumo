import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/state.dart';
import '../services/platform.dart';
import 'kumo.dart';
import 'session.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppState get s => widget.state;
  int hop = 0;

  @override
  void initState() {
    super.initState();
    if (!s.onboarded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showOnboarding(context, s));
    }
  }

  Future<void> _start(String kind, [TaskType? only]) async {
    Sfx.play('tap');
    final tasks = s.build(kind, only);
    if (tasks.isEmpty) return;
    await Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, _, _) => SessionScreen(state: s, tasks: tasks),
      transitionsBuilder: (_, a, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ));
    if (mounted) setState(() => hop++);
  }

  String _bubble() {
    final st = s.currentStreak;
    if (s.sessions == 0) return 'はじめまして、Kumoです！まずは5分、一緒にやってみよう。';
    if (s.goalDone) return '今日の目標クリア！明日も同じ時間に会おうね。';
    if (st > 0 && s.last != s.today) return '$st日連続中！今日やれば${st + 1}日になるよ。';
    if (s.dueIds.isNotEmpty) return '忘れかけの問題が${s.dueIds.length}件。今が復習のベストタイミング！';
    return 'あと${max(0, s.goal - s.todayXp)} XPで今日の目標達成！';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final due = s.dueIds.length;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _TopBar(state: s, onSettings: () => showSettings(context, s)),
                const SizedBox(height: 12),
                _Hero(state: s, hop: hop, bubble: _bubble(), onStart: () => _start('daily')),
                if (due > 0) ...[
                  const SizedBox(height: 14),
                  _ReviewCard(count: due, onTap: () => _start('review')),
                ],
                const SizedBox(height: 14),
                _WeekStrip(state: s),
                const SizedBox(height: 14),
                _EstimateCard(state: s),
                const SizedBox(height: 22),
                _SectionTitle('スキル別に練習'),
                const SizedBox(height: 10),
                _SkillGrid(state: s, onTap: (t) => _start('skill', t)),
                const SizedBox(height: 22),
                const _ScienceCard(),
                const SizedBox(height: 16),
                Text(
                  'Kumo は非公式の練習アプリです。Duolingo および Duolingo English Test とは関係ありません。'
                  '問題はすべてオリジナルで、推定スコアは練習の目安であり公式スコアの予測ではありません。',
                  style: TextStyle(color: K.mute(context), fontSize: 11.5, height: 1.5),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: K.text(context)));
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});
  final Widget icon;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: K.card(context), borderRadius: BorderRadius.circular(99), border: Border.all(color: K.line(context), width: 2)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          icon,
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 15)),
        ]),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onSettings});
  final AppState state;
  final VoidCallback onSettings;
  @override
  Widget build(BuildContext context) {
    final st = state.currentStreak;
    final lit = st > 0 && state.last == state.today;
    return Row(children: [
      Text('Kumo', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: K.sky, letterSpacing: -.5)),
      const Spacer(),
      Tooltip(
        message: '連続日数（ストリークフリーズ ${state.freeze}個）',
        child: _Chip(
          icon: _Flame(lit: lit),
          label: '$st',
          color: lit ? K.sun : K.mute(context),
        ),
      ),
      const SizedBox(width: 6),
      if (state.freeze > 0) ...[
        _Chip(icon: const Icon(Icons.ac_unit_rounded, size: 18, color: Color(0xFF4DABF7)), label: '${state.freeze}', color: const Color(0xFF4DABF7)),
        const SizedBox(width: 6),
      ],
      _Chip(icon: const Icon(Icons.bolt_rounded, size: 20, color: K.sky), label: '${state.xp}', color: K.sky),
      IconButton(onPressed: onSettings, icon: Icon(Icons.settings_rounded, color: K.mute(context)), tooltip: '設定'),
    ]);
  }
}

/// A flame that flickers when today's streak is secured.
class _Flame extends StatefulWidget {
  const _Flame({required this.lit});
  final bool lit;
  @override
  State<_Flame> createState() => _FlameState();
}

class _FlameState extends State<_Flame> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(Icons.local_fire_department_rounded, size: 20, color: widget.lit ? K.sun : K.mute(context));
    if (!widget.lit || MediaQuery.of(context).disableAnimations) return icon;
    return AnimatedBuilder(
      animation: c,
      builder: (_, child) => Transform.scale(scaleY: 1 + c.value * .12, alignment: Alignment.bottomCenter, child: child),
      child: icon,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.state, required this.hop, required this.bubble, required this.onStart});
  final AppState state;
  final int hop;
  final String bubble;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final p = (state.todayXp / max(1, state.goal)).clamp(0.0, 1.0);
    final done = state.goalDone;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: K.dark(context) ? [const Color(0xFF173A86), const Color(0xFF0F2350)] : [const Color(0xFF4C8DFF), K.sky],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: K.sky.withValues(alpha: .28), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Kumo(mood: done ? Mood.joy : Mood.happy, size: 92, hop: hop),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Container(
                key: ValueKey(bubble),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Text(bubble, style: const TextStyle(color: K.ink, fontWeight: FontWeight.w700, height: 1.4, fontSize: 14)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          SizedBox(
            width: 74,
            height: 74,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: p),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => CustomPaint(
                painter: _Ring(v, done ? const Color(0xFFFFD43B) : Colors.white),
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${state.todayXp}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
                    Text('/ ${state.goal} XP', style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ChunkyButton(
              label: done ? 'もう1レッスン' : (state.sessions == 0 ? 'はじめる' : '今日のレッスン'),
              icon: const Icon(Icons.play_arrow_rounded, color: K.ink),
              color: const Color(0xFFFFD43B),
              shadow: const Color(0xFFE0A800),
              fg: K.ink,
              height: 58,
              onTap: onStart,
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.v, this.color);
  final double v;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(5, 5, size.width - 10, size.height - 10);
    final bg = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, pi * 2, false, bg);
    if (v > 0) canvas.drawArc(r, -pi / 2, pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(_Ring o) => o.v != v || o.color != color;
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => KCard(
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: K.midSoft(context), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.history_rounded, color: K.sun, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('復習 $count件', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: K.text(context))),
              Text('忘れかけた頃に思い出すと記憶が長持ちします', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
            ]),
          ),
          ChunkyButton(label: '復習', color: K.sun, shadow: K.sunDark, height: 44, expand: false, onTap: onTap),
        ]),
      );
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.state});
  final AppState state;
  static const _w = ['月', '火', '水', '木', '金', '土', '日'];
  @override
  Widget build(BuildContext context) {
    final today = state.today;
    return KCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('この7日間', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context))),
          const Spacer(),
          Text('最長 ${state.best}日', style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 6; i >= 0; i--)
              Builder(builder: (context) {
                final k = addDays(today, -i);
                final xp = state.days[k] ?? 0;
                final frozen = state.frozen.contains(k);
                final hit = xp >= state.goal;
                final any = xp > 0;
                final d = DateTime.parse(k);
                final bg = hit
                    ? K.sun
                    : frozen
                        ? const Color(0xFF4DABF7)
                        : any
                            ? K.midSoft(context)
                            : K.soft(context);
                return Column(children: [
                  Text(_w[d.weekday - 1], style: TextStyle(color: i == 0 ? K.sky : K.mute(context), fontSize: 12, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      border: i == 0 ? Border.all(color: K.sky, width: 2.5) : null,
                    ),
                    child: Icon(
                      hit
                          ? Icons.local_fire_department_rounded
                          : frozen
                              ? Icons.ac_unit_rounded
                              : any
                                  ? Icons.circle
                                  : null,
                      size: any && !hit ? 10 : 18,
                      color: hit || frozen ? Colors.white : K.sun,
                    ),
                  ),
                ]);
              }),
          ],
        ),
      ]),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final (all, sub) = state.estimate();
    return KCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('練習スコアの目安', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context))),
              Text('目標 ${state.target}', style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700)),
            ]),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (all ?? 0).toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              all == null ? '--' : '${v.round()}',
              style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: all != null && all >= state.target ? K.ok : K.sky, height: 1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text('/160', style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 14),
        for (var i = 0; i < kSubscores.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              SizedBox(
                width: 112,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(kSubscores[i].$1, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: K.text(context))),
                  Text(kSubscores[i].$2, style: TextStyle(color: K.mute(context), fontSize: 11)),
                ]),
              ),
              Expanded(child: Meter(value: ((sub[i] ?? 0) - 10) / 150, marker: (state.target - 10) / 150)),
              SizedBox(
                width: 40,
                child: Text(sub[i]?.toString() ?? '--',
                    textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context))),
              ),
            ]),
          ),
        Text(
          all == null ? '各スキルを数問ずつ解くと目安が出ます。' : '直近の正答と難易度から計算した練習上の目安です。公式スコアの予測ではありません。',
          style: TextStyle(color: K.mute(context), fontSize: 11.5),
        ),
      ]),
    );
  }
}

class _SkillGrid extends StatelessWidget {
  const _SkillGrid({required this.state, required this.onTap});
  final AppState state;
  final void Function(TaskType) onTap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth > 560 ? 3 : 2;
        final w = (c.maxWidth - (cols - 1) * 10) / cols;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in TaskType.values)
            SizedBox(width: w, child: _SkillTile(type: t, mastery: state.mastery(t), level: state.levelOf(t), onTap: () => onTap(t))),
        ]);
      });
}

class _SkillTile extends StatefulWidget {
  const _SkillTile({required this.type, required this.mastery, required this.level, required this.onTap});
  final TaskType type;
  final double mastery;
  final int level;
  final VoidCallback onTap;
  @override
  State<_SkillTile> createState() => _SkillTileState();
}

class _SkillTileState extends State<_SkillTile> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final color = Color(widget.type.color);
    return GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapCancel: () => setState(() => down = false),
      onTapUp: (_) {
        setState(() => down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: down ? .96 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: K.card(context),
            borderRadius: BorderRadius.circular(18),
            border: Border(
              left: BorderSide(color: K.line(context), width: 2),
              right: BorderSide(color: K.line(context), width: 2),
              top: BorderSide(color: K.line(context), width: 2),
              bottom: BorderSide(color: K.line(context), width: down ? 2 : 5),
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                child: Icon(typeIcon(widget.type), color: Colors.white, size: 19),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: K.soft(context), borderRadius: BorderRadius.circular(99)),
                child: Text('Lv${widget.level}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: K.sky)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(widget.type.ja, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context))),
            Text(widget.type.en, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: K.mute(context), fontSize: 11.5)),
            const SizedBox(height: 8),
            Meter(value: widget.mastery, color: color, height: 8),
          ]),
        ),
      ),
    );
  }
}

class _ScienceCard extends StatelessWidget {
  const _ScienceCard();
  static const _items = [
    (Icons.schedule_rounded, '間隔反復', '間違えた問題は1→2→4→8日後と、忘れかけた頃にもう一度出ます。'),
    (Icons.shuffle_rounded, 'インターリーブ', '問題形式を混ぜて出すので、本番の切り替えに強くなります。'),
    (Icons.trending_up_rounded, '適応難易度', '正答率に合わせて難しさを自動調整。ちょうど良い負荷を保ちます。'),
    (Icons.replay_rounded, 'その場で再挑戦', 'ミスした問題はレッスンの最後にもう一度。思い出す練習が記憶を強めます。'),
    (Icons.alarm_rounded, '実行意図', '「何時にやるか」を決めて毎日通知。習慣化の成功率が上がります。'),
    (Icons.ac_unit_rounded, 'ストリークフリーズ', '7日続けるごとに1個。1日休んでも連続記録を守れます。'),
  ];
  @override
  Widget build(BuildContext context) => KCard(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('続けられる仕組み', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context))),
            subtitle: Text('学習科学にもとづく6つの工夫', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
            children: [
              for (final (icon, title, body) in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, color: K.sky, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context))),
                        Text(body, style: TextStyle(color: K.mute(context), fontSize: 13, height: 1.45)),
                      ]),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      );
}

// ---------------- sheets ----------------

Future<String?> _pickTime(BuildContext context, String hhmm) async {
  final p = hhmm.split(':').map(int.parse).toList();
  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: p[0], minute: p[1]));
  if (t == null) return null;
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _Seg<T> extends StatelessWidget {
  const _Seg({required this.values, required this.labels, required this.value, required this.onChanged});
  final List<T> values;
  final List<String> labels;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < values.length; i++)
          ChoiceChip(
            label: Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w800)),
            selected: values[i] == value,
            onSelected: (_) => onChanged(values[i]),
          ),
      ]);
}

Future<void> showOnboarding(BuildContext context, AppState s) async {
  var target = s.target, goal = s.goal, time = s.time;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    showDragHandle: false,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Center(child: Kumo(mood: Mood.wow, size: 96)),
            const SizedBox(height: 8),
            Center(child: Text('ようこそ！3つだけ決めよう', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: K.text(c)))),
            const SizedBox(height: 18),
            Text('目標スコア', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(c))),
            const SizedBox(height: 8),
            _Seg(values: const [100, 110, 120, 130, 140], labels: const ['100', '110', '120', '130', '140'], value: target, onChanged: (v) => set(() => target = v)),
            const SizedBox(height: 16),
            Text('1日の目標', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(c))),
            const SizedBox(height: 8),
            _Seg(values: const [30, 50, 80, 120], labels: const ['気軽に 30XP', 'ふつう 50XP', 'しっかり 80XP', '本気 120XP'], value: goal, onChanged: (v) => set(() => goal = v)),
            const SizedBox(height: 16),
            Text('毎日やる時間', style: TextStyle(fontWeight: FontWeight.w800, color: K.text(c))),
            Text('「いつやるか」を先に決めると続きやすくなります。この時間に通知します。', style: TextStyle(color: K.mute(c), fontSize: 12.5)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final t = await _pickTime(c, time);
                if (t != null) set(() => time = t);
              },
              icon: const Icon(Icons.alarm_rounded),
              label: Text(time, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 22),
            ChunkyButton(
              label: 'この内容ではじめる',
              onTap: () => Navigator.pop(c),
            ),
          ]),
        ),
      );
    }),
  );
  s
    ..target = target
    ..goal = goal
    ..time = time
    ..onboarded = true;
  await s.save();
  await Reminder.schedule(on: s.reminder, hhmm: s.time);
}

Future<void> showSettings(BuildContext context, AppState s) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => ListenableBuilder(
      listenable: s,
      builder: (c, _) {
        Future<void> apply(VoidCallback f, {bool reschedule = false}) async {
          f();
          Sfx.enabled = s.sound;
          await s.save();
          if (reschedule) {
            final ok = await Reminder.schedule(on: s.reminder, hhmm: s.time);
            if (!ok && s.reminder && c.mounted) {
              ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('通知が許可されていません。端末の設定から許可してください。')));
            }
          }
        }

        final title = TextStyle(fontWeight: FontWeight.w800, color: K.text(c));
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('設定', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: K.text(c))),
              const SizedBox(height: 14),
              Text('1日の目標', style: title),
              const SizedBox(height: 8),
              _Seg(values: const [30, 50, 80, 120], labels: const ['30XP', '50XP', '80XP', '120XP'], value: s.goal, onChanged: (v) => apply(() => s.goal = v)),
              const SizedBox(height: 14),
              Text('目標スコア', style: title),
              const SizedBox(height: 8),
              _Seg(values: const [100, 110, 120, 130, 140], labels: const ['100', '110', '120', '130', '140'], value: s.target, onChanged: (v) => apply(() => s.target = v)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('毎日のリマインダー', style: title),
                subtitle: Text('毎日 ${s.time} に通知'),
                value: s.reminder,
                onChanged: (v) => apply(() => s.reminder = v, reschedule: true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('練習する時間', style: title),
                trailing: Text(s.time, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: K.sky)),
                onTap: () async {
                  final t = await _pickTime(c, s.time);
                  if (t != null) await apply(() => s.time = t, reschedule: true);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('効果音', style: title),
                value: s.sound,
                onChanged: (v) => apply(() => s.sound = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('制限時間', style: title),
                subtitle: const Text('本番と同じように時間を区切って解く'),
                value: s.timer,
                onChanged: (v) => apply(() => s.timer = v),
              ),
              const SizedBox(height: 8),
              Text('学習データはこの端末の中だけに保存され、外部には送信されません。', style: TextStyle(color: K.mute(c), fontSize: 12.5)),
              const SizedBox(height: 12),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: K.bad),
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text('学習記録をリセット'),
                onPressed: () async {
                  final first = await _confirm(c, '学習記録をリセットしますか？', 'XP・連続日数・復習予定・スキル記録がすべて消えます。');
                  if (!first || !c.mounted) return;
                  final second = await _confirm(c, '本当に消しますか？', 'この操作は取り消せません。');
                  if (second) await s.reset();
                },
              ),
            ]),
          ),
        );
      },
    ),
  );
}

Future<bool> _confirm(BuildContext c, String title, String body) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('やめる')),
          TextButton(onPressed: () => Navigator.pop(d, true), style: TextButton.styleFrom(foregroundColor: K.bad), child: const Text('リセット')),
        ],
      ),
    ) ??
    false;
