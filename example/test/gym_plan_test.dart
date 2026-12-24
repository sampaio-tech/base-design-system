import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_plan_controls_widget.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/report_copy.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/gym/training_sets_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

void main() {
  final platform = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final brightness in Brightness.values) {
    testWidgets(
      'Plan opens once and retains the first completed set in ${brightness.name}',
      (tester) async {
        configureGym(tester);
        await tester.pumpWidget(
          ExampleApplicationWidget(
            gymStart: const GymHome().position,
            initialBrightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('3 exercises · 9 sets'), findsOneWidget);
        final start = find.text('Start workout');
        final style = tester.widget<Text>(start).style!;
        expect(style.fontFamily, 'RecipeAction');
        expect(style.fontWeight, FontWeight.w800);
        expect(style.fontSize, 18);
        await pressGym(tester, start);
        expect(find.text('60 kg'), findsOneWidget);
        expect(find.text('40 kg'), findsOneWidget);
        expect(find.text('20 kg'), findsOneWidget);
        expect(find.text('3 × 8'), findsOneWidget);
        final begin = tester.widget<GymStartWidget>(
          find.byType(GymStartWidget),
        );
        begin.onStart();
        begin.onStart();
        await tester.pumpAndSettle();
        expect(find.byType(GymSetsWidget), findsOneWidget);
        final finish = tester
            .widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget))
            .onPressed!;
        finish();
        finish();
        await tester.pumpAndSettle();
        expect(find.byType(GymTimerWidget), findsOneWidget);
        await pressGym(tester, find.text('Resume exercise'));
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.text('Bench press'));
        final sets = tester
            .widget<GymSetsWidget>(find.byType(GymSetsWidget))
            .sets;
        expect(sets.where((item) => item.done), hasLength(1));
        expect(sets.first, (weight: 60, repetitions: 8, done: true));
      },
      variant: platform,
    );
  }

  testWidgets(
    'Each muscle group announces its level and opens the matching detail',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymHome().position),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('View muscle fatigue'));
      expect(
        find.text('Example of fatigue after Monday’s workout.'),
        findsOneWidget,
      );
      expect(
        find.text('Illustrative levels, no fatigue calculation.'),
        findsOneWidget,
      );
      expect(
        const PortugueseReportCopy().estimate,
        'Exemplo de fadiga após o treino de segunda-feira.',
      );
      expect(
        const PortugueseReportCopy().estimateNote,
        'Níveis ilustrativos, sem cálculo de fadiga.',
      );

      for (final (group, level, title) in const [
        ('Chest and biceps', 'High', 'Chest'),
        ('Back and shoulders', 'Moderate', 'Back'),
        ('Legs and abs', 'Low', 'Legs'),
      ]) {
        final row = find.bySemanticsLabel(group);
        await tester.ensureVisible(find.text(group));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(row),
          isSemantics(isButton: true, hasTapAction: true),
        );
        expect(tester.getSemantics(row).value, level);
        await pressGym(tester, find.text(group));
        expect(find.text(title), findsWidgets);
        await pressGym(tester, find.byType(BackButton));
      }
      await pressGym(tester, find.text('Plan'));
      expect(find.text('My plan'), findsOneWidget);
    },
    variant: platform,
  );

  testWidgets(
    'Compact plan keeps the dock and day action outside scrolling content',
    (tester) async {
      configureGym(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymHome().position),
      );
      await tester.pumpAndSettle();
      final dock = find.byType(TrainingTabsWidget);
      final bounds = tester.getRect(dock);
      await tester.ensureVisible(find.text('View muscle fatigue'));
      await tester.pumpAndSettle();
      expect(tester.getRect(dock), bounds);
      expect(find.text('View muscle fatigue').hitTestable(), findsOneWidget);
      await pressGym(tester, find.text('Monday · Upper body'));
      final header = find.byType(GymPlanHeaderWidget);
      final footer = find.byType(GymStartWidget);
      final top = tester.getRect(header);
      final bottom = tester.getRect(footer);
      await tester.ensureVisible(find.text('Replace exercise'));
      await tester.pumpAndSettle();
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(find.text('Replace exercise').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: platform,
  );
}
