// Renders screen previews to /tmp/kumo_preview for visual review. Not a golden test.
@Tags(['preview'])
library;

import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/core/state.dart';
import 'package:kumo/data/content.dart';
import 'package:kumo/main.dart';
import 'package:kumo/services/platform.dart';
import 'package:kumo/ui/home.dart';
import 'package:kumo/ui/nav.dart';
import 'package:kumo/ui/session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFonts() async {
  final l = FontLoader('MPLUSRounded1c');
  for (final w in [500, 700, 800]) {
    l.addFont(rootBundle.load('assets/fonts/MPLUSRounded1c-$w.ttf'));
  }
  await l.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/claude/sdk/flutter';
  final m = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync())));
  await m.load();
}

final _root = GlobalKey();
Widget app(AppState s) => RepaintBoundary(key: _root, child: KumoApp(state: s));

Future<void> shot(WidgetTester tester, String name) async {
  final b = _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final img = await tester.runAsync(() => b.toImage(pixelRatio: 1.5));
  final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  Directory('/tmp/kumo_preview').createSync(recursive: true);
  File('/tmp/kumo_preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<void> frames(WidgetTester t, [int n = 60]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 20));
  }
}

Future<AppState> veteran() async {
  final now = DateTime.now();
  final s = AppState(clock: () => now, random: Random(3));
  await s.load();
  s.onboarded = true;
  for (var d = 9; d >= 1; d--) {
    final k = addDays(s.today, -d);
    s.days[k] = d == 4 ? 0 : 40 + d * 7;
  }
  s.streak = 3;
  s.best = 6;
  s.last = addDays(s.today, -1);
  s.freeze = 1;
  s.sessions = 12;
  s.xp = 640;
  s.days[s.today] = 30;
  for (final t in TaskType.values) {
    for (var i = 0; i < 4; i++) {
      s.record(Task(t, t == TaskType.rs ? TaskType.rc.pool.first : t.pool[i % t.pool.length]), .55 + (t.index % 4) * .1);
    }
  }
  return s;
}

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2424);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Preview renders are opt-in: KUMO_PREVIEW=1 flutter test test/preview
final _skip = Platform.environment['KUMO_PREVIEW'] != '1';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Sfx.enabled = false;
  });

  testWidgets(skip: _skip, 'home', (tester) async {
    await loadFonts();
    phone(tester);
    final s = await veteran();
    await tester.pumpWidget(app(s));
    await frames(tester);
    await shot(tester, 'home');
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await frames(tester, 30);
    await shot(tester, 'home_scrolled');
  });

  testWidgets(skip: _skip, 'home dark', (tester) async {
    await loadFonts();
    phone(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final s = await veteran();
    await tester.pumpWidget(app(s));
    await frames(tester);
    await shot(tester, 'home_dark');
  });

  // Reviews due: the review card shows up between the hero and the week strip.
  testWidgets(skip: _skip, 'home with reviews', (tester) async {
    await loadFonts();
    phone(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final s = await veteran();
    for (final c in s.srs.values) {
      c.due = s.today;
    }
    expect(s.dueIds, isNotEmpty);
    await tester.pumpWidget(app(s));
    await frames(tester);
    await shot(tester, 'home_reviews');
  });

  // Every tab of the bottom bar, top and scrolled, for a veteran and a new learner, light and dark.
  for (final dark in [false, true]) {
    for (final fresh in [false, true]) {
      testWidgets(skip: _skip, 'tabs ${dark ? 'dark' : 'light'} ${fresh ? 'new' : 'veteran'}', (tester) async {
        await loadFonts();
        phone(tester);
        if (dark) {
          tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
          addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        }
        final AppState s;
        if (fresh) {
          s = AppState();
          await s.load();
          s.onboarded = true;
        } else {
          s = await veteran();
          // A few reviews due today so the review tab and badge have content.
          for (final c in s.srs.values.take(5)) {
            c.due = s.today;
          }
        }
        await tester.pumpWidget(app(s));
        await frames(tester);
        final tag = '${dark ? 'd' : 'l'}_${fresh ? 'new' : 'vet'}';
        await shot(tester, 'tab_home_$tag');
        for (final (label, name) in [('練習', 'practice'), ('復習', 'review'), ('記録', 'stats'), ('設定', 'settings')]) {
          await tester.tap(find.descendant(of: find.byType(KumoNavBar), matching: find.text(label)));
          await frames(tester, 70);
          await shot(tester, 'tab_${name}_$tag');
          final list = find.byType(Scrollable).hitTestable().first;
          for (var i = 1; i <= 3; i++) {
            await tester.drag(list, const Offset(0, -600));
            await frames(tester, 40);
            await shot(tester, 'tab_${name}_${tag}_$i');
          }
        }
      });
    }
  }

  testWidgets(skip: _skip, 'streak sheet', (tester) async {
    await loadFonts();
    phone(tester);
    final s = await veteran();
    await tester.pumpWidget(app(s));
    await frames(tester, 10);
    showStreak(tester.element(find.byType(HomeScreen)), s);
    await frames(tester);
    await shot(tester, 'streak');
  });

  testWidgets(skip: _skip, 'onboarding', (tester) async {
    await loadFonts();
    phone(tester);
    final s = AppState();
    await s.load();
    await tester.pumpWidget(app(s));
    await frames(tester);
    await shot(tester, 'onboard_0');
    await tester.tap(find.text('よろしくね！'));
    await frames(tester, 40);
    await tester.tap(find.text('次へ'));
    await frames(tester, 40);
    await shot(tester, 'onboard_2');
  });

  for (final type in [TaskType.lt, TaskType.rs, TaskType.fb, TaskType.sp]) {
    testWidgets(skip: _skip, 'session ${type.name}', (tester) async {
      await loadFonts();
      phone(tester);
      final s = await veteran();
      await tester.pumpWidget(app(s));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute(builder: (_) => SessionScreen(state: s, tasks: s.build('skill', type))));
      await frames(tester);
      await shot(tester, 'session_${type.name}');
      if (type == TaskType.rs) {
        final chips = find.byType(FilterChip);
        if (chips.evaluate().isNotEmpty) await tester.tap(chips.first);
        await tester.pump();
        await tester.tap(find.text('チェック'));
        await frames(tester, 50);
        await shot(tester, 'feedback');
      }
      nav.popUntil((r) => r.isFirst);
      await frames(tester, 5);
    });
  }

  for (final type in [TaskType.lt, TaskType.fb, TaskType.ir, TaskType.rw, TaskType.rs]) {
    testWidgets(skip: _skip, 'review ${type.name}', (tester) async {
      await loadFonts();
      phone(tester);
      final s = await veteran();
      await tester.pumpWidget(app(s));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      final task = switch (type) {
        TaskType.lt => Task(type, kListenType.first),
        TaskType.fb => Task(type, kFillBlanks.first),
        TaskType.ir => Task(type, kInteractive.first),
        TaskType.rw => Task(type, kReadWrite.first),
        _ => s.build('skill', type).first,
      };
      nav.push(MaterialPageRoute(builder: (_) => SessionScreen(state: s, tasks: [task])));
      await frames(tester);
      final fields = find.byType(TextField);
      switch (type) {
        case TaskType.lt:
          await tester.enterText(fields.first, 'The library open at nine in morning');
        case TaskType.fb:
          await tester.enterText(fields.at(0), 'embr');
          await tester.enterText(fields.at(1), 'cok');
        case TaskType.ir:
          for (final o in ['Every day', 'Embarrassed', 'Climbing is dangerous']) {
            await tester.ensureVisible(find.text(o));
            await tester.tap(find.text(o));
            await tester.pump();
          }
        case TaskType.rw:
          await tester.enterText(fields.first, 'i like the park. it is good and the trees are good and the air is good');
        default:
          final chips = find.byType(FilterChip);
          if (chips.evaluate().isNotEmpty) await tester.tap(chips.first);
      }
      await tester.pump();
      await tester.tap(find.text('チェック'));
      await frames(tester, 50);
      await shot(tester, 'review_${type.name}');
      if (type == TaskType.rs || type == TaskType.fb) {
        await tester.tap(find.byKey(const ValueKey('peek')));
        await frames(tester, 20);
        await shot(tester, 'review_${type.name}_peek');
        await tester.ensureVisible(find.byKey(const ValueKey('word-list')));
        await frames(tester, 20);
        await shot(tester, 'review_${type.name}_peek_list');
      }
      nav.popUntil((r) => r.isFirst);
      await frames(tester, 5);
    });
  }

  testWidgets(skip: _skip, 'result', (tester) async {
    await loadFonts();
    phone(tester);
    final s = await veteran();
    s.streak = 4;
    await tester.pumpWidget(app(s));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute(
      builder: (_) => ResultScreen(
        state: s,
        summary: const SessionSummary(xp: 86, good: 7, total: 8, maxCombo: 5, minutes: 9, streakIncreased: true, goalReached: true, perfect: false),
      ),
    ));
    await frames(tester, 110);
    await shot(tester, 'result');
    nav.pop();
    await frames(tester, 5);
  });
}
