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
}
