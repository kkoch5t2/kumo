import 'dart:math';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/state.dart';
import '../services/platform.dart';
import 'fx.dart';
import 'kumo.dart';
import 'tasks.dart';
import 'theme.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.state, required this.tasks});
  final AppState state;
  final List<Task> tasks;
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final List<Task> tasks = [...widget.tasks];
  final started = DateTime.now();
  int i = 0, xp = 0, combo = 0, maxCombo = 0, good = 0, total = 0, skipped = 0, shake = 0, hop = 0;
  GlobalKey<TaskViewState> viewKey = GlobalKey();
  Timer? timer;
  int left = 0, elapsed = 0;
  bool grading = false;
  _Feedback? fb;

  /// The feedback sheet is folded down so the task (and its word list) shows.
  bool peek = false;

  Task get task => tasks[i];

  /// What the companion Kumo is doing right now.
  Mood _companion() {
    final f = fb;
    if (f != null) return f.kind == 2 && combo >= 3 ? Mood.cheer : f.mood;
    if (grading) return Mood.think;
    if (Voice.speaking.value) return Mood.speak;
    if (Ears.recording.value) return Mood.listen;
    if (widget.state.timer && left <= 10) return Mood.wow;
    if (viewKey.currentState?.ready ?? false) return Mood.happy;
    return switch (task.type) {
      TaskType.lt => Mood.listen,
      TaskType.ra || TaskType.sp => Mood.calm,
      _ => Mood.think,
    };
  }

  String _line() {
    final f = fb;
    if (f != null) return f.title;
    if (grading) return '採点中…';
    if (Voice.speaking.value) return 'よく聞いてね';
    if (Ears.recording.value) return '聞いてるよ、ゆっくりどうぞ';
    if (widget.state.timer && left <= 10) return 'あと$left秒！';
    if (task.retry) return 'さっきの問題、もう一度！';
    if (task.review) return widget.state.missedBefore(task) ? '前に間違えた問題だよ' : 'そろそろ忘れる頃の問題だよ';
    return switch (task.type) {
      TaskType.rs => '本物の英単語だけタップ',
      TaskType.rc || TaskType.fb => '文脈から単語を完成させよう',
      TaskType.lt => '聞こえた文をそのまま書こう',
      TaskType.ra => '声に出して読んでみよう',
      TaskType.ir => '読んで答えよう',
      TaskType.wp => '写真について書こう',
      TaskType.rw => '自分の考えを書こう',
      TaskType.sp => 'お題について話そう',
    };
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    Voice.stop();
    super.dispose();
  }

  void _startTimer() {
    timer?.cancel();
    left = task.type.seconds;
    elapsed = 0;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        elapsed++;
        if (widget.state.timer) left--;
      });
      if (widget.state.timer && left <= 0) _check(timeout: true);
    });
  }

  Future<void> _check({bool timeout = false}) async {
    final v = viewKey.currentState;
    if (v == null || grading || fb != null) return;
    if (!timeout && !v.ready) return;
    timer?.cancel();
    setState(() => grading = true);
    TaskResult r;
    try {
      r = await v.check();
    } catch (_) {
      r = const TaskResult(0, detail: Text('採点できませんでした。'));
    }
    final s = r.score, ok = s >= .8, mid = !ok && s >= .5;
    total++;
    if (ok) {
      good++;
      combo++;
      if (combo > maxCombo) maxCombo = combo;
    } else {
      combo = 0;
    }
    final gain = xpFor(s, task.item.lvl, combo);
    xp += gain;
    widget.state.record(task, s);
    widget.state.recordWords(r.words);
    final requeue = !ok && !task.retry && task.type.retryable;
    if (requeue) tasks.add(task.asRetry());
    Sfx.play(ok ? 'ok' : 'bad');
    Sfx.haptic(ok);
    const praise = ['すばらしい！', '完璧！', 'その調子！', 'いいね！'];
    setState(() {
      grading = false;
      if (!ok) shake++;
      hop++;
      fb = _Feedback(
        mood: ok
            ? Mood.joy
            : mid
            ? Mood.wow
            : Mood.sad,
        kind: ok
            ? 2
            : mid
            ? 1
            : 0,
        title: ok
            ? praise[DateTime.now().millisecond % 4]
            : mid
            ? 'おしい！'
            : (timeout ? '時間切れ' : '大丈夫、ここで覚えよう'),
        sub:
            '${ok
                ? (combo >= 3 ? '$combo問連続正解中' : '正解')
                : mid
                ? 'あと少し。下で確認しよう'
                : (requeue ? '最後にもう一度出すよ' : '次に出たときに取り返そう')} ・ ${(s * 100).round()}点',
        detail: r.detail,
        gain: gain,
      );
    });
    if (ok) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) Fx.burst(Offset(60, box.size.height - 180), count: combo >= 3 ? 40 : 22);
      });
    }
  }

  /// Moves on without grading, e.g. a speaking task somewhere the learner can't talk.
  /// Nothing is recorded, so a due review item stays due and comes back next time.
  void _skip() {
    if (grading || fb != null) return;
    timer?.cancel();
    Voice.stop();
    Ears.stop();
    skipped++;
    _next();
  }

  void _next() {
    if (i + 1 >= tasks.length) {
      if (total == 0) {
        // Everything was skipped: no streak or session, just leave.
        widget.state.save();
        final m = ScaffoldMessenger.maybeOf(context);
        Navigator.of(context).pop();
        m?.showSnackBar(const SnackBar(content: Text('全部スキップしたので、今回は記録しなかったよ')));
        return;
      }
      final sum = widget.state.finishSession(xpGained: xp, good: good, total: total, maxCombo: maxCombo, took: DateTime.now().difference(started));
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => ResultScreen(state: widget.state, summary: sum),
          transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
        ),
      );
      return;
    }
    setState(() {
      i++;
      fb = null;
      peek = false;
      viewKey = GlobalKey();
    });
    _startTimer();
  }

  Future<bool> _confirmQuit() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('練習をやめますか？'),
        content: Text(xp > 0 ? 'ここまでに解いた分の $xp XP は入ります。連続記録と全問正解ボーナスは、最後まで終えたときだけです。' : 'ここまでの回答は復習に反映されます。連続記録は最後まで終えたときに入ります。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('続ける')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('やめる')),
        ],
      ),
    );
    if (r == true) {
      // Answers given so far keep their XP, so short review runs still count.
      if (xp > 0) {
        widget.state.keepXp(xp);
      } else {
        widget.state.save();
      }
    }
    return r == true;
  }

  @override
  Widget build(BuildContext context) {
    final t = task;
    final v = widget.state.timer ? left : elapsed;
    final low = widget.state.timer && left <= 10;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) async {
        if (did) return;
        if (await _confirmQuit() && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'やめる',
                          icon: Icon(Icons.close_rounded, color: K.mute(context), size: 28),
                          onPressed: () async {
                            if (await _confirmQuit() && context.mounted) Navigator.of(context).pop();
                          },
                        ),
                        Expanded(
                          child: _Progress(value: (i + (fb != null ? 1 : 0)) / tasks.length, hot: combo >= 3),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.timer_outlined, size: 18, color: low ? K.bad : K.mute(context)),
                        const SizedBox(width: 3),
                        Text(
                          '${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: low ? K.bad : K.mute(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 16, 4),
                        child: ListenableBuilder(
                          listenable: Listenable.merge([Voice.speaking, Ears.recording]),
                          builder: (context, _) => _Companion(mood: _companion(), line: _line(), hop: hop, task: t, combo: combo),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, fb == null ? 24 : (peek ? 190 : 320)),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            transitionBuilder: (c, a) => FadeTransition(
                              opacity: a,
                              child: SlideTransition(
                                position: Tween(begin: const Offset(.15, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                                child: c,
                              ),
                            ),
                            child: Shake(key: ValueKey('$i-${t.type.name}'), trigger: shake, child: TaskView.of(t, viewKey, () => setState(() {}))),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (fb == null)
                    Container(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: K.line(context), width: 2)),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Row(
                            children: [
                              TextButton.icon(
                                key: const ValueKey('skip'),
                                onPressed: grading ? null : _skip,
                                icon: const Icon(Icons.skip_next_rounded),
                                label: const Text('スキップ', style: TextStyle(fontWeight: FontWeight.w800)),
                                style: TextButton.styleFrom(foregroundColor: K.mute(context), minimumSize: const Size(0, 56)),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ChunkyButton(
                                  label: grading ? '採点中…' : 'チェック',
                                  onTap: (viewKey.currentState?.ready ?? false) && !grading ? () => _check() : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (fb != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _FeedbackSheet(fb: fb!, onNext: _next, peek: peek, onPeek: () => setState(() => peek = !peek)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, this.hot = false});
  final double value;
  final bool hot;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final color = hot ? K.sun : K.ok;
      return SizedBox(
        height: 22,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 16,
              decoration: BoxDecoration(color: K.line(context), borderRadius: BorderRadius.circular(99)),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(end: value.clamp(0, 1)),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutBack,
              builder: (context, v, _) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 16,
                width: max(16, c.maxWidth * v.clamp(0, 1)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, .18)!, color]),
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: hot ? [BoxShadow(color: K.sun.withValues(alpha: .5), blurRadius: 10)] : null,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                    height: 4,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .4), borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
            ),
            if (hot)
              TweenAnimationBuilder<double>(
                tween: Tween(end: value.clamp(0, 1)),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (context, v, child) => Positioned(left: max(0, c.maxWidth * v.clamp(0, 1) - 14), top: -6, child: child!),
                child: const _Pulse(child: Icon(Icons.local_fire_department_rounded, color: K.sun, size: 26)),
              ),
          ],
        ),
      );
    },
  );
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(begin: .9, end: 1.12).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

