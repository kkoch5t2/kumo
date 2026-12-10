import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'engine.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _parse(String k) {
  final p = k.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

String addDays(String k, int n) {
  final d = _parse(k);
  return dayKey(DateTime.utc(d.year, d.month, d.day + n));
}

int daysBetween(String a, String b) => _parse(b).difference(_parse(a)).inDays;

class SrsCard {
  SrsCard({this.box = 0, this.seen = 0, this.correct = 0, required this.due});
  int box, seen, correct;
  String due;
  Map<String, dynamic> toJson() => {'b': box, 'n': seen, 'k': correct, 'due': due};
  factory SrsCard.fromJson(Map<String, dynamic> j) =>
      SrsCard(box: j['b'] ?? 0, seen: j['n'] ?? 0, correct: j['k'] ?? 0, due: j['due'] ?? '0000-00-00');
}

class Attempt {
  const Attempt(this.score, this.lvl);
  final double score;
  final int lvl;
}

class SessionSummary {
  const SessionSummary({required this.xp, required this.good, required this.total, required this.maxCombo, required this.minutes, required this.streakIncreased, required this.goalReached, required this.perfect});
  final int xp, good, total, maxCombo, minutes;
  final bool streakIncreased, goalReached, perfect;
}

/// All learner progress. Persisted as one JSON document on the device only.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock, Random? random})
      : _clock = clock ?? DateTime.now,
        rnd = random ?? Random();

  static const storageKey = 'kumo_state_v1';
  final DateTime Function() _clock;
  final Random rnd;
  SharedPreferences? _prefs;

  int xp = 0, streak = 0, best = 0, freeze = 0, goal = 50, target = 120, sessions = 0;
  String? last;
  List<String> frozen = [];
  String time = '21:00';
  bool sound = true, timer = true, onboarded = false, reminder = true;
  Map<String, int> days = {};
  Map<String, SrsCard> srs = {};
  Map<TaskType, double> rate = {};
  Map<TaskType, List<Attempt>> hist = {};

  String get today => dayKey(_clock());

  // ---------- persistence ----------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(storageKey);
    if (raw != null) {
      try {
        fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {/* corrupted: start fresh rather than crash */}
    }
    notifyListeners();
  }

  Future<void> save() async {
    notifyListeners();
    await _prefs?.setString(storageKey, jsonEncode(toJson()));
  }

  Map<String, dynamic> toJson() => {
        'v': 1, 'xp': xp, 'streak': streak, 'best': best, 'freeze': freeze, 'goal': goal, 'target': target,
        'sessions': sessions, 'last': last, 'frozen': frozen, 'time': time, 'sound': sound, 'timer': timer,
        'onboarded': onboarded, 'reminder': reminder, 'days': days,
        'srs': srs.map((k, v) => MapEntry(k, v.toJson())),
        'rate': rate.map((k, v) => MapEntry(k.name, v)),
        'hist': hist.map((k, v) => MapEntry(k.name, v.map((a) => [a.score, a.lvl]).toList())),
      };

  void fromJson(Map<String, dynamic> j) {
    xp = j['xp'] ?? 0;
    streak = j['streak'] ?? 0;
    best = j['best'] ?? 0;
    freeze = j['freeze'] ?? 0;
    goal = j['goal'] ?? 50;
    target = j['target'] ?? 120;
    sessions = j['sessions'] ?? 0;
    last = j['last'];
    frozen = List<String>.from(j['frozen'] ?? const []);
    time = j['time'] ?? '21:00';
    sound = j['sound'] ?? true;
    timer = j['timer'] ?? true;
    onboarded = j['onboarded'] ?? false;
    reminder = j['reminder'] ?? true;
    days = Map<String, int>.from(j['days'] ?? const {});
    srs = (j['srs'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, SrsCard.fromJson(Map<String, dynamic>.from(v))));
    TaskType? t(String n) => TaskType.values.where((e) => e.name == n).firstOrNull;
    rate = {for (final e in (j['rate'] as Map<String, dynamic>? ?? {}).entries) if (t(e.key) != null) t(e.key)!: (e.value as num).toDouble()};
    hist = {
      for (final e in (j['hist'] as Map<String, dynamic>? ?? {}).entries)
        if (t(e.key) != null) t(e.key)!: (e.value as List).map((a) => Attempt((a[0] as num).toDouble(), a[1] as int)).toList()
    };
  }

  Future<void> reset() async {
    fromJson({'onboarded': true, 'time': time, 'goal': goal, 'target': target});
    await save();
  }

  // ---------- streak ----------
  int get currentStreak {
    if (last == null) return 0;
    final g = daysBetween(last!, today);
    if (g <= 1) return streak;
    if (g == 2 && freeze > 0) return streak;
    return 0;
  }

  int get todayXp => days[today] ?? 0;
  bool get goalDone => todayXp >= goal;

  /// Returns true when the streak counter went up today.
  bool bumpStreak() {
    final t = today;
    if (last == t) return false;
    final g = last == null ? 99 : daysBetween(last!, t);
    if (g == 1) {
      streak++;
    } else if (g == 2 && freeze > 0) {
      freeze--;
      frozen.add(addDays(t, -1));
      streak++;
    } else {
      streak = 1;
    }
    last = t;
    best = max(best, streak);
    if (streak % 7 == 0) freeze = min(2, freeze + 1);
    if (frozen.length > 14) frozen = frozen.sublist(frozen.length - 14);
    return true;
  }

  // ---------- spaced repetition ----------
  List<String> get dueIds => srs.entries.where((e) => e.value.due.compareTo(today) <= 0).map((e) => e.key).toList();

  bool isDue(String id) => srs[id] != null && srs[id]!.due.compareTo(today) <= 0;

  void srsUpdate(String id, bool good) {
    final c = srs[id] ?? SrsCard(due: today);
    c.seen++;
    if (good) {
      c.correct++;
      c.box = min(5, c.box + 1);
    } else {
      c.box = 0;
    }
    c.due = addDays(today, kIntervals[c.box]);
    srs[id] = c;
  }

  // ---------- adaptive difficulty ----------
  int levelOf(TaskType t) => (rate[t] ?? 1.6).round().clamp(1, 3);

  void record(Task task, double score) {
    final good = score >= .8, mid = !good && score >= .5;
    if (task.type != TaskType.rs && !task.retry) srsUpdate(task.item.id, good);
    final h = hist.putIfAbsent(task.type, () => []);
    h.add(Attempt(double.parse(score.toStringAsFixed(2)), task.item.lvl));
    if (h.length > 30) h.removeAt(0);
    if (!task.retry) {
      final r = rate[task.type] ?? 1.6;
      rate[task.type] = (r + (good ? .18 : mid ? -.05 : -.22)).clamp(1.0, 3.4);
    }
  }

  double mastery(TaskType t) {
    final h = (hist[t] ?? const []).reversed.take(10).toList();
    if (h.isEmpty) return 0;
    return h.map((a) => a.score).reduce((a, b) => a + b) / h.length;
  }

  /// Practice estimate on the 10-160 scale. Not a prediction of an official score.
  (int?, List<int?>) estimate() {
    const weight = [0, .72, .9, 1.05];
    final skill = <Skill, double?>{};
    for (final s in Skill.values) {
      final xs = <Attempt>[for (final t in TaskType.values.where((t) => t.skill == s)) ...(hist[t] ?? const [])];
      final lastN = xs.length > 20 ? xs.sublist(xs.length - 20) : xs;
      skill[s] = lastN.length >= 3 ? lastN.map((a) => a.score * weight[a.lvl]).reduce((a, b) => a + b) / lastN.length : null;
    }
    final sub = kSubscores.map((e) {
      final v = e.$3.map((s) => skill[s]).whereType<double>().toList();
      if (v.isEmpty) return null;
      final avg = v.reduce((a, b) => a + b) / v.length;
      return (((25 + avg * 130) / 5).round() * 5).clamp(10, 160);
    }).toList();
    final have = sub.whereType<int>().toList();
    final all = have.length >= 2 ? ((have.reduce((a, b) => a + b) / have.length) / 5).round() * 5 : null;
    return (all, sub);
  }

  // ---------- building sessions ----------
  static const _order = [TaskType.rs, TaskType.rc, TaskType.lt, TaskType.fb, TaskType.ir, TaskType.ra, TaskType.wp, TaskType.lt, TaskType.fb, TaskType.sp, TaskType.rw];

  Task pick(TaskType type, Set<String> used) {
    if (type == TaskType.rs) return readSelect(used);
    final lvl = levelOf(type);
    final avail = type.pool.where((x) => !used.contains(x.id)).toList();
    final due = avail.where((x) => isDue(x.id)).toList();
    if (due.isNotEmpty) return Task(type, due.first, review: true);
    int key(Item x) {
      final c = srs[x.id];
      return (x.lvl - lvl).abs() * 2 + (c != null ? 1 : 0) + (c != null && c.due.compareTo(today) > 0 ? 2 : 0);
    }
    avail.shuffle(rnd);
    avail.sort((a, b) => key(a) - key(b));
    final item = avail.isNotEmpty ? avail.first : (type.pool.toList()..shuffle(rnd)).first;
    return Task(type, item);
  }

  Task readSelect(Set<String> used, {List<Word>? force}) {
    final lvl = levelOf(TaskType.rs);
    final dueW = kWords.where((w) => isDue(w.id) && !used.contains(w.id)).toList();
    final picked = (force ?? dueW).take(6).toList();
    final names = picked.map((w) => w.w).toSet();
    List<Word> near(bool real) {
      final l = kWords.where((w) => w.real == real && (w.lvl - lvl).abs() <= 1 && !names.contains(w.w)).toList()..shuffle(rnd);
      l.sort((a, b) => (a.lvl - lvl).abs() - (b.lvl - lvl).abs());
      return l;
    }
    final real = near(true), fake = near(false);
    final list = [...picked];
    var ri = 0, fi = 0;
    while (list.length < 16) {
      if (list.where((w) => w.real).length < 8 && ri < real.length) {
        list.add(real[ri++]);
      } else if (fi < fake.length) {
        list.add(fake[fi++]);
      } else if (ri < real.length) {
        list.add(real[ri++]);
      } else {
        break;
      }
    }
    used.addAll(list.map((w) => w.id));
    list.shuffle(rnd);
    return Task(TaskType.rs, Item(id: 'rs', lvl: lvl), words: list, review: dueW.isNotEmpty);
  }

  List<Task> build(String kind, [TaskType? only]) {
    final used = <String>{};
    final out = <Task>[];
    if (kind == 'skill' && only != null) {
      final n = switch (only) { TaskType.rw || TaskType.sp || TaskType.ir => 2, TaskType.rc => 3, _ => 5 };
      for (var i = 0; i < n; i++) {
        final t = pick(only, used);
        used.add(t.item.id);
        out.add(t);
      }
      return out;
    }
    final due = dueIds;
    if (kind == 'review') {
      final words = due.where((k) => k.startsWith('w-')).toSet();
      if (words.isNotEmpty) out.add(readSelect(used, force: kWords.where((w) => words.contains(w.id)).toList()));
      for (final k in due.where((k) => !k.startsWith('w-'))) {
        for (final t in TaskType.values) {
          final it = t.pool.where((x) => x.id == k).firstOrNull;
          if (it != null && out.length < 8) {
            out.add(Task(t, it, review: true));
            used.add(k);
          }
        }
      }
      return out;
    }
    final n = sessions < 1 ? 6 : 8;
    final start = (sessions * 3) % _order.length;
    final seq = <TaskType>[];
    for (var i = 0; seq.length < n; i++) {
      final t = _order[(start + i) % _order.length];
      if (seq.where((x) => x == t).length < 2) seq.add(t);
    }
    final dueTypes = <TaskType>{
      for (final k in due)
        if (k.startsWith('w-')) TaskType.rs else ...TaskType.values.where((t) => t.pool.any((x) => x.id == k))
    }.take(3).toList();
    final rest = seq.where((t) => !dueTypes.contains(t)).take(n - dueTypes.length);
    for (final t in [...dueTypes, ...rest]) {
      final task = pick(t, used);
      used.add(task.item.id);
      out.add(task);
    }
    return out;
  }

  /// Apply the end of a session: XP, daily log, streak.
  SessionSummary finishSession({required int xpGained, required int good, required int total, required int maxCombo, required Duration took}) {
    final t = today;
    final before = days[t] ?? 0;
    final perfect = total > 0 && good == total;
    final gained = xpGained + (perfect ? 10 : 0);
    xp += gained;
    days[t] = before + gained;
    final up = bumpStreak();
    sessions++;
    if (days.length > 120) {
      final ks = days.keys.toList()..sort();
      days.remove(ks.first);
    }
    save();
    return SessionSummary(
      xp: gained, good: good, total: total, maxCombo: maxCombo,
      minutes: max(1, took.inSeconds ~/ 60), streakIncreased: up,
      goalReached: before < goal && days[t]! >= goal, perfect: perfect);
  }
}

/// XP for one answer.
int xpFor(double score, int lvl, int combo) => (4 + 12 * score * (.8 + lvl * .15)).round() + (combo >= 3 ? 3 : 0);
