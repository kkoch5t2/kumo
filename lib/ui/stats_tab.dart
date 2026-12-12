import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/state.dart';
import 'home.dart' show showStreak;
import 'session.dart';
import 'theme.dart';

const _w = ['月', '火', '水', '木', '金', '土', '日'];

/// Stats tab: totals, the last two weeks, the score estimate and accuracy per format.
class StatsTab extends StatelessWidget {
  const StatsTab({super.key, required this.state, required this.controller});
  final AppState state;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final st = state.currentStreak;
    final tiles = [
      (Icons.local_fire_department_rounded, K.sun, '$st日', '連続日数', () => showStreak(context, state)),
      (Icons.bolt_rounded, K.sky, '${state.xp}', '累計XP', null),
      (Icons.check_circle_rounded, K.ok, '${state.sessions}', 'レッスン', null),
      (Icons.verified_rounded, const Color(0xFF7A5CFF), '${state.settled}', '定着した問題', null),
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TabHeader('記録', subtitle: 'ここまでの積み重ね'),
          Rise(
            delay: 0,
            child: Column(
              children: [
                for (var r = 0; r < 2; r++) ...[
                  if (r > 0) const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var c = 0; c < 2; c++) ...[
                          if (c > 0) const SizedBox(width: 10),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final (icon, color, value, label, onTap) = tiles[r * 2 + c];
                                return _StatTile(icon: icon, color: color, value: value, label: label, onTap: onTap);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Rise(delay: 80, child: _XpChart(state: state)),
          const SizedBox(height: 14),
          Rise(delay: 160, child: EstimateCard(state: state)),
          const SizedBox(height: 22),
          Rise(delay: 220, child: const SectionTitle('形式ごとの正答率')),
          const SizedBox(height: 10),
          Rise(delay: 260, child: _Accuracy(state: state)),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.color, required this.value, required this.label, this.onTap});
  final IconData icon;
  final Color color;
  final String value, label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: K.mute(context), fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right_rounded, size: 20, color: K.mute(context)),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: K.text(context), height: 1.15),
          ),
        ),
      ],
    );
    if (onTap != null) {
      return PressCard(onTap: onTap, semantics: '$label $value。詳細を開く', child: body);
    }
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: KCard(padding: const EdgeInsets.all(14), child: body),
    );
  }
}

/// XP per day for the last 14 days, with the daily goal as a line.
class _XpChart extends StatelessWidget {
  const _XpChart({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = state.today;
    final keys = [for (var i = 13; i >= 0; i--) addDays(today, -i)];
    final xs = [for (final k in keys) state.days[k] ?? 0];
    final week = xs.skip(7).fold(0, (a, b) => a + b);
    final prev = xs.take(7).fold(0, (a, b) => a + b);
    final top = max(state.goal * 1.25, xs.fold(0, max).toDouble());
    const h = 96.0;
    final diff = week - prev;
    return KCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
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
                      '直近14日のXP',
                      style: TextStyle(fontWeight: FontWeight.w800, color: K.text(context)),
                    ),
                    Text(
                      '線は1日の目標（${state.goal} XP）',
                      style: TextStyle(color: K.mute(context), fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '今週 $week XP',
                    style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context)),
                  ),
                  Text(
                    prev == 0 && week == 0 ? '' : '先週より ${diff >= 0 ? '+' : ''}$diff',
                    style: TextStyle(color: diff >= 0 ? K.ok : K.mute(context), fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: h,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: h * state.goal / top,
                  child: Container(height: 2, color: K.sun.withValues(alpha: .7)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 14; i++)
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: xs[i] / top),
                            duration: Duration(milliseconds: 500 + i * 40),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, _) => Container(
                              width: 13,
                              height: xs[i] == 0 ? 4 : max(6, h * v),
                              decoration: BoxDecoration(
                                color: xs[i] == 0
                                    ? K.soft(context)
                                    : xs[i] >= state.goal
                                    ? K.sky
                                    : K.sky.withValues(alpha: .45),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 14; i++)
                Expanded(
                  child: Text(
                    i == 13 ? '今日' : (i % 2 == 1 ? _w[DateTime.parse(keys[i]).weekday - 1] : ''),
                    textAlign: TextAlign.center,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: TextStyle(color: i == 13 ? accent(context) : K.mute(context), fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Recent accuracy per format.
class _Accuracy extends StatelessWidget {
  const _Accuracy({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => KCard(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    child: Column(
      children: [
        for (final t in TaskType.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Builder(
              builder: (context) {
                final tried = (state.hist[t] ?? const []).isNotEmpty;
                final m = state.mastery(t);
                return Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: Color(t.color), borderRadius: BorderRadius.circular(8)),
                      child: Icon(typeIcon(t), color: Colors.white, size: 15),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.ja,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: K.text(context)),
                          ),
                          const SizedBox(height: 5),
                          Meter(value: m, color: Color(t.color), height: 7),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        tried ? '${(m * 100).round()}%' : '--',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: tried ? K.text(context) : K.mute(context)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('各形式の直近10問の平均です。', style: TextStyle(color: K.mute(context), fontSize: 11.5)),
          ),
        ),
      ],
    ),
  );
}

class EstimateCard extends StatelessWidget {
  const EstimateCard({super.key, required this.state});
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
          Text(all == null ? '各スキルを数問ずつ解くと目安が出ます。' : '直近の正答と難易度から計算した目安です。', style: TextStyle(color: K.mute(context), fontSize: 11.5)),
        ],
      ),
    );
  }
}
