import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'engine.dart';

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
  factory SrsCard.fromJson(Map<String, dynamic> j) => SrsCard(box: j['b'] ?? 0, seen: j['n'] ?? 0, correct: j['k'] ?? 0, due: j['due'] ?? '0000-00-00');
}

class Attempt {
  const Attempt(this.score, this.lvl);
  final double score;
  final int lvl;
}

class SessionSummary {
  const SessionSummary({
    required this.xp,
    required this.good,
    required this.total,
    required this.maxCombo,
    required this.minutes,
    required this.streakIncreased,
    required this.goalReached,
    required this.perfect,
  });
  final int xp, good, total, maxCombo, minutes;
  final bool streakIncreased, goalReached, perfect;
}

/// All learner progress. Persisted as one JSON document on the device only.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock, Random? random}) : _clock = clock ?? DateTime.now, rnd = random ?? Random();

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

  /// Ids of recently shown items and words, newest last. Used to keep
  /// sessions varied; stays on the device like the rest of the state.
  List<String> recent = [];
  static const recentCap = 240;

  String get today => dayKey(_clock());

  // ---------- persistence ----------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(storageKey);
    if (raw != null) {
      try {
        fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        /* corrupted: start fresh rather than crash */
      }
    }
    notifyListeners();
  }

  Future<void> save() async {
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async => _prefs?.setString(storageKey, jsonEncode(toJson()));

  Map<String, dynamic> toJson() => {
    'v': 1,
    'xp': xp,
    'streak': streak,
    'best': best,
    'freeze': freeze,
    'goal': goal,
    'target': target,
    'sessions': sessions,
    'last': last,
    'frozen': frozen,
    'time': time,
    'sound': sound,
    'timer': timer,
    'onboarded': onboarded,
    'reminder': reminder,
    'days': days,
    'srs': srs.map((k, v) => MapEntry(k, v.toJson())),
    'rate': rate.map((k, v) => MapEntry(k.name, v)),
    'hist': hist.map((k, v) => MapEntry(k.name, v.map((a) => [a.score, a.lvl]).toList())),
    'recent': recent,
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
    recent = List<String>.from(j['recent'] ?? const []);
    TaskType? t(String n) => TaskType.values.where((e) => e.name == n).firstOrNull;
    rate = {
      for (final e in (j['rate'] as Map<String, dynamic>? ?? {}).entries)
        if (t(e.key) != null) t(e.key)!: (e.value as num).toDouble(),
    };
    hist = {
      for (final e in (j['hist'] as Map<String, dynamic>? ?? {}).entries)
        if (t(e.key) != null) t(e.key)!: (e.value as List).map((a) => Attempt((a[0] as num).toDouble(), a[1] as int)).toList(),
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

  /// Read and Select results. A word only enters the review schedule when the
  /// learner judged it wrong; a word that was due is moved on either way. Words
  /// judged right that were not due (fillers, or ones scheduled for later) are
  /// left alone, so a review lesson never adds to the pile it is clearing.
  void recordWords(Iterable<(String, bool)> results) {
    for (final (w, ok) in results) {
      final id = 'w-$w';
      if (!ok || isDue(id)) srsUpdate(id, ok);
    }
  }

  /// True when [task] brings back something the learner got wrong last time
  /// (box 0), as opposed to a correct item whose interval has simply run out.
  bool missedBefore(Task task) {
    bool missed(String id) => isDue(id) && srs[id]!.box == 0;
    if (task.type == TaskType.rs) return task.words.any((w) => missed(w.id));
    return missed(task.item.id);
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
      rate[task.type] =
          (r +
                  (good
                      ? .18
                      : mid
                      ? -.05
                      : -.22))
              .clamp(1.0, 3.4);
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
  /// Session flow: short input tasks first, then longer reading/speaking,
  /// then open production. Each session draws a fresh random mix.
  static const _warm = [TaskType.rs, TaskType.rc, TaskType.fb, TaskType.lt];
  static const _core = [TaskType.ir, TaskType.ra, TaskType.lt, TaskType.fb];
  static const _make = [TaskType.wp, TaskType.sp, TaskType.rw];

  /// How recently [id] was shown: 0 = never (or long ago), up to 1 = just now.
  double _recency(String id) {
    final i = recent.lastIndexOf(id);
    return i < 0 ? 0 : (i + 1) / recent.length;
  }

  void _remember(Iterable<String> ids) {
    for (final id in ids) {
      recent.remove(id);
      recent.add(id);
    }
    if (recent.length > recentCap) recent.removeRange(0, recent.length - recentCap);
  }

  /// Weighted random choice; falls back to uniform when all weights are zero.
  T _draw<T>(List<T> xs, double Function(T) weight) {
    final w = xs.map(weight).toList();
    final total = w.fold(0.0, (a, b) => a + b);
    if (total <= 0) return xs[rnd.nextInt(xs.length)];
    var r = rnd.nextDouble() * total;
    for (var i = 0; i < xs.length; i++) {
      r -= w[i];
      if (r <= 0) return xs[i];
    }
    return xs.last;
  }

  Task pick(TaskType type, Set<String> used) {
    if (type == TaskType.rs) return readSelect(used);
    final lvl = levelOf(type);
    final avail = type.pool.where((x) => !used.contains(x.id)).toList();
    final due = avail.where((x) => isDue(x.id)).toList();
    // Due reviews come first (spaced repetition), in random order.
    if (due.isNotEmpty) return Task(type, due[rnd.nextInt(due.length)], review: true);
    if (avail.isEmpty) return Task(type, type.pool[rnd.nextInt(type.pool.length)]);
    double weight(Item x) {
      final d = (x.lvl - lvl).abs();
      final level = d == 0 ? 1.0 : (d == 1 ? .3 : .04);
      final c = srs[x.id];
      // New items are preferred; items scheduled for later are held back.
      final status = c == null ? 1.4 : (c.due.compareTo(today) > 0 ? .35 : 1.0);
      final fresh = 1 - .97 * _recency(x.id);
      return level * status * fresh * fresh;
    }

    return Task(type, _draw(avail, weight));
  }

  Task readSelect(Set<String> used, {List<Word>? force}) {
    final lvl = levelOf(TaskType.rs);
    final dueW = kWords.where((w) => isDue(w.id) && !used.contains(w.id)).toList()..shuffle(rnd);
    final picked = (force ?? dueW).take(6).toList();
    final names = picked.map((w) => w.w).toSet();
    List<Word> near(bool real) {
      final l = kWords.where((w) => w.real == real && (w.lvl - lvl).abs() <= 1 && !names.contains(w.w) && !used.contains(w.id)).toList()..shuffle(rnd);
      // Closer level first, and words shown recently go to the back.
      double key(Word w) => (w.lvl - lvl).abs() * .8 + _recency(w.id) * 2 + rnd.nextDouble() * .9;
      final k = {for (final w in l) w: key(w)};
      l.sort((a, b) => k[a]!.compareTo(k[b]!));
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
    return Task(
      TaskType.rs,
      Item(id: 'rs', lvl: lvl),
      words: list,
      review: dueW.isNotEmpty,
    );
  }

  /// A random sequence of [n] task types that keeps the warm-up → core →
  /// production flow, uses a type at most twice and never twice in a row.
  List<TaskType> mix(int n) {
    final counts = <TaskType, int>{};
    List<TaskType> band(List<TaskType> from, int k) {
      final out = <TaskType>[];
      for (var i = 0; i < k; i++) {
        final ok = from.where((t) => (counts[t] ?? 0) < 2 && (out.isEmpty || out.last != t)).toList();
        if (ok.isEmpty) break;
        // Prefer types not used yet in this session.
        final t = _draw(ok, (t) => counts.containsKey(t) ? .25 : 1.0);
        counts[t] = (counts[t] ?? 0) + 1;
        out.add(t);
      }
      return out;
    }

    final make = n <= 6 ? 1 : 2;
    const core = 2;
    var seq = <TaskType>[];
    for (var attempt = 0; attempt < 60; attempt++) {
      counts.clear();
      seq = [...band(_warm, n - core - make), ...band(_core, core), ...band(_make, make)];
      if (_flows(seq)) break;
    }
    return seq;
  }

  static bool _flows(List<TaskType> seq) {
    for (var i = 1; i < seq.length; i++) {
      if (seq[i] == seq[i - 1]) return false;
    }
    return true;
  }

  /// Number of questions in a single-format practice session.
  static int skillLength(TaskType t) => switch (t) {
    TaskType.rw || TaskType.sp || TaskType.ir => 2,
    TaskType.rc => 3,
    _ => 5,
  };

  /// The format to suggest next: one not tried yet, otherwise the weakest.
  TaskType get suggested {
    final fresh = TaskType.values.where((t) => (hist[t] ?? const []).isEmpty).toList();
    if (fresh.isNotEmpty) return fresh.first;
    return TaskType.values.reduce((a, b) => mastery(b) < mastery(a) ? b : a);
  }

  /// Spaced-repetition cards that have reached a long interval.
  int get settled => srs.values.where((c) => c.box >= 3).length;

  List<Task> build(String kind, [TaskType? only]) {
    final out = _build(kind, only);
    _remember([
      for (final t in out) ...(t.type == TaskType.rs ? t.words.map((w) => w.id) : [t.item.id]),
    ]);
    _persist();
    return out;
  }

  List<Task> _build(String kind, TaskType? only) {
    final used = <String>{};
    final out = <Task>[];
    if (kind == 'skill' && only != null) {
      final n = skillLength(only);
      for (var i = 0; i < n; i++) {
        final t = pick(only, used);
        used.add(t.item.id);
        out.add(t);
      }
      return out;
    }
    final due = dueIds..shuffle(rnd);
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
    final dueTypes = <TaskType>{
      for (final k in due)
        if (k.startsWith('w-')) TaskType.rs else ...TaskType.values.where((t) => t.pool.any((x) => x.id == k)),
    }.take(3).toList();
    // Due types take the place of a random pick so reviews still happen
    // without breaking the flow. Redraw until no type appears twice in a row.
    var types = <TaskType>[];
    for (var attempt = 0; attempt < 60; attempt++) {
      types = mix(n);
      for (final t in dueTypes) {
        if (types.contains(t)) continue;
        final j = types.lastIndexWhere((x) => !dueTypes.contains(x) && types.where((y) => y == x).length > 1);
        final k = j >= 0 ? j : types.lastIndexWhere((x) => !dueTypes.contains(x) && !_make.contains(x));
        if (k >= 0) types[k] = t;
      }
      if (_flows(types)) break;
    }
    for (final t in types) {
      final task = pick(t, used);
      used.add(task.item.id);
      out.add(task);
    }
    return out;
  }

  /// Keep the XP of the answers given so far when a session is left early.
  /// The perfect bonus, the streak and the session count still need a finished session.
  void keepXp(int xpGained) {
    if (xpGained <= 0) return;
    _addXp(xpGained);
    save();
  }

  void _addXp(int gained) {
    final t = today;
    xp += gained;
    days[t] = (days[t] ?? 0) + gained;
    if (days.length > 120) {
      final ks = days.keys.toList()..sort();
      days.remove(ks.first);
    }
  }

  /// Apply the end of a session: XP, daily log, streak.
  SessionSummary finishSession({required int xpGained, required int good, required int total, required int maxCombo, required Duration took}) {
    final t = today;
    final before = days[t] ?? 0;
    final perfect = total > 0 && good == total;
    final gained = xpGained + (perfect ? 10 : 0);
    _addXp(gained);
    final up = bumpStreak();
    sessions++;
    save();
    return SessionSummary(
      xp: gained,
      good: good,
      total: total,
      maxCombo: maxCombo,
      minutes: max(1, took.inSeconds ~/ 60),
      streakIncreased: up,
      goalReached: before < goal && days[t]! >= goal,
      perfect: perfect,
    );
  }
}

/// XP for one answer.
int xpFor(double score, int lvl, int combo) => (4 + 12 * score * (.8 + lvl * .15)).round() + (combo >= 3 ? 3 : 0);
