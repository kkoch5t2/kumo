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

  for (final type in [TaskType.rs, TaskType.fb]) {
    testWidgets('after a ${type.name} answer the sheet folds to show the word list', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState(random: Random(2));
      await state.load();
      state.onboarded = true;
      await tester.pumpWidget(KumoApp(state: state));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute(
          builder: (_) => SessionScreen(state: state, tasks: state.build('skill', type).take(1).toList()),
        ),
      );
      // The check button enables on the next rebuild (the one-second timer tick).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1100));
      if (type == TaskType.fb) await tester.enterText(find.byType(TextField).first, 'x');
      await tester.pump();
      await tester.tap(find.text('チェック'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800)); // sheet slides in
      expect(find.byKey(const ValueKey('word-list')), findsOneWidget);
      expect(find.text('問題を見る'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('peek')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('解説を見る'), findsOneWidget);
      expect(find.text('単語の発音と意味'), findsOneWidget);
      expect(find.text('間違えた'), findsWidgets);
      expect(tester.takeException(), isNull);
      nav.pop();
      await tester.pump(const Duration(milliseconds: 500));
    });
  }
}
