import 'package:material_ui/material_ui.dart';

import '../core/engine.dart';
import '../core/state.dart';
import 'kumo.dart';
import 'session.dart';
import 'theme.dart';

String skillJa(Skill s) => switch (s) {
  Skill.reading => '読む',
  Skill.listening => '聞く',
  Skill.writing => '書く',
  Skill.speaking => '話す',
};

String skillEn(Skill s) => switch (s) {
  Skill.reading => 'Reading',
  Skill.listening => 'Listening',
  Skill.writing => 'Writing',
  Skill.speaking => 'Speaking',
};

Color darker(Color c, [double t = .22]) => Color.lerp(c, Colors.black, t)!;

/// Practice tab: one format at a time, grouped by skill.
class PracticeTab extends StatelessWidget {
  const PracticeTab({super.key, required this.state, required this.controller, required this.onStart});
  final AppState state;
  final ScrollController controller;
  final ValueChanged<TaskType> onStart;

  @override
  Widget build(BuildContext context) {
    var delay = 60;
    return SafeArea(
      bottom: false,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TabHeader('練習', subtitle: '形式をえらんで、短く集中'),
          Rise(
            delay: 0,
            child: _Suggest(state: state, onStart: onStart),
          ),
          for (final sk in Skill.values) ...[
            const SizedBox(height: 22),
            Rise(
              delay: delay += 50,
              child: _SkillHeader(skill: sk),
            ),
            const SizedBox(height: 10),
            for (final t in TaskType.values.where((t) => t.skill == sk)) ...[
              Rise(
                delay: delay += 30,
                child: FormatTile(type: t, state: state, onTap: () => onStart(t)),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _SkillHeader extends StatelessWidget {
  const _SkillHeader({required this.skill});
  final Skill skill;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          skillJa(skill),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: K.text(context)),
        ),
        const SizedBox(width: 8),
        Text(
          skillEn(skill),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: K.mute(context)),
        ),
      ],
    ),
  );
}

/// Suggested format, with Kumo cheering it on.
class _Suggest extends StatelessWidget {
  const _Suggest({required this.state, required this.onStart});
  final AppState state;
  final ValueChanged<TaskType> onStart;

  @override
  Widget build(BuildContext context) {
    final t = state.suggested;
    final c = Color(t.color);
    final tried = (state.hist[t] ?? const []).isNotEmpty;
    final n = AppState.skillLength(t);
    return KCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              const Kumo(mood: Mood.cheer, size: 84),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(99)),
                      child: Text(
                        'おすすめ',
                        style: TextStyle(color: K.dark(context) ? Color.lerp(c, Colors.white, .35) : c, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.ja,
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: K.text(context), height: 1.3),
                    ),
                    const SizedBox(height: 2),
                    Text(tried ? '最近の正答率は${(state.mastery(t) * 100).round()}%。ここを伸ばそう' : 'まだ挑戦していない形式です', style: TextStyle(color: K.mute(context), fontSize: 12.5, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ChunkyButton(label: '$n問やってみる', icon: const Icon(Icons.play_arrow_rounded), color: c, shadow: darker(c), height: 50, onTap: () => onStart(t)),
        ],
      ),
    );
  }
}

/// One practice format: level, length and recent accuracy.
class FormatTile extends StatelessWidget {
  const FormatTile({super.key, required this.type, required this.state, required this.onTap});
  final TaskType type;
  final AppState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Color(type.color);
    final tried = (state.hist[type] ?? const []).isNotEmpty;
    final m = state.mastery(type);
    final n = AppState.skillLength(type);
    final minutes = (n * type.seconds / 60).ceil();
    return PressCard(
      onTap: onTap,
      semantics: '${type.ja}、${type.en}。$n問、約$minutes分。レベル${state.levelOf(type)}',
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: darker(c), offset: const Offset(0, 3))],
            ),
            child: Icon(typeIcon(type), color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        type.ja,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w900, color: K.text(context), fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: K.soft(context), borderRadius: BorderRadius.circular(99)),
                      child: Text(
                        'Lv${state.levelOf(type)}',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: accent(context)),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${type.en}・$n問・約$minutes分',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: K.mute(context), fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Meter(value: m, color: c, height: 8),
                    ),
                    SizedBox(
                      width: 46,
                      child: Text(
                        tried ? '${(m * 100).round()}%' : '未挑戦',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: tried ? K.text(context) : K.mute(context)),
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
