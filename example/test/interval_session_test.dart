import 'dart:ui' as ui show FontFeature;
import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_history_widget.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:base_design_system_example/interval/interval_session_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'interval_flow_test.dart' show launchTimer;

IntervalRun currentRun(WidgetTester tester) =>
    tester.widget<ClockFaceWidget>(find.byType(ClockFaceWidget)).run;

WeekStats currentHistory(WidgetTester tester) => tester
    .widget<IntervalHistoryWidget>(find.byType(IntervalHistoryWidget))
    .stats;

void main() {
  test('Tabata counts the final recovery before cooling down', () {
    final run = IntervalRun(const Routine('Tabata'));
    expect(run.sequence, hasLength(34));
    expect(run.advance(259).current.cycle, 1);
    for (final (time, phase, round, left) in const [
      (260, Effort(), 1, 20),
      (489, Effort(), 8, 1),
      (490, Recovery(), 8, 10),
      (499, Recovery(), 8, 1),
      (500, Cooldown(), 8, 20),
      (519, Cooldown(), 8, 1),
    ]) {
      final atBoundary = run.advance(time - 1).advance(1);
      expect(atBoundary.current.phase, phase);
      expect(atBoundary.current.round, round);
      expect(atBoundary.current.cycle, 2);
      expect(atBoundary.left, left);
      expect(atBoundary.finished, isFalse);
    }
    final finished = run.advance(519).advance(1);
    expect(finished.finished, isTrue);
    expect(finished.advance(12).elapsed, 520);
  });

  testWidgets('A delayed tick crosses each boundary exactly once', (
    tester,
  ) async {
    await launchTimer(tester, const TimerReady());
    await tester.tap(find.text('Start workout'));
    await tester.pump();
    for (final time in [20, 40, 260, 490, 500]) {
      final seconds = time - currentRun(tester).elapsed;
      await tester.pump(Duration(seconds: seconds));
      expect(currentRun(tester).elapsed, time);
      expect(currentRun(tester).current.start, time);
      await tester.pump();
      expect(currentRun(tester).elapsed, time);
    }
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('Workout complete'), findsOneWidget);
    expect(find.text('BPM not measured'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('132'), findsNothing);
    expect(find.text('05:20'), findsOneWidget);
    expect(find.text('02:40'), findsOneWidget);
    expect(find.text('00:40'), findsOneWidget);
  });

  testWidgets(
    'Only the completed session can save once, even on the same day',
    (tester) async {
      final timestamp = DateTime(2027, 8, 18, 14, 32);
      await launchTimer(tester, const TimerReady(), clock: () => timestamp);
      await pressGym(tester, find.text('Start workout'));
      await tester.pump(const Duration(seconds: 520));
      await tester.pumpAndSettle();
      final action = find.byType(IntervalActionWidget);
      final firstSave = tester.widget<IntervalActionWidget>(action).onPressed;
      firstSave();
      firstSave();
      await tester.pumpAndSettle();
      expect(currentHistory(tester).items, hasLength(1));
      await pressGym(tester, find.text('Workouts'));
      await pressGym(tester, find.text('Tabata'));
      await pressGym(tester, find.text('Start workout'));
      await tester.pump(const Duration(seconds: 520));
      await tester.pumpAndSettle();
      firstSave();
      await tester.pump();
      expect(find.text('Save to history'), findsOneWidget);
      await pressGym(tester, find.text('Save to history'));
      final stats = currentHistory(tester);
      expect(stats.items, hasLength(2));
      expect(stats.total, 2 * 520);
      expect(stats.items.every((item) => item.date == timestamp), isTrue);
      expect(stats.items.first.routine.name, 'Tabata');
      expect(stats.items[1].routine.name, 'Tabata');
      await pressGym(tester, find.text('Tabata').first);
      expect(find.text('Save to history'), findsNothing);
      expect(tester.widget<IntervalActionWidget>(action).editing, isTrue);
      await pressGym(tester, find.text('Edit'));
      await tester.enterText(find.byType(TextFormField), 'Morning');
      await tester.pump();
      await pressGym(
        tester,
        find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(FilledButton),
        ),
      );
      expect(currentHistory(tester).items, hasLength(2));
      expect(currentHistory(tester).items.first.routine.name, 'Morning');
      expect(currentHistory(tester).items.first.date, timestamp);
      expect(currentHistory(tester).items.first.routine.sport, 0);
      expect(currentHistory(tester).items[1].routine.name, 'Tabata');
    },
  );

  testWidgets('Returning to the routine preserves paused progress and skip', (
    tester,
  ) async {
    await launchTimer(tester, const TimerReady());
    await pressGym(tester, find.text('Start workout'));
    await tester.pump(const Duration(seconds: 24));
    await pressGym(tester, find.byTooltip('Pause'));
    final frozen = currentRun(tester).elapsed;
    await pressGym(tester, find.byType(CloseButton));
    await tester.pump(const Duration(seconds: 90));
    await pressGym(tester, find.text('Start workout'));
    expect(currentRun(tester).paused, isTrue);
    expect(currentRun(tester).elapsed, frozen);
    await pressGym(tester, find.byTooltip('Next'));
    expect(currentRun(tester).elapsed, 40);
    await pressGym(tester, find.byTooltip('Preferences'));
    await tester.tapAt(const Offset(15, 80));
    await tester.pumpAndSettle();
    expect(find.byType(BaseAdaptiveSheetWidget), findsNothing);
    await tester.pump(const Duration(seconds: 30));
    expect(currentRun(tester).elapsed, 40);
    expect(currentRun(tester).paused, isTrue);
    await pressGym(tester, find.byTooltip('Resume'));
    await tester.pump(const Duration(seconds: 10));
    expect(currentRun(tester).current.phase, isA<Effort>());
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final brightness in Brightness.values) {
    testWidgets('Phase styles and reduced motion in ${brightness.name}', (
      tester,
    ) async {
      configureGym(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        ExampleApplicationWidget(
          initialBrightness: brightness,
          intervalStart: const TimerWork(),
        ),
      );
      await tester.pumpAndSettle();
      final style = tester.widget<Text>(find.text('00:12')).style!;
      expect(style.fontWeight, FontWeight.w800);
      expect(
        style.fontFeatures,
        contains(const ui.FontFeature.tabularFigures()),
      );
      final face = find.byType(ClockFaceWidget);
      final surface = find.descendant(
        of: face,
        matching: find.byType(AnimatedContainer),
      );
      final panel = tester.widget<AnimatedContainer>(surface.first);
      expect(panel.duration, Duration.zero);
      expect(
        (panel.decoration! as BoxDecoration).color,
        const Color(0xff58f1b2),
      );
      await pressGym(tester, find.byTooltip('Pause'));
      expect(find.text('Paused'), findsOneWidget);
      expect(
        tester.getSize(find.byTooltip('Resume')).height,
        greaterThanOrEqualTo(48),
      );
      final paused = tester.widget<AnimatedContainer>(surface.first);
      expect(
        (paused.decoration! as BoxDecoration).color,
        const Color(0xffffda62),
      );
      await pressGym(tester, find.byTooltip('Next'));
      await pressGym(tester, find.byTooltip('Resume'));
      final recovery = tester.widget<AnimatedContainer>(surface.first);
      expect(
        (recovery.decoration! as BoxDecoration).color,
        const Color(0xffbeacff),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