/// Kumo sits beside every task and reacts: thinking, listening, speaking the
/// audio, hurrying when time is short, and celebrating or consoling after.
class _Companion extends StatelessWidget {
  const _Companion({required this.mood, required this.line, required this.hop, required this.task, required this.combo});
  final Mood mood;
  final String line;
  final int hop;
  final Task task;
  final int combo;
  @override
  Widget build(BuildContext context) {
    final tag = task.retry
        ? 'もう一度'
        : task.review
        ? '復習'
        : 'Lv${task.item.lvl}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Kumo(mood: mood, size: 96, hop: hop),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CustomPaint(
              painter: _BubblePainter(color: K.card(context), border: K.line(context)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 9, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: Color(task.type.color), borderRadius: BorderRadius.circular(99)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(typeIcon(task.type), color: Colors.white, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                tag,
                                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            task.type.en,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: K.mute(context), fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (combo >= 3)
                          TweenAnimationBuilder<double>(
                            key: ValueKey(combo),
                            tween: Tween(begin: .3, end: 1),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            builder: (_, s, c) => Transform.scale(scale: s, child: c),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: K.sun, borderRadius: BorderRadius.circular(99)),
                              child: Text(
                                '$combo連続',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween(begin: const Offset(0, .3), end: Offset.zero).animate(a),
                          child: c,
                        ),
                      ),
                      layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?cur]),
                      child: Text(
                        line,
                        key: ValueKey(line),
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: K.text(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Speech bubble with a tail pointing at Kumo.
class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.color, required this.border});
  final Color color, border;
  @override
  void paint(Canvas canvas, Size size) {
    const tail = 8.0;
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(tail, 0, size.width - tail, size.height), const Radius.circular(16));
    final shape = Path.combine(
      PathOperation.union,
      Path()..addRRect(r),
      Path()
        ..moveTo(tail + 1, size.height - 24)
        ..lineTo(0, size.height - 9)
        ..lineTo(tail + 6, size.height - 12)
        ..close(),
    );
    canvas.drawPath(shape.shift(const Offset(0, 3)), Paint()..color = border);
    canvas.drawPath(shape, Paint()..color = color);
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter o) => o.color != color || o.border != border;
}

