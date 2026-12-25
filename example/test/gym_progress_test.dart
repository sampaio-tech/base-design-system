import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_report_widget.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/report_chart_widget.dart';
import 'package:base_design_system_example/gym/training_sets_widget.dart';
import 'package:base_design_system_example/gym/workout_log.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;

WorkoutLog visibleLog(WidgetTester tester) =>
    tester.widget<GymReportWidget>(find.byType(GymReportWidget)).log;

BaseStepActionsWidget workoutAction(WidgetTester tester) =>
    tester.widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget));

Future<void> completeFirst(WidgetTester tester, String name) async {
  await pressGym(tester, find.text(name));
  await pressGym(tester, find.byType(Checkbox).first);
  await pressGym(tester, find.byType(BackButton));
}

void main() {
  const bench = (weight: 60, repetitions: 8, done: true);
  const row = (weight: 40, repetitions: 10, done: true);
  const pending = (weight: 20, repetitions: 10, done: false);
  const first = (week: 1, day: 0);
  const second = (week: 1, day: 1);
  const following = (week: 2, day: 0);
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test(
    'Only completed sets enter a frozen workout, including their row identities',
    () {
      const empty = WorkoutLog();
      expect(empty.save(1), same(empty));
      final input = [pending, bench];
      final draft = empty.write(2, input).write(4, [row, pending]);
      input.clear();
      expect(draft.records, isEmpty);
      final saved = draft.save(7);
      final record = saved.records[first]!;
      expect(record.sets, {
        (exercise: 2, index: 1): bench,
        (exercise: 4, index: 0): row,
      });
      expect(record.volume, 880);
      expect(record.repetitions, 18);
      expect(record.minutes, 7);
      expect(saved.save(12), same(saved));
      expect(saved.write(5, [pending]).saved, isTrue);
      expect(saved.write(5, [pending]).save(14).records[first], same(record));
      final edited = saved.write(2, [bench, pending]);
      expect(edited.saved, isFalse);
      expect(edited.records[first], same(record));
      expect(
        edited.save(9).records[first]!.sets[(exercise: 2, index: 0)],
        bench,
      );
      expect(edited.save(9).records.length, 1);
      expect(() => record.sets.clear(), throwsUnsupportedError);
      expect(() => saved.records.clear(), throwsUnsupportedError);
    },
  );

  test(
    'A draft in another slot cannot reset saved progress or copy completed sets',
    () {
      final a = const WorkoutLog().write(2, [bench]).save(4);
      final b = a.select(second);
      expect(b.saved, isFalse);
      expect(b.read(2).any((item) => item.done), isFalse);
      expect(b.save(1), same(b));
      final draft = b.write(4, [row]);
      expect(draft.total, 16);
      expect(draft.select(first).saved, isTrue);
      final saved = draft.save(6);
      expect(saved.total, 17);
      final next = saved.select(following);
      expect(next.completed, isEmpty);
      final updated = next.write(2, [bench]).save(3);
      expect(updated.total, 18);
      expect(updated.select(first).review(25).minutes, 4);
      expect(updated.records[second]!.volume, 400);
      expect(updated.records[following]!.volume, 480);
      final changed = updated.select(first).write(4, [row]).save(8);
      expect(changed.records.length, 3);
      expect(changed.records[first]!.volume, 880);
      expect(changed.records[following], same(updated.records[following]));
    },
  );

  testWidgets('The direct sample is a review, not a saved session', (
    tester,
  ) async {
    await configurePhone(tester);
    await tester.pumpWidget(
      ExampleApplicationWidget(gymStart: const GymWorkoutSummary().position),
    );
    await tester.pumpAndSettle();
    expect(find.text('3,240 kg'), findsOneWidget);
    expect(find.text('42 min'), findsNWidgets(2));
    expect(find.text('84'), findsOneWidget);
    expect(visibleLog(tester).records, isEmpty);
    await pressGym(tester, find.text('Bent-over row'));
    for (final checkbox in tester.widgetList<Checkbox>(find.byType(Checkbox))) {
      expect(checkbox.value, isTrue);
    }
    await pressGym(tester, find.byType(BackButton));
    expect(visibleLog(tester).records, isEmpty);
  }, variant: ios);

  testWidgets(
    'Finishing a set twice and returning through another exercise keeps the original movement',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymDay().position),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Bench press'));
      for (final index in [0, 1]) {
        await pressGym(tester, find.byType(Checkbox).at(index));
      }
      final finish = workoutAction(tester).onPressed!;
      await tester.tap(find.text('Finish set'));
      finish();
      await tester.pumpAndSettle();
      expect(find.text('1,440 kg'), findsOneWidget);
      expect(visibleLog(tester).completed.length, 3);
      await pressGym(tester, find.text('Bent-over row'));
      expect(
        tester.widget<GymSetsWidget>(find.byType(GymSetsWidget)).exercise,
        4,
      );
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isFalse,
      );
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.byType(BackButton));
      final exercise = tester.widget<GymSetsWidget>(find.byType(GymSetsWidget));
      expect(exercise.exercise, 2);
      expect(exercise.sets, [bench, bench, bench]);
      await pressGym(tester, find.text('Review workout'));
      expect(visibleLog(tester).records, isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'Two exercises update one workout and a new week counts separately',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymHome().position),
      );
      await tester.pumpAndSettle();
      for (final (exercise, volume) in [
        ('Bench press', 480),
        ('Bent-over row', 880),
      ]) {
        await pressGym(tester, find.text('Start workout'));
        await completeFirst(tester, exercise);
        await pressGym(tester, find.text('Review workout'));
        expect(find.text('$volume kg'), findsOneWidget);
        if (volume == 880) {
          expect(visibleLog(tester).records[first]!.volume, 480);
          await pressGym(tester, find.byIcon(Icons.close));
          await pressGym(tester, find.text('Review workout'));
          expect(visibleLog(tester).records[first]!.volume, 480);
        }
        await pressGym(tester, find.text('Save workout'));
        await pressGym(tester, find.text('OK'));
        expect(find.text('16 workouts'), findsOneWidget);
        expect(visibleLog(tester).records[first]!.volume, volume);
        await pressGym(tester, find.text('Plan'));
      }
      await pressGym(tester, find.text('Week 1'));
      await pressGym(tester, find.text('Week 2'));
      await pressGym(tester, find.text('Start workout'));
      expect(find.text('Review workout'), findsNothing);
      await completeFirst(tester, 'Bench press');
      await pressGym(tester, find.text('Review workout'));
      expect(find.text('480 kg'), findsOneWidget);
      await pressGym(tester, find.text('Save workout'));
      await pressGym(tester, find.text('OK'));
      expect(find.text('17 workouts'), findsOneWidget);
      expect(visibleLog(tester).records[first]!.volume, 880);
      expect(visibleLog(tester).records[following]!.volume, 480);
      await pressGym(tester, find.byTooltip('Last 6 weeks'));
      expect(
        find.textContaining('Week 1 · Upper body · 880 kg · 2 sets'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Week 2 · Upper body · 480 kg · 1 set'),
        findsOneWidget,
      );
      await pressGym(tester, find.text('OK'));
      await pressGym(tester, find.text('Plan'));
      await pressGym(tester, find.text('Week 2'));
      await pressGym(tester, find.text('Week 1'));
      await pressGym(tester, find.text('Start workout'));
      await pressGym(tester, find.text('Review workout'));
      expect(find.text('880 kg'), findsOneWidget);
      expect(workoutAction(tester).onPressed, isNull);
    },
    variant: ios,
  );

  testWidgets(
    'Cancelled and completed back gestures never save a review or redirect stale edits',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ExampleApplicationWidget(gymStart: const GymDay().position),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Bench press'));
      final old = tester.widget<GymSetsWidget>(find.byType(GymSetsWidget));
      await pressGym(tester, find.byType(Checkbox).first);
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Review workout'));
      final stale = workoutAction(tester).onPressed!;
      await swipe(tester, 90, key);
      expect(visibleLog(tester).records, isEmpty);
      await swipe(tester, 290, key);
      await pressGym(tester, find.text('Bent-over row'));
      old.onChange([row]);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isFalse,
      );
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Review workout'));
      stale();
      await tester.pumpAndSettle();
      expect(visibleLog(tester).records, isEmpty);
      expect(find.text('480 kg'), findsOneWidget);
      final save = find.text('Save workout');
      final focus = Focus.of(tester.element(save));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('OK'));
      expect(visibleLog(tester).records.length, 1);
    },
    variant: ios,
  );

  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets('Review and progress $language $brightness $scale', (
          tester,
        ) async {
          await configurePhone(tester);
          final compact = scale > 1;
          tester.view.physicalSize = compact
              ? const Size(320, 568)
              : const Size(390, 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: compact);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              gymStart: const GymDay().position,
              initialBrightness: brightness,
              locale: Locale(language),
            ),
          );
          await tester.pumpAndSettle();
          await completeFirst(
            tester,
            portuguese ? 'Supino reto' : 'Bench press',
          );
          final review = find.text(
            portuguese ? 'Revisar treino' : 'Review workout',
          );
          await pressGym(tester, review);
          expect(visibleLog(tester).records, isEmpty);
          expect(find.text('480 kg'), findsOneWidget);
          expect(
            find.text(portuguese ? '1 série · 8 repetições' : '1 set · 8 reps'),
            findsOneWidget,
          );
          final save = find.text(portuguese ? 'Salvar treino' : 'Save workout');
          final control = find.byType(FilledButton);
          final bounds = tester.getRect(control);
          expect(bounds.height, greaterThanOrEqualTo(48));
          expect(
            tester.getSemantics(save),
            isSemantics(isButton: true, hasTapAction: true),
          );
          await tester.ensureVisible(
            find.text(portuguese ? 'Repetições' : 'Repetitions'),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(control), bounds);
          await tester.tap(save);
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          await pressGym(tester, find.text('OK'));
          expect(visibleLog(tester).records.length, 1);
          expect(
            find.text(portuguese ? '16 treinos' : '16 workouts'),
            findsOneWidget,
          );
          final chart = tester.widget<ReportChartWidget>(
            find.byType(ReportChartWidget).first,
          );
          expect(chart.values, [.5, .75, .75, .5, 1.0, .25]);
          expect(
            chart.description,
            contains(portuguese ? '8 · 1 treino' : '8 · 1 workout'),
          );
          expect(tester.takeException(), isNull);
        }, variant: ios);
      }
    }
  }
}
