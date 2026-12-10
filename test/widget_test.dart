import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/core/state.dart';
import 'package:kumo/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home screen renders for a returning learner', (tester) async {
    SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2220); // 360x740 phone
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.onboarded = true;
    await tester.pumpWidget(KumoApp(state: state));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Kumo'), findsWidgets);
    expect(find.text('はじめる'), findsOneWidget);
    expect(find.text('練習スコアの目安'), findsOneWidget);
  });

  testWidgets('first launch shows onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2220); // 360x740 phone
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    await tester.pumpWidget(KumoApp(state: state));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ようこそ！3つだけ決めよう'), findsOneWidget);
  });
}
