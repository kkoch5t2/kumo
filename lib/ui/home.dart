import 'package:flutter/services.dart';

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
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => SessionScreen(state: s, tasks: tasks),
        transitionsBuilder: (_, a, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    );
    if (mounted) setState(() => hop++);
  }

  String _greet() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 10) return 'おはよう！';
    if (h >= 10 && h < 17) return 'こんにちは！';
    if (h >= 17 && h < 23) return 'こんばんは！';
    return '夜ふかしさん、';
  }

  bool get _late {
    final h = DateTime.now().hour;
    return h >= 23 || h < 5;
  }

  Mood _mood() {
    if (s.sessions == 0) return Mood.happy;
    if (s.goalDone) return Mood.joy;
    if (s.currentStreak == 0 && s.best > 1) return Mood.sad;
    if (_late && s.last != s.today) return Mood.sleepy;
    if (s.dueIds.isNotEmpty) return Mood.think;
    return Mood.happy;
  }

  String _bubble() {
    final st = s.currentStreak;
    if (s.sessions == 0) return 'はじめまして、Kumoです！まずは5分、一緒にやってみよう。';
    if (s.goalDone) return '今日の目標クリア！明日も同じ時間に会おうね。';
    if (st == 0 && s.best > 1) return '連続記録が途切れちゃった…。今日からまた一緒に積み上げよう！';
    if (_late && s.last != s.today) return '${_greet()}ねむい…でも1レッスンだけやって記録を守ろう。';
    if (st > 0 && s.last != s.today) return '${_greet()}$st日連続中！今日やれば${st + 1}日になるよ。';
    if (s.dueIds.isNotEmpty) return '${_greet()}忘れかけの問題が${s.dueIds.length}件。今が復習のベストタイミング！';
    return '${_greet()}あと${max(0, s.goal - s.todayXp)} XPで今日の目標達成！';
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
                _TopBar(state: s, onSettings: () => showSettings(context, s), onStreak: () => showStreak(context, s)),
                const SizedBox(height: 12),
                Rise(
                  delay: 0,
                  child: _Hero(state: s, hop: hop, mood: _mood(), bubble: _bubble(), onStart: () => _start('daily')),
                ),
                if (due > 0) ...[
                  const SizedBox(height: 14),
                  Rise(
                    delay: 90,
                    child: _ReviewCard(count: due, onTap: () => _start('review')),
                  ),
                ],
                const SizedBox(height: 14),
                Rise(
                  delay: 160,
                  child: GestureDetector(
                    onTap: () => showStreak(context, s),
                    child: _WeekStrip(state: s),
                  ),
                ),
                const SizedBox(height: 14),
                Rise(delay: 230, child: _EstimateCard(state: s)),
                const SizedBox(height: 22),
                Rise(delay: 300, child: _SectionTitle('スキル別に練習')),
                const SizedBox(height: 10),
                Rise(
                  delay: 330,
                  child: _SkillGrid(state: s, onTap: (t) => _start('skill', t)),
                ),
                const SizedBox(height: 22),
                const Rise(delay: 400, child: _ScienceCard()),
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
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: K.text(context)),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});
  final Widget icon;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: K.card(context),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: K.line(context), width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 15),
        ),
      ],
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onSettings, required this.onStreak});
  final AppState state;
  final VoidCallback onSettings, onStreak;
  @override
  Widget build(BuildContext context) {
    final st = state.currentStreak;
    final lit = st > 0 && state.last == state.today;
    return Row(
      children: [
        Text(
          'Kumo',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: K.dark(context) ? const Color(0xFF8DB4FF) : K.sky, letterSpacing: -.3),
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: '連続 $st 日。詳細を開く',
          child: GestureDetector(
            onTap: onStreak,
            child: _Chip(
              icon: _Flame(lit: lit),
              label: '$st',
              color: lit ? K.sun : K.mute(context),
            ),
          ),
        ),
        const SizedBox(width: 6),
        if (state.freeze > 0) ...[
          _Chip(
            icon: const Icon(Icons.ac_unit_rounded, size: 18, color: Color(0xFF4DABF7)),
            label: '${state.freeze}',
            color: const Color(0xFF4DABF7),
          ),
          const SizedBox(width: 6),
        ],
        _Chip(
          icon: const Icon(Icons.bolt_rounded, size: 20, color: K.sky),
          label: '${state.xp}',
          color: K.sky,
        ),
        IconButton(
          onPressed: onSettings,
          icon: Icon(Icons.settings_rounded, color: K.mute(context)),
          tooltip: '設定',
        ),
      ],
    );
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
  const _Hero({required this.state, required this.hop, required this.mood, required this.bubble, required this.onStart});
  final AppState state;
  final int hop;
  final Mood mood;
  final String bubble;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final p = (state.todayXp / max(1, state.goal)).clamp(0.0, 1.0);
    final done = state.goalDone;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: K.dark(context) ? [const Color(0xFF173A86), const Color(0xFF0F2350)] : [const Color(0xFF4C8DFF), K.sky],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: K.dark(context) ? const Color(0xFF0B1A3D) : K.skyDark, offset: const Offset(0, 6))],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: _SkyDrift()),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 18, 18),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Kumo(mood: mood, size: 122, hop: hop),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          key: ValueKey(bubble),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                              bottomLeft: Radius.circular(4),
                            ),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Text(
                            bubble,
                            style: const TextStyle(color: K.ink, fontWeight: FontWeight.w700, height: 1.45, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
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
                            child: done
                                ? const Icon(Icons.check_rounded, color: Color(0xFFFFD43B), size: 36)
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${state.todayXp}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20, height: 1.1),
                                      ),
                                      Text(
                                        '/ ${state.goal} XP',
                                        style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Breath(
                        on: !done,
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
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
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
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: K.midSoft(context), borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.history_rounded, color: K.sun, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '復習 $count件',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: K.text(context)),
              ),
              Text('忘れかけた頃に思い出すと記憶が長持ちします', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
            ],
          ),
        ),
        ChunkyButton(label: '復習', color: K.sun, shadow: K.sunDark, height: 44, expand: false, onTap: onTap),
      ],
    ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'この7日間',
                style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
              ),
              const Spacer(),
              Text(
                '最長 ${state.best}日',
                style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 6; i >= 0; i--)
                Builder(
                  builder: (context) {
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
                    return Column(
                      children: [
                        Text(
                          _w[d.weekday - 1],
                          style: TextStyle(color: i == 0 ? K.sky : K.mute(context), fontSize: 12, fontWeight: FontWeight.w800),
                        ),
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
                      ],
                    );
                  },
                ),
            ],
          ),
        ],
      ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '練習スコアの目安',
                      style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
                    ),
                    Text(
                      '目標 ${state.target}',
                      style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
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
                child: Text(
                  '/160',
                  style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < kSubscores.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 112,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kSubscores[i].$1,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: K.text(context)),
                        ),
                        Text(kSubscores[i].$2, style: TextStyle(color: K.mute(context), fontSize: 11)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Meter(value: ((sub[i] ?? 0) - 10) / 150, marker: (state.target - 10) / 150),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      sub[i]?.toString() ?? '--',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context)),
                    ),
                  ),
                ],
              ),
            ),
          Text(all == null ? '各スキルを数問ずつ解くと目安が出ます。' : '直近の正答と難易度から計算した練習上の目安です。公式スコアの予測ではありません。', style: TextStyle(color: K.mute(context), fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _SkillGrid extends StatelessWidget {
  const _SkillGrid({required this.state, required this.onTap});
  final AppState state;
  final void Function(TaskType) onTap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth > 560 ? 3 : 2;
      final w = (c.maxWidth - (cols - 1) * 10) / cols;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final t in TaskType.values)
            SizedBox(
              width: w,
              child: _SkillTile(type: t, mastery: state.mastery(t), level: state.levelOf(t), onTap: () => onTap(t)),
            ),
        ],
      );
    },
  );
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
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
                    child: Text(
                      'Lv${widget.level}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: K.sky),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.type.ja,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context)),
              ),
              Text(
                widget.type.en,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: K.mute(context), fontSize: 11.5),
              ),
              const SizedBox(height: 8),
              Meter(value: widget.mastery, color: color, height: 8),
            ],
          ),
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
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(
            '続けられる仕組み',
            style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
          ),
          subtitle: Text('学習科学にもとづく6つの工夫', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
          children: [
            for (final (icon, title, body) in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: K.sky, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
                          ),
                          Text(body, style: TextStyle(color: K.mute(context), fontSize: 13, height: 1.45)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Soft clouds drifting across the hero card.
class _SkyDrift extends StatefulWidget {
  const _SkyDrift();
  @override
  State<_SkyDrift> createState() => _SkyDriftState();
}

class _SkyDriftState extends State<_SkyDrift> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _DriftPainter(c))),
  );
}

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.a) : super(repaint: a);
  final Animation<double> a;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: .13);
    for (final (y, s, speed, off) in [(.18, 1.0, 1.0, 0.0), (.62, .7, 1.6, .4), (.86, 1.3, .7, .75)]) {
      final x = ((a.value * speed + off) % 1) * (size.width + 160) - 80;
      final cy = size.height * y;
      for (final (dx, dy, r) in [(0.0, 0.0, 18.0), (20.0, -8.0, 22.0), (42.0, 0.0, 17.0), (20.0, 6.0, 18.0)]) {
        canvas.drawCircle(Offset(x + dx * s, cy + dy * s), r * s, p);
      }
    }
    // sparkles that twinkle
    final sp = Paint()..color = Colors.white;
    for (final (fx, fy, ph) in [(.08, .12, 0.0), (.9, .2, .3), (.78, .55, .6), (.36, .08, .85)]) {
      final tw = (sin((a.value * 24 + ph) * pi * 2) + 1) / 2;
      sp.color = Colors.white.withValues(alpha: .25 + tw * .55);
      final c = Offset(size.width * fx, size.height * fy);
      final r = 2 + tw * 1.6;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r * 2)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r * 2, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r * 2)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r * 2, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r * 2),
        sp,
      );
    }
  }

  @override
  bool shouldRepaint(_DriftPainter o) => false;
}

