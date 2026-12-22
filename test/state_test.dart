import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/core/state.dart';
import 'package:kumo/data/content.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  AppState make() => AppState(clock: () => now, random: Random(1));

  setUp(() {
    now = DateTime(2026, 12, 10, 21);
    SharedPreferences.setMockInitialValues({});
  });

  test('day math works across month and year ends', () {
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(daysBetween('2026-02-27', '2026-03-01'), 2);
    expect(dayKey(DateTime(2026, 3, 9, 23, 59)), '2026-03-09');
  });

  group('streak', () {
    test('increments on consecutive days and resets after a gap', () {
      final s = make();
      expect(s.bumpStreak(), isTrue);
      expect(s.streak, 1);
      expect(s.bumpStreak(), isFalse, reason: 'second session on the same day');
      now = now.add(const Duration(days: 1));
      s.bumpStreak();
      expect(s.streak, 2);
      now = now.add(const Duration(days: 3));
      expect(s.currentStreak, 0);
      s.bumpStreak();
      expect(s.streak, 1);
      expect(s.best, 2);
    });

    test('a freeze is earned every 7 days and covers one missed day', () {
      final s = make();
      for (var i = 0; i < 7; i++) {
        s.bumpStreak();
        now = now.add(const Duration(days: 1));
      }
      expect(s.freeze, 1);
      now = now.add(const Duration(days: 1)); // skipped one day
      expect(s.currentStreak, 7);
      s.bumpStreak();
      expect(s.streak, 8);
      expect(s.freeze, 0);
      expect(s.frozen, hasLength(1));
    });
  });

  group('spaced repetition', () {
    test('boxes follow the interval ladder and a miss resets', () {
      final s = make();
      s.srsUpdate('x', true);
      expect(s.srs['x']!.due, addDays(s.today, kIntervals[1]));
      s.srsUpdate('x', true);
      expect(s.srs['x']!.due, addDays(s.today, kIntervals[2]));
      s.srsUpdate('x', false);
      expect(s.srs['x']!.box, 0);
      expect(s.srs['x']!.due, addDays(s.today, 1));
      expect(s.isDue('x'), isFalse);
      now = now.add(const Duration(days: 1));
      expect(s.dueIds, ['x']);
    });

    test('retries do not move the schedule or the difficulty', () {
      final s = make();
      final task = Task(TaskType.fb, kFillBlanks.first);
      s.record(task.asRetry(), 1);
      expect(s.srs, isEmpty);
      expect(s.rate[TaskType.fb], isNull);
      s.record(task, 1);
      expect(s.rate[TaskType.fb], closeTo(1.78, 1e-9));
    });
  });

  test('difficulty rating is clamped and drives the level', () {
    final s = make();
    final task = Task(TaskType.lt, kListenType.first);
    for (var i = 0; i < 20; i++) {
      s.record(task, 1);
    }
    expect(s.rate[TaskType.lt], 3.4);
    expect(s.levelOf(TaskType.lt), 3);
    for (var i = 0; i < 20; i++) {
      s.record(task, 0);
    }
    expect(s.rate[TaskType.lt], 1.0);
    expect(s.levelOf(TaskType.lt), 1);
  });

  test('estimate needs data from at least two subscores and stays in range', () {
    final s = make();
    expect(s.estimate().$1, isNull);
    for (final t in TaskType.values) {
      for (var i = 0; i < 4; i++) {
        s.record(Task(t, t == TaskType.rs ? kReadComplete.first : t.pool.first), .9);
      }
    }
    final (all, sub) = s.estimate();
    expect(all, isNotNull);
    expect(all! % 5, 0);
    for (final v in sub) {
      expect(v, inInclusiveRange(10, 160));
    }
  });

  group('session building', () {
    test('a first daily lesson has 6 interleaved tasks without repeats', () {
      final s = make();
      final tasks = s.build('daily');
      expect(tasks, hasLength(6));
      final ids = tasks.where((t) => t.type != TaskType.rs).map((t) => t.item.id).toList();
      expect(ids.toSet().length, ids.length);
      for (var i = 1; i < tasks.length; i++) {
        expect(tasks[i].type == tasks[i - 1].type, isFalse, reason: 'same type twice in a row');
      }
    });

    test('read and select shows 16 distinct words with due words included', () {
      final s = make();
      final dueWord = kWords.firstWhere((w) => w.real);
      s.srsUpdate(dueWord.id, false);
      now = now.add(const Duration(days: 1));
      final t = s.readSelect({});
      expect(t.words, hasLength(16));
      expect(t.words.map((w) => w.w).toSet(), hasLength(16));
      expect(t.words.map((w) => w.id), contains(dueWord.id));
      expect(t.review, isTrue);
    });

    test('review lessons contain only due items', () {
      final s = make();
      final item = kInteractive.first;
      s.srsUpdate(item.id, false);
      expect(s.build('review'), isEmpty);
      now = now.add(const Duration(days: 1));
      final r = s.build('review');
      expect(r.map((t) => t.item.id), [item.id]);
      expect(r.single.type, TaskType.ir);
    });

    test('read and select only schedules words judged wrong or already due', () {
      final s = make();
      final due = kWords.firstWhere((w) => w.real);
      final later = kWords.where((w) => w.real).elementAt(1);
      final fresh = kWords.where((w) => !w.real).first;
      final missed = kWords.where((w) => !w.real).elementAt(1);
      s.srsUpdate(due.id, false);
      s.srsUpdate(later.id, true);
      now = now.add(const Duration(days: 1));
      final laterDue = s.srs[later.id]!.due;
      s.recordWords([(due.w, true), (later.w, true), (fresh.w, true), (missed.w, false)]);
      expect(s.srs[due.id]!.box, 1, reason: 'a due word moves on when answered right');
      expect(s.srs[later.id]!.due, laterDue, reason: 'a word not due yet keeps its date');
      expect(s.srs.containsKey(fresh.id), isFalse, reason: 'a filler judged right is not scheduled');
      expect(s.srs[missed.id]!.box, 0);
    });

    test('a review lesson answered correctly clears due words without adding new ones', () {
      final s = make();
      final words = kWords.take(4).toList();
      for (final w in words) {
        s.srsUpdate(w.id, false);
      }
      now = now.add(const Duration(days: 1));
      expect(s.dueIds, hasLength(4));
      final rs = s.build('review').single;
      expect(rs.type, TaskType.rs);
      expect(rs.words, hasLength(16));
      expect(s.missedBefore(rs), isTrue);
      s.recordWords([for (final w in rs.words) (w.w, true)]);
      expect(s.dueIds, isEmpty);
      expect(s.srs, hasLength(4));
    });

    test('only items missed last time count as missed before', () {
      final s = make();
      final miss = kInteractive[0], hit = kInteractive[1];
      s.srsUpdate(miss.id, false);
      s.srsUpdate(hit.id, true);
      now = now.add(const Duration(days: 2));
      final tasks = {for (final t in s.build('review')) t.item.id: t};
      expect(s.missedBefore(tasks[miss.id]!), isTrue);
      expect(s.missedBefore(tasks[hit.id]!), isFalse);
    });

    test('daily lessons keep their shape for many random seeds', () {
      for (var seed = 0; seed < 300; seed++) {
        final s = AppState(clock: () => now, random: Random(seed))..sessions = seed % 3;
        final tasks = s.build('daily');
        expect(tasks, hasLength(s.sessions < 1 ? 6 : 8));
        final ids = tasks.where((t) => t.type != TaskType.rs).map((t) => t.item.id).toList();
        expect(ids.toSet().length, ids.length, reason: 'seed $seed');
        for (var i = 1; i < tasks.length; i++) {
          expect(tasks[i].type == tasks[i - 1].type, isFalse, reason: 'seed $seed: ${tasks.map((t) => t.type.name)}');
        }
        for (final t in TaskType.values) {
          expect(tasks.where((x) => x.type == t).length, lessThanOrEqualTo(2), reason: 'seed $seed');
        }
        // Production tasks close the lesson.
        expect(const {TaskType.wp, TaskType.sp, TaskType.rw}, contains(tasks.last.type));
      }
    });

    test('back-to-back lessons rarely repeat items or words', () {
      final s = AppState(clock: () => now, random: Random(7))..sessions = 3;
      final seen = <String>[];
      final orders = <String>{};
      var repeats = 0;
      for (var i = 0; i < 6; i++) {
        final tasks = s.build('daily');
        orders.add(tasks.map((t) => t.type.name).join(','));
        final ids = [
          for (final t in tasks) ...(t.type == TaskType.rs ? t.words.map((w) => w.id) : [t.item.id]),
        ];
        repeats += ids.where(seen.contains).length;
        seen.addAll(ids);
      }
      expect(orders.length, greaterThan(3), reason: 'task order should change between lessons');
      expect(repeats, lessThan(seen.length ~/ 6), reason: 'recently shown content should be held back');
      expect(s.recent.length, lessThanOrEqualTo(AppState.recentCap));
    });

    test('due reviews still make it into a daily lesson', () {
      final s = make()..sessions = 2;
      final item = kListenType[20];
      s.srsUpdate(item.id, false);
      now = now.add(const Duration(days: 1));
      final tasks = s.build('daily');
      final hit = tasks.where((t) => t.item.id == item.id).toList();
      expect(hit, hasLength(1));
      expect(hit.single.review, isTrue);
    });

    test('recently shown history survives a restart', () async {
      final s = make();
      await s.load();
      s.build('daily');
      await Future<void>.delayed(Duration.zero);
      final again = make();
      await again.load();
      expect(again.recent, isNotEmpty);
      expect(again.recent, s.recent);
    });

    test('skill practice returns the requested type only', () {
      final s = make();
      expect(s.build('skill', TaskType.lt).map((t) => t.type).toSet(), {TaskType.lt});
    });
  });

  test('finishing a session updates XP, goal and persists', () async {
    final s = make();
    await s.load();
    s.goal = 30;
    final sum = s.finishSession(xpGained: 25, good: 3, total: 3, maxCombo: 3, took: const Duration(minutes: 4));
    expect(sum.perfect, isTrue);
    expect(sum.xp, 35);
    expect(sum.goalReached, isTrue);
    expect(sum.streakIncreased, isTrue);
    expect(s.todayXp, 35);
    await Future<void>.delayed(Duration.zero);
    final again = make();
    await again.load();
    expect(again.xp, 35);
    expect(again.streak, 1);
  });

  test('keepXp adds XP from a session left early without touching the streak', () async {
    final s = make();
    await s.load();
    s.keepXp(0);
    expect(s.xp, 0);
    expect(s.days, isEmpty);
    s.keepXp(18);
    expect(s.xp, 18);
    expect(s.todayXp, 18);
    expect(s.streak, 0);
    expect(s.sessions, 0);
    await Future<void>.delayed(Duration.zero);
    final again = make();
    await again.load();
    expect(again.xp, 18);
    expect(again.todayXp, 18);
  });

  test('xpFor rewards harder items and combos', () {
    expect(xpFor(1, 3, 0), greaterThan(xpFor(1, 1, 0)));
    expect(xpFor(1, 2, 3) - xpFor(1, 2, 0), 3);
    expect(xpFor(0, 1, 0), 4);
  });
}
