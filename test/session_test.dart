import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/engine.dart';
import 'package:kumo/core/state.dart';
import 'package:kumo/main.dart';
import 'package:kumo/ui/session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final type in TaskType.values) {
    testWidgets('session screen renders a ${type.name} task', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2220); // 360x740 phone
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState(random: Random(2));
      await state.load();
      state.onboarded = true;
      await tester.pumpWidget(KumoApp(state: state));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute(builder: (_) => SessionScreen(state: state, tasks: state.build('skill', type))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(type.en), findsWidgets);
      expect(tester.takeException(), isNull);
      // Leave the screen so the countdown timer is disposed.
      nav.pop();
      await tester.pump(const Duration(milliseconds: 500));
    });
  }

  testWidgets('skipping every task records nothing and leaves the session', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(random: Random(2));
    await state.load();
    state.onboarded = true;
    final tasks = state.build('skill', TaskType.sp).take(2).toList();
    await tester.pumpWidget(KumoApp(state: state));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute(builder: (_) => SessionScreen(state: state, tasks: tasks)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (var k = 0; k < tasks.length; k++) {
      expect(find.byType(SessionScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('skip')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.byType(SessionScreen), findsNothing);
    expect(find.byType(ResultScreen), findsNothing);
    expect(state.hist[TaskType.sp] ?? [], isEmpty);
    expect(state.srs.containsKey(tasks.first.item.id), isFalse);
    expect(state.sessions, 0);
    expect(state.streak, 0);
    await tester.pump(const Duration(seconds: 5));
  });
}