// ---------------- sheets ----------------

/// Streak details: current and best streak, freezes, and the last four weeks.
Future<void> showStreak(BuildContext context, AppState s) async {
  Sfx.play('tap');
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) {
      final st = s.currentStreak;
      final today = s.today;
      final first = addDays(today, -27);
      final lead = DateTime.parse(first).weekday - 1;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Kumo(mood: st > 0 ? Mood.cheer : Mood.sad, size: 92),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            TweenAnimationBuilder<int>(
                              tween: IntTween(begin: 0, end: st),
                              duration: const Duration(milliseconds: 700),
                              builder: (_, v, _) => Text(
                                '$v',
                                style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: K.sun, height: 1),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '日連続',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: K.text(c)),
                            ),
                          ],
                        ),
                        Text(
                          '最長記録 ${s.best}日',
                          style: TextStyle(color: K.mute(c), fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              KCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    for (var i = 0; i < 2; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: i < s.freeze ? const Color(0xFFD0EBFF) : K.soft(c),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: i < s.freeze ? const Color(0xFF4DABF7) : K.line(c), width: 2),
                          ),
                          child: Icon(Icons.ac_unit_rounded, color: i < s.freeze ? const Color(0xFF1C7ED6) : K.line(c)),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ストリークフリーズ ${s.freeze}/2\n7日続けるごとに1個もらえて、1日休んでも記録を守ってくれます。',
                        style: TextStyle(color: K.mute(c), fontSize: 12.5, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'この4週間',
                style: TextStyle(fontWeight: FontWeight.w800, color: K.text(c)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final w in const ['月', '火', '水', '木', '金', '土', '日'])
                    Expanded(
                      child: Center(
                        child: Text(
                          w,
                          style: TextStyle(color: K.mute(c), fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (var i = 0; i < lead; i++) const SizedBox(),
                  for (var i = 0; i < 28; i++)
                    Builder(
                      builder: (c) {
                        final k = addDays(first, i);
                        final xp = s.days[k] ?? 0;
                        final frozen = s.frozen.contains(k);
                        final isToday = k == today;
                        final color = xp >= s.goal
                            ? K.sun
                            : xp > 0
                            ? K.sun.withValues(alpha: .4)
                            : frozen
                            ? const Color(0xFF74C0FC)
                            : K.soft(c);
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 300 + i * 18),
                          curve: Interval(i / (28 + 10), 1, curve: Curves.easeOutBack),
                          builder: (_, t, ch) => Transform.scale(scale: t, child: ch),
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(10),
                              border: isToday ? Border.all(color: K.sky, width: 2.5) : null,
                            ),
                            child: Center(
                              child: frozen && xp == 0
                                  ? const Icon(Icons.ac_unit_rounded, size: 16, color: Colors.white)
                                  : Text(
                                      '${DateTime.parse(k).day}',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: xp >= s.goal ? Colors.white : K.mute(c)),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text('濃いオレンジ＝目標達成、薄いオレンジ＝練習した日、水色＝フリーズで守った日', style: TextStyle(color: K.mute(c), fontSize: 11.5)),
            ],
          ),
        ),
      );
    },
  );
}

