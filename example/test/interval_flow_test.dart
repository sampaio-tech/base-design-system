import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_flow_widget.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launchTimer(
  WidgetTester tester,
  IntervalStage stage, {
  DateTime Function()? clock,
}) async {
  configureGym(tester);
  await tester.pumpWidget(
    ExampleApplicationWidget(intervalStart: stage, intervalClock: clock),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final group in ['interval', 'watch']) {
    testWidgets('open every $group example from gallery and exit', (
      tester,
    ) async {
      configureGym(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(PageStorageKey(group)),
          matching: find.text('All screens'),
        ),
      );
      for (final (index, stage)
          in IntervalStage.order
              .where((item) => item.watch == (group == 'watch'))
              .indexed) {
        await pressGym(tester, find.byKey(ValueKey('$group/screen/$index')));
        expect(
          tester
              .widget<IntervalFlowWidget>(find.byType(IntervalFlowWidget))
              .initial,
          stage,
        );
        await pressGym(tester, find.byTooltip('Flows'));
      }
    });
  }
  testWidgets(
    'fake time crosses phases and controls stop and restart the clock',
    (tester) async {
      await launchTimer(tester, const TimerReady());
      await pressGym(tester, find.text('Start workout'));
      IntervalRun current() =>
          tester.widget<ClockFaceWidget>(find.byType(ClockFaceWidget)).run;
      await tester.pump(const Duration(seconds: 20));
      expect(current().current.phase, isA<Effort>());
      await pressGym(tester, find.byTooltip('Pause'));
      final stopped = current().elapsed;
      await tester.pump(const Duration(seconds: 40));
      expect(current().elapsed, stopped);
      await pressGym(tester, find.byTooltip('Next'));
      expect(current().current.phase, isA<Recovery>());
      await pressGym(tester, find.byTooltip('Previous'));
      expect(current().current.phase, isA<Effort>());
      await pressGym(tester, find.byTooltip('Preferences'));
      await pressGym(tester, find.text('Reset'));
      expect(current().elapsed, 0);
      await tester.pump(const Duration(seconds: 520));
      await tester.pumpAndSettle();
      expect(find.text('Workout complete'), findsOneWidget);
      await pressGym(tester, find.text('Save to history'));
      expect(find.text('1 workout'), findsOneWidget);
      expect(find.text('08:40'), findsNWidgets(2));
      await pressGym(tester, find.text('Samples'));
      expect(find.text('5 workouts'), findsOneWidget);
      expect(find.text('56:20'), findsOneWidget);
    },
  );
  testWidgets('edit a preset and start with the updated effort length', (
    tester,
  ) async {
    await launchTimer(tester, const TimerEditor());
    await pressGym(tester, find.text('Work'));
    await pressGym(tester, find.text('30 s').first);
    await pressGym(tester, find.text('Apply'));
    await pressGym(tester, find.text('Save routine · 11:20'));
    await pressGym(tester, find.text('Start workout'));
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('00:30'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Watch preview pauses, opens controls and resumes', (
    tester,
  ) async {
    await launchTimer(tester, const WatchWork());
    await pressGym(tester, find.text('00:12'));
    expect(find.text('Paused'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    await pressGym(tester, find.text('00:12'));
    await pressGym(tester, find.byIcon(Icons.play_arrow_outlined));
    await tester.pump(const Duration(seconds: 12));
    expect(find.text('Recovery'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('compact enlarged text across all Interval screens', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final stage in IntervalStage.order) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(stage),
          intervalStart: stage,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: stage.runtimeType.toString(),
      );
    }
  });

  testWidgets('changing a saved history label keeps the total intact', (
    tester,
  ) async {
    await launchTimer(tester, const TimerHistory());
    await pressGym(tester, find.text('Swimming'));
    await pressGym(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextFormField), 'Pool');
    await pressGym(tester, find.byType(FilledButton).last);
    expect(find.text('Pool'), findsOneWidget);
    expect(find.text('56:20'), findsOneWidget);
    await tester.longPress(find.text('Pool'));
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Remove'));
    expect(find.text('Pool'), findsNothing);
    expect(find.text('36:20'), findsOneWidget);
  });
  testWidgets('monthly plan and local review do not start a purchase', (
    tester,
  ) async {
    await launchTimer(tester, const TimerCompare());
    await pressGym(tester, find.text('Monthly'));
    await pressGym(tester, find.text('Subscribe monthly'));
    expect(find.text('Review your subscription'), findsOneWidget);
    await pressGym(tester, find.text('Subscribe monthly'));
    expect(find.textContaining('Silent local demo'), findsOneWidget);
  });
}
