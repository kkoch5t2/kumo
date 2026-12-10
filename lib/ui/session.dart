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
  int i = 0, xp = 0, combo = 0, maxCombo = 0, good = 0, total = 0, shake = 0;
  GlobalKey<TaskViewState> viewKey = GlobalKey();
  Timer? timer;
  int left = 0, elapsed = 0;
  bool grading = false;
  _Feedback? fb;

  Task get task => tasks[i];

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
    for (final (w, wOk) in r.words) {
      widget.state.srsUpdate('w-$w', wOk);
    }
    final requeue = !ok && !task.retry && task.type.retryable;
    if (requeue) tasks.add(task.asRetry());
    Sfx.play(ok ? 'ok' : 'bad');
    Sfx.haptic(ok);
    const praise = ['すばらしい！', '完璧！', 'その調子！', 'いいね！'];
    setState(() {
      grading = false;
      if (!ok) shake++;
      fb = _Feedback(
        mood: ok ? Mood.joy : mid ? Mood.wow : Mood.sad,
        kind: ok ? 2 : mid ? 1 : 0,
        title: ok ? praise[DateTime.now().millisecond % 4] : mid ? 'おしい！' : (timeout ? '時間切れ' : '大丈夫、ここで覚えよう'),
        sub: '${ok ? (combo >= 3 ? '$combo問連続正解中' : '正解') : mid ? 'あと少し。下で確認しよう' : (requeue ? '最後にもう一度出すよ' : '次に出たときに取り返そう')} ・ ${(s * 100).round()}点 ・ +$gain XP',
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

  void _next() {
    if (i + 1 >= tasks.length) {
      final sum = widget.state.finishSession(xpGained: xp, good: good, total: total, maxCombo: maxCombo, took: DateTime.now().difference(started));
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, _, _) => ResultScreen(state: widget.state, summary: sum),
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      ));
      return;
    }
    setState(() {
      i++;
      fb = null;
      viewKey = GlobalKey();
    });
    _startTimer();
  }

  Future<bool> _confirmQuit() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('練習をやめますか？'),
        content: const Text('ここまでの回答は復習に反映されますが、XP と連続記録はセッションを最後まで終えたときに入ります。'),
        actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('続ける')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('やめる'))],
      ),
    );
    if (r == true) widget.state.save();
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
          child: Stack(children: [
            Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                child: Row(children: [
                  IconButton(
                    tooltip: 'やめる',
                    icon: Icon(Icons.close_rounded, color: K.mute(context), size: 28),
                    onPressed: () async {
                      if (await _confirmQuit() && context.mounted) Navigator.of(context).pop();
                    },
                  ),
                  Expanded(child: _Progress(value: i / tasks.length)),
                  const SizedBox(width: 12),
                  Icon(Icons.timer_outlined, size: 18, color: low ? K.bad : K.mute(context)),
                  const SizedBox(width: 3),
                  Text('${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}', style: TextStyle(fontWeight: FontWeight.w800, color: low ? K.bad : K.mute(context), fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, fb != null ? 320 : 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.15, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: c)),
                        child: Shake(
                          key: ValueKey('$i-${t.type.name}'),
                          trigger: shake,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _TaskHeader(task: t, combo: combo),
                            TaskView.of(t, viewKey, () => setState(() {})),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (fb == null)
                Container(
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: K.line(context), width: 2))),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: ChunkyButton(label: grading ? '採点中…' : 'チェック', onTap: (viewKey.currentState?.ready ?? false) && !grading ? () => _check() : null),
                    ),
                  ),
                ),
            ]),
            if (fb != null) Align(alignment: Alignment.bottomCenter, child: _FeedbackSheet(fb: fb!, onNext: _next)),
          ]),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});
  final double value;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => Container(
          height: 16,
          decoration: BoxDecoration(color: K.line(context), borderRadius: BorderRadius.circular(99)),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            width: c.maxWidth * value.clamp(0, 1),
            decoration: BoxDecoration(color: K.ok, borderRadius: BorderRadius.circular(99)),
            child: Align(alignment: Alignment.topCenter, child: Container(margin: const EdgeInsets.fromLTRB(8, 3, 8, 0), height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .35), borderRadius: BorderRadius.circular(9)))),
          ),
        ),
      );
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader({required this.task, required this.combo});
  final Task task;
  final int combo;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: Color(task.type.color), borderRadius: BorderRadius.circular(10)), child: Icon(typeIcon(task.type), color: Colors.white, size: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${task.retry ? 'もう一度チャレンジ' : task.review ? '復習' : 'Lv${task.item.lvl}'} ・ ${task.type.ja}', style: TextStyle(fontSize: 13, color: K.mute(context), fontWeight: FontWeight.w700)),
              Text(task.type.en, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: K.text(context))),
            ]),
          ),
          if (combo >= 3)
            TweenAnimationBuilder<double>(
              key: ValueKey(combo),
              tween: Tween(begin: .3, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (_, s, c) => Transform.scale(scale: s, child: c),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: K.sun, borderRadius: BorderRadius.circular(99)), child: Text('$combo連続！', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
            ),
        ]),
      );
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
  const _FeedbackSheet({required this.fb, required this.onNext});
  final _Feedback fb;
  final VoidCallback onNext;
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
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .7),
        color: bg,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Kumo(mood: fb.mood, size: 64),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(fb.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: fg)),
                      Text(fb.sub, style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
                    ]),
                  ),
                  FloatUp(text: '+${fb.gain} XP'),
                ]),
                if (fb.detail != null) ...[
                  const SizedBox(height: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: K.card(context), borderRadius: BorderRadius.circular(14)),
                        child: DefaultTextStyle.merge(style: TextStyle(fontSize: 15, color: K.text(context), height: 1.5), child: fb.detail!),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ChunkyButton(label: '続ける', color: btn.$1, shadow: btn.$2, onTap: onNext),
              ]),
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
  @override
  void initState() {
    super.initState();
    Sfx.play('win');
    WidgetsBinding.instance.addPostFrameCallback((_) => Fx.confetti());
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final acc = s.total == 0 ? 0 : (s.good / s.total * 100).round();
    Widget stat(String label, Widget value, Color c, int delay) => Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + delay),
            curve: Interval(delay / (500 + delay), 1, curve: Curves.elasticOut),
            builder: (_, t, ch) => Transform.scale(scale: t, child: ch),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: c, width: 2)),
              child: Column(children: [Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 13)), DefaultTextStyle.merge(style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 26), child: value)]),
            ),
          ),
        );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.all(20), children: [
              const SizedBox(height: 10),
              const Center(child: Kumo(mood: Mood.joy, size: 150)),
              const SizedBox(height: 12),
              Text(s.perfect ? 'パーフェクト！' : 'セッション完了！', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: K.text(context))),
              const SizedBox(height: 18),
              Row(children: [
                stat('獲得XP', TweenAnimationBuilder<int>(tween: IntTween(begin: 0, end: s.xp), duration: const Duration(milliseconds: 900), builder: (_, v, _) => Text('$v')), K.sunDark, 0),
                stat('正答率', Text('$acc%'), K.okDark, 150),
                stat('時間', Text('${s.minutes}分'), K.sky, 300),
              ]),
              const SizedBox(height: 18),
              if (s.streakIncreased)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, t, c) => Transform.scale(scale: t, child: c),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.local_fire_department_rounded, color: K.sun, size: 46),
                    Text('${widget.state.streak}日連続！', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: K.sun)),
                  ]),
                ),
              if (s.goalReached) const Padding(padding: EdgeInsets.only(top: 8), child: Text('今日のゴール達成', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: K.okDark))),
              if (s.maxCombo >= 3) Padding(padding: const EdgeInsets.only(top: 6), child: Text('最大コンボ ${s.maxCombo}', textAlign: TextAlign.center, style: TextStyle(color: K.mute(context)))),
              Padding(padding: const EdgeInsets.only(top: 8, bottom: 24), child: Text('間違えた問題は間隔反復で明日以降また出てきます。', textAlign: TextAlign.center, style: TextStyle(color: K.mute(context), fontSize: 13))),
              ChunkyButton(label: 'ホームへ', onTap: () => Navigator.of(context).pop()),
            ]),
          ),
        ),
      ),
    );
  }
}
