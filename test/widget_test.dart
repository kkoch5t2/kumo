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
    expect(find.text('スコアの目安'), findsOneWidget);
  });

  testWidgets('bottom bar switches tabs and back returns home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.onboarded = true;
    await tester.pumpWidget(KumoApp(state: state));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('記録'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('練習スコアの目安'), findsOneWidget);
    expect(find.text('今日のレッスン'), findsNothing);

    await tester.tap(find.text('練習'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('おすすめ'), findsOneWidget);
    expect(find.text('実在する英単語を選ぶ'), findsWidgets);

    await tester.tap(find.text('復習'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('まだ復習はありません'), findsOneWidget);

    await tester.tap(find.text('設定'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('1日の目標'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('学習記録をリセット'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('学習記録をリセット'), findsOneWidget);

    // Android back from a non-home tab goes to the home tab instead of leaving.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('はじめる'), findsOneWidget);
  });

  testWidgets('review tab shows a badge with the due count', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.onboarded = true;
    for (final id in ['fb1', 'lt1', 'w-plenty']) {
      state.srs[id] = SrsCard(due: state.today);
    }
    await tester.pumpWidget(KumoApp(state: state));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('復習、3件'), findsOneWidget);

    await tester.tap(find.text('復習').last);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('復習をはじめる'), findsOneWidget);
    expect(find.text('復習待ちの問題'), findsOneWidget);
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
    expect(find.text('よろしくね！'), findsOneWidget);
  });
}