IconData typeIcon(TaskType t) => switch (t) {
  TaskType.rs => Icons.grid_view_rounded,
  TaskType.rc => Icons.short_text_rounded,
  TaskType.fb => Icons.edit_rounded,
  TaskType.lt => Icons.headphones_rounded,
  TaskType.ra => Icons.mic_rounded,
  TaskType.ir => Icons.menu_book_rounded,
  TaskType.wp => Icons.image_rounded,
  TaskType.rw => Icons.description_rounded,
  TaskType.sp => Icons.chat_bubble_rounded,
};

class _Feedback {
  const _Feedback({required this.mood, required this.kind, required this.title, required this.sub, required this.detail, required this.gain});
  final Mood mood;
  final int kind;
  final String title, sub;
  final Widget? detail;
  final int gain;
}

class _FeedbackSheet extends StatelessWidget {
  const _FeedbackSheet({required this.fb, required this.onNext, required this.peek, required this.onPeek});
  final _Feedback fb;
  final VoidCallback onNext, onPeek;
  final bool peek;
  @override
  Widget build(BuildContext context) {
    final bg = [K.badSoft(context), K.midSoft(context), K.okSoft(context)][fb.kind];
    final fg = [K.badDark, K.dark(context) ? const Color(0xFFFFC25C) : const Color(0xFF9A5B00), K.okDark][fb.kind];
    final btn = [(K.bad, K.badDark), (K.sun, K.sunDark), (K.ok, K.okDark)][fb.kind];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (_, t, c) => FractionalTranslation(translation: Offset(0, t), child: c),
      child: Container(
        width: double.infinity,
        color: bg,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        builder: (_, s, c) => Transform.rotate(
                          angle: (1 - s) * -.6,
                          child: Transform.scale(scale: s, child: c),
                        ),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: btn.$1,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: btn.$1.withValues(alpha: .45), blurRadius: 14, offset: const Offset(0, 4))],
                          ),
                          child: Icon([Icons.close_rounded, Icons.priority_high_rounded, Icons.check_rounded][fb.kind], color: Colors.white, size: 32),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                fb.title,
                                maxLines: 1,
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: fg),
                              ),
                            ),
                            Text(
                              fb.sub,
                              style: TextStyle(fontWeight: FontWeight.w700, color: fg),
                            ),
                          ],
                        ),
                      ),
                      FloatUp(text: '+${fb.gain} XP'),
                    ],
                  ),
                  if (fb.detail != null && !peek) ...[
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .44),
                      child: SingleChildScrollView(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: K.card(context), borderRadius: BorderRadius.circular(14)),
                          child: DefaultTextStyle.merge(
                            style: TextStyle(fontSize: 15, color: K.text(context), height: 1.5),
                            child: fb.detail!,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ChunkyButton(
                          key: const ValueKey('peek'),
                          label: peek ? '解説を見る' : '問題を見る',
                          icon: Icon(peek ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                          color: K.card(context),
                          shadow: K.line(context),
                          fg: K.text(context),
                          onTap: onPeek,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChunkyButton(label: '続ける', color: btn.$1, shadow: btn.$2, onTap: onNext),
                      ),
                    ],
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

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.state, required this.summary});
  final AppState state;
  final SessionSummary summary;
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int hop = 0;
  bool flipped = false;
  Timer? _dance;

  @override
  void initState() {
    super.initState();
    Sfx.play('win');
    WidgetsBinding.instance.addPostFrameCallback((_) => Fx.confetti());
    _dance = Timer.periodic(const Duration(milliseconds: 1700), (_) => setState(() => hop++));
    if (widget.summary.streakIncreased) {
      Future.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        setState(() => flipped = true);
        Sfx.play('ok');
        Sfx.haptic(true);
      });
    }
  }

  @override
  void dispose() {
    _dance?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final acc = s.total == 0 ? 0 : (s.good / s.total * 100).round();
    final mood = s.perfect
        ? Mood.joy
        : acc >= 60
        ? Mood.cheer
        : Mood.happy;
    final line = s.perfect
        ? '全問正解！すごすぎる！'
        : acc >= 60
        ? 'いい感じ！この調子でいこう'
        : 'おつかれさま！間違えた問題はちゃんと覚えておくね';
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.75),
            radius: 1.1,
            colors: [K.dark(context) ? const Color(0xFF173A86) : const Color(0xFFD8E7FF), K.bg(context)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  _Bubble(text: line),
                  const SizedBox(height: 14),
                  Center(
                    child: Kumo(mood: mood, size: 170, hop: hop),
                  ),
                  const SizedBox(height: 8),
                  _Enter(
                    delay: 150,
                    child: Text(
                      s.perfect ? 'パーフェクト！' : 'レッスン完了！',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: K.text(context)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _Stat(
                        label: '獲得XP',
                        icon: Icons.bolt_rounded,
                        color: K.sun,
                        delay: 300,
                        child: TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: s.xp),
                          duration: const Duration(milliseconds: 1100),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Text('$v'),
                        ),
                      ),
                      _Stat(
                        label: '正答率',
                        icon: Icons.track_changes_rounded,
                        color: K.ok,
                        delay: 450,
                        child: TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: acc),
                          duration: const Duration(milliseconds: 1100),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Text('$v%'),
                        ),
                      ),
                      _Stat(label: '時間', icon: Icons.timer_rounded, color: K.sky, delay: 600, child: Text('${s.minutes}分')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Enter(
                    delay: 800,
                    child: KCard(
                      child: Row(
                        children: [
                          AnimatedScale(
                            scale: flipped ? 1.18 : 1,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            child: Icon(Icons.local_fire_department_rounded, size: 52, color: widget.state.streak > 0 ? K.sun : K.mute(context)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    ClipRect(
                                      child: AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 450),
                                        transitionBuilder: (c, a) => SlideTransition(
                                          position: Tween(
                                            begin: const Offset(0, 1),
                                            end: Offset.zero,
                                          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
                                          child: c,
                                        ),
                                        child: Text(
                                          '${s.streakIncreased && !flipped ? widget.state.streak - 1 : widget.state.streak}',
                                          key: ValueKey(flipped),
                                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: K.sun, height: 1.1),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '日連続',
                                      style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
                                    ),
                                  ],
                                ),
                                Text(
                                  s.streakIncreased ? (flipped ? '連続記録がのびた！明日も会おうね' : '') : '今日はもう記録済み。えらい！',
                                  style: TextStyle(color: K.mute(context), fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (s.goalReached || s.maxCombo >= 3) ...[
                    const SizedBox(height: 10),
                    _Enter(
                      delay: 1000,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (s.goalReached) const _Badge(icon: Icons.emoji_events_rounded, text: '今日のゴール達成', color: K.ok),
                          if (s.maxCombo >= 3) _Badge(icon: Icons.whatshot_rounded, text: '最大 ${s.maxCombo} 連続正解', color: K.sun),
                          if (s.perfect) const _Badge(icon: Icons.star_rounded, text: 'パーフェクトボーナス +10', color: Color(0xFF7A5CFF)),
                        ],
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 20),
                    child: Text(
                      '間違えた問題は、忘れかけた頃にまた出てきます。',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: K.mute(context), fontSize: 13),
                    ),
                  ),
                  _Enter(
                    delay: 1100,
                    child: ChunkyButton(label: '続ける', onTap: () => Navigator.of(context).pop()),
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

/// Slides and fades a child in after [delay] ms.
class _Enter extends StatelessWidget {
  const _Enter({required this.delay, required this.child});
  final int delay;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 450 + delay),
    curve: Interval(delay / (450 + delay), 1, curve: Curves.easeOutCubic),
    builder: (_, t, c) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, (1 - t) * 24), child: c),
    ),
    child: child,
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.icon, required this.color, required this.delay, required this.child});
  final String label;
  final IconData icon;
  final Color color;
  final int delay;
  final Widget child;
  @override
  Widget build(BuildContext context) => Expanded(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Interval(delay / (600 + delay), 1, curve: Curves.elasticOut),
      builder: (_, t, ch) => Transform.scale(scale: t, child: ch),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(2.5),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 14, color: Colors.white),
                  const SizedBox(width: 3),
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: K.card(context), borderRadius: BorderRadius.circular(15.5)),
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 26, fontFeatures: const [FontFeature.tabularFigures()]),
                child: child,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: color.withValues(alpha: .5), width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
        ),
      ],
    ),
  );
}

/// A speech bubble whose tail points down at Kumo.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => _Enter(
    delay: 500,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: K.card(context),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context), fontSize: 15),
            ),
          ),
          CustomPaint(size: const Size(18, 9), painter: _TailPainter(K.card(context))),
        ],
      ),
    ),
  );
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );
  @override
  bool shouldRepaint(_TailPainter o) => o.color != color;
}
