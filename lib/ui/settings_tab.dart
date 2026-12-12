import 'package:material_ui/material_ui.dart';

import '../core/state.dart';
import '../services/platform.dart';
import 'home.dart' show Seg, pickTime;
import 'kumo.dart';
import 'theme.dart';

/// Settings tab: goals, reminder, practice options, how Kumo works, and data.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.state, required this.controller});
  final AppState state;
  final ScrollController controller;

  AppState get s => state;

  @override
  Widget build(BuildContext context) {
    Future<void> apply(VoidCallback f, {bool reschedule = false}) async {
      f();
      Sfx.enabled = s.sound;
      await s.save();
      if (reschedule) {
        final ok = await Reminder.schedule(on: s.reminder, hhmm: s.time);
        if (!ok && s.reminder && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('通知が許可されていません。端末の設定から許可してください。')));
        }
      }
    }

    final title = TextStyle(fontWeight: FontWeight.w800, color: K.text(context));
    final sub = TextStyle(color: K.mute(context), fontSize: 12.5);
    Widget group(String label, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: TextStyle(color: K.mute(context), fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ),
        KCard(
          padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
          child: Material(
            type: MaterialType.transparency,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TabHeader('設定'),
          Rise(
            delay: 0,
            child: group('学習の目標', [
              const SizedBox(height: 10),
              Text('1日の目標', style: title),
              const SizedBox(height: 8),
              Seg(values: const [30, 50, 80, 120], labels: const ['30XP', '50XP', '80XP', '120XP'], value: s.goal, check: false, onChanged: (v) => apply(() => s.goal = v)),
              const SizedBox(height: 16),
              Text('目標スコア', style: title),
              const SizedBox(height: 8),
              Seg(values: const [100, 110, 120, 130, 140], labels: const ['100', '110', '120', '130', '140'], value: s.target, check: false, onChanged: (v) => apply(() => s.target = v)),
              const SizedBox(height: 12),
            ]),
          ),
          Rise(
            delay: 60,
            child: group('リマインダー', [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('毎日のリマインダー', style: title),
                subtitle: Text('毎日 ${s.time} に通知', style: sub),
                value: s.reminder,
                onChanged: (v) => apply(() => s.reminder = v, reschedule: true),
              ),
              Divider(height: 1, thickness: 1.5, color: K.line(context)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('練習する時間', style: title),
                subtitle: Text('「いつやるか」を決めると続きやすくなります', style: sub),
                trailing: Text(
                  s.time,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: accent(context)),
                ),
                onTap: () async {
                  final t = await pickTime(context, s.time);
                  if (t != null) await apply(() => s.time = t, reschedule: true);
                },
              ),
            ]),
          ),
          Rise(
            delay: 120,
            child: group('練習', [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('効果音', style: title),
                value: s.sound,
                onChanged: (v) => apply(() => s.sound = v),
              ),
              Divider(height: 1, thickness: 1.5, color: K.line(context)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('制限時間', style: title),
                subtitle: Text('本番と同じように時間を区切って解く', style: sub),
                value: s.timer,
                onChanged: (v) => apply(() => s.timer = v),
              ),
            ]),
          ),
          const Rise(delay: 180, child: _ScienceCard()),
          const SizedBox(height: 20),
          Rise(
            delay: 220,
            child: group('データ', [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.lock_rounded, color: K.ok, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text('学習データはこの端末の中だけに保存され、外部には送信されません。', style: sub.copyWith(height: 1.45))),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1.5, color: K.line(context)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.info_outline_rounded, color: K.mute(context)),
                title: Text('ライセンス', style: title),
                subtitle: Text('フォントとライブラリのライセンス', style: sub),
                trailing: Icon(Icons.chevron_right_rounded, color: K.mute(context)),
                onTap: () => showLicensePage(context: context, applicationName: 'Kumo', applicationLegalese: 'DET 形式の英語練習アプリ。問題・イラスト・効果音はオリジナルです。'),
              ),
              Divider(height: 1, thickness: 1.5, color: K.line(context)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_forever_rounded, color: K.bad),
                title: const Text(
                  '学習記録をリセット',
                  style: TextStyle(fontWeight: FontWeight.w800, color: K.bad),
                ),
                onTap: () async {
                  final first = await _confirm(context, '学習記録をリセットしますか？', 'XP・連続日数・復習予定・スキル記録がすべて消えます。');
                  if (!first || !context.mounted) return;
                  final second = await _confirm(context, '本当に消しますか？', 'この操作は取り消せません。');
                  if (second) await s.reset();
                },
              ),
            ]),
          ),
          Center(
            child: Column(
              children: [
                const Kumo(mood: Mood.calm, size: 64),
                const SizedBox(height: 4),
                Text(
                  'Kumo',
                  style: TextStyle(fontWeight: FontWeight.w800, color: accent(context), fontSize: 16),
                ),
                Text('毎日すこしずつ、いっしょに。', style: sub),
              ],
            ),
          ),
        ],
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