Future<String?> _pickTime(BuildContext context, String hhmm) async {
  final p = hhmm.split(':').map(int.parse).toList();
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: p[0], minute: p[1]),
  );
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
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < values.length; i++)
        ChoiceChip(
          label: Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w800)),
          selected: values[i] == value,
          onSelected: (_) => onChanged(values[i]),
        ),
    ],
  );
}

Future<void> showOnboarding(BuildContext context, AppState s) async {
  await Navigator.of(context).push(
    PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => _Onboarding(state: s),
      transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
    ),
  );
  await Reminder.schedule(on: s.reminder, hhmm: s.time);
}

/// First-run setup, guided by Kumo one question at a time.
class _Onboarding extends StatefulWidget {
  const _Onboarding({required this.state});
  final AppState state;
  @override
  State<_Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<_Onboarding> {
  final pages = PageController();
  int step = 0, hop = 0;
  late int target = widget.state.target, goal = widget.state.goal;
  late String time = widget.state.time;

  static const _moods = [Mood.happy, Mood.think, Mood.cheer, Mood.calm];
  static const _lines = ['はじめまして、Kumoだよ！\nDET の練習を毎日いっしょにやろう。', '目標スコアはどれくらい？\nあとから変えられるよ。', '1日にどれくらいやる？\n無理のない量が続くコツ！', '毎日やる時間を決めよう。\n「いつやるか」を決めると続きやすいんだ。'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => setState(() => hop++));
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    Sfx.play('tap');
    if (step == 3) {
      final s = widget.state
        ..target = target
        ..goal = goal
        ..time = time
        ..onboarded = true;
      await s.save();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    setState(() {
      step++;
      hop++;
    });
    pages.animateToPage(step, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  void _back() {
    if (step == 0) return;
    setState(() => step--);
    pages.animateToPage(step, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Widget _option({required bool selected, required String title, String? sub, required VoidCallback onTap, IconData? icon}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GestureDetector(
      onTap: () {
        Sfx.play('tap');
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? K.soft(context) : K.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: selected ? K.sky : K.line(context), width: 2),
            right: BorderSide(color: selected ? K.sky : K.line(context), width: 2),
            top: BorderSide(color: selected ? K.sky : K.line(context), width: 2),
            bottom: BorderSide(color: selected ? K.sky : K.line(context), width: 4.5),
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, color: selected ? K.sky : K.mute(context)), const SizedBox(width: 10)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: selected ? K.sky : K.text(context)),
                  ),
                  if (sub != null) Text(sub, style: TextStyle(color: K.mute(context), fontSize: 12.5)),
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.elasticOut,
              child: const Icon(Icons.check_circle_rounded, color: K.sky),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final page = [
      // 0: hello
      Column(
        children: [
          const SizedBox(height: 8),
          for (final (icon, text) in const [
            (Icons.auto_awesome_rounded, '本番と同じ9つの問題形式'),
            (Icons.schedule_rounded, '忘れかけた頃に復習が出てくる'),
            (Icons.trending_up_rounded, '実力に合わせて難しさが変わる'),
            (Icons.lock_rounded, '学習データはこのスマホの中だけ'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: KCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(icon, color: K.sky),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(fontWeight: FontWeight.w700, color: K.text(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      // 1: target
      Column(
        children: [
          for (final (v, sub) in const [(100, 'まずは基礎固め'), (110, '多くの大学の出願ライン'), (120, '上位校を狙う'), (130, 'かなり高い目標'), (140, 'トップレベル')])
            _option(selected: target == v, title: '$v 点', sub: sub, onTap: () => setState(() => target = v)),
        ],
      ),
      // 2: goal
      Column(
        children: [
          for (final (v, label, sub, icon) in const [
            (30, '気軽に', '1日 約5分', Icons.coffee_rounded),
            (50, 'ふつう', '1日 約10分', Icons.directions_walk_rounded),
            (80, 'しっかり', '1日 約15分', Icons.directions_run_rounded),
            (120, '本気', '1日 約20分', Icons.local_fire_department_rounded),
          ])
            _option(selected: goal == v, title: '$label  $v XP', sub: sub, icon: icon, onTap: () => setState(() => goal = v)),
        ],
      ),
      // 3: time
      Column(
        children: [
          GestureDetector(
            onTap: () async {
              final t = await _pickTime(context, time);
              if (t != null) setState(() => time = t);
            },
            child: KCard(
              child: Column(
                children: [
                  Icon(Icons.alarm_rounded, color: K.sky, size: 30),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: K.text(context), fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                  Text('タップして変更', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final (t, label) in const [('07:30', '朝'), ('12:30', '昼休み'), ('19:00', '夕方'), ('21:00', '夜'), ('22:30', '寝る前')])
                ChoiceChip(
                  label: Text('$label $t', style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: time == t,
                  onSelected: (_) => setState(() => time = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('この時間に1日1回だけ通知します。', style: TextStyle(color: K.mute(context), fontSize: 12.5)),
        ],
      ),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) => _back(),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 20, 0),
                    child: Row(
                      children: [
                        AnimatedOpacity(
                          opacity: step > 0 ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: IconButton(
                            onPressed: step > 0 ? _back : null,
                            icon: Icon(Icons.arrow_back_rounded, color: K.mute(context)),
                            tooltip: '戻る',
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              for (var i = 0; i < 4; i++)
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.easeOutCubic,
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    height: 8,
                                    decoration: BoxDecoration(color: i <= step ? K.sky : K.line(context), borderRadius: BorderRadius.circular(9)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Kumo(mood: _moods[step], size: 112, hop: hop, act: step == 0 ? KumoAct.wave : null),
                        const SizedBox(width: 6),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            transitionBuilder: (c, a) => FadeTransition(
                              opacity: a,
                              child: ScaleTransition(scale: Tween(begin: .9, end: 1.0).animate(a), alignment: Alignment.centerLeft, child: c),
                            ),
                            child: Container(
                              key: ValueKey(step),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: K.card(context),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(18),
                                  topRight: Radius.circular(18),
                                  bottomRight: Radius.circular(18),
                                  bottomLeft: Radius.circular(4),
                                ),
                                border: Border.all(color: K.line(context), width: 2),
                              ),
                              child: Text(
                                _lines[step],
                                style: TextStyle(fontWeight: FontWeight.w800, height: 1.5, color: K.text(context)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: PageView(
                      controller: pages,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [for (final w in page) SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: w)],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: ChunkyButton(label: const ['よろしくね！', '次へ', '次へ', 'この内容ではじめる'][step], onTap: _next),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '設定',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: K.text(c)),
                ),
                const SizedBox(height: 14),
                Text('1日の目標', style: title),
                const SizedBox(height: 8),
                _Seg(
                  values: const [30, 50, 80, 120],
                  labels: const ['30XP', '50XP', '80XP', '120XP'],
                  value: s.goal,
                  onChanged: (v) => apply(() => s.goal = v),
                ),
                const SizedBox(height: 14),
                Text('目標スコア', style: title),
                const SizedBox(height: 8),
                _Seg(
                  values: const [100, 110, 120, 130, 140],
                  labels: const ['100', '110', '120', '130', '140'],
                  value: s.target,
                  onChanged: (v) => apply(() => s.target = v),
                ),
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
                  trailing: Text(
                    s.time,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: K.sky),
                  ),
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
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline_rounded, color: K.mute(c)),
                  title: Text('ライセンス', style: title),
                  subtitle: const Text('フォントとライブラリのライセンス'),
                  onTap: () => showLicensePage(context: c, applicationName: 'Kumo', applicationLegalese: '非公式の DET 形式練習アプリ。問題・イラスト・効果音はオリジナルです。'),
                ),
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
              ],
            ),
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
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            style: TextButton.styleFrom(foregroundColor: K.bad),
            child: const Text('リセット'),
          ),
        ],
      ),
    ) ??
    false;
