import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/health/health_week.dart';
import 'package:base_design_system_example/macros/macros_data.dart'
    show Entry, Journal, Lunch;
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show prepareHealth, openHealth, pressHealth;
import 'health_registration_test.dart' show enterPortion, openLunch, sessionOf;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final seed = HealthSession.seed();
  final sunday = DateTime(2025, 6, 8);
  final saturday = DateTime(2025, 6, 7);
  final lunch = Entry(saturday, const Lunch(), HealthSession.foods.first, 85);
  final sample = seed.journal.entries.fold(
    const Journal.empty(),
    (journal, entry) =>
        journal.add(Entry(sunday, entry.meal, entry.food, entry.amount)),
  );

  test('Only saved days affect weekly means and normalized energy shares', () {
    final initial = HealthWeek.from(sample, sunday);
    expect(initial.count, 1);
    expect(initial.total.calories, 570);
    expect(initial.total.grams, [53, 58, 14]);
    expect(initial.average!.calories, 570);
    expect(initial.current.breakfast, 250);
    expect(initial.current.lunch, 320);
    expect(initial.days.first.total, isNull);
    expect(initial.share(0), closeTo(21200 / 570, .000001));
    expect(initial.share(1), closeTo(23200 / 570, .000001));
    expect(initial.share(2), closeTo(12600 / 570, .000001));
    final saved = sample.add(lunch);
    final report = HealthWeek.from(saved, saturday);
    expect(report.current.lunch, 75);
    expect(report.current.total!.grams, [7.5, 6, 1]);
    expect(report.count, 2);
    expect(report.total.calories, 645);
    expect(report.balance, -3355);
    expect(report.total.grams, [60.5, 64, 15]);
    expect(report.average!.calories, 322.5);
    expect(report.average!.grams, [30.25, 32, 7.5]);
    expect(report.share(0), closeTo(24200 / 633, .000001));
    final removed = HealthWeek.from(saved.move(lunch, null), sunday);
    expect(removed.count, 1);
    expect(removed.total.calories, 570);
    expect(removed.average!.calories, 570);
  });

  test(
    'Both endpoints are inclusive even across years and empty weeks have no average',
    () {
      final monday = DateTime(2024, 12, 30);
      final end = DateTime(2025, 1, 5);
      var entries = const Journal.empty();
      for (final day in [
        DateTime(2024, 12, 29),
        monday,
        end,
        DateTime(2025, 1, 6),
      ]) {
        entries = entries.add(Entry(day, const Lunch(), lunch.food, 85));
      }
      final report = HealthWeek.from(entries, DateTime(2025, 1, 1, 23, 59));
      expect(report.days.first.date, monday);
      expect(report.days.last.date, end);
      expect(report.total.calories, 150);
      expect(report.count, 2);
      expect(report.current.total, isNull);
      final empty = HealthWeek.from(entries, DateTime(2025, 1, 13));
      expect(empty.average, isNull);
      expect(empty.balance, isNull);
      expect(empty.share(0), isNull);
      expect(empty.count, 0);
    },
  );

  testWidgets(
    'Saving once today refreshes all reports and deletion restores the diary',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao inicio', '/1');
      await openLunch(tester);
      await enterPortion(tester, '85,0');
      await pressGym(tester, find.text('Revisar alimento'));
      expect(
        HealthWeek.from(sessionOf(tester).journal, seed.day).total.calories,
        570,
      );
      await pressHealth(tester, 'registration-back');
      await pressHealth(tester, 'discard');
      expect(sessionOf(tester).journal.entries.length, 3);
      await openLunch(tester);
      await enterPortion(tester, '85');
      await pressGym(tester, find.text('Revisar alimento'));
      await tester.tap(find.text('Salvar refeição'));
      await tester.tap(find.text('Salvar refeição'));
      await tester.pumpAndSettle();
      expect(sessionOf(tester).total.calories, 645);
      expect(sessionOf(tester).journal.entries.length, 4);
      await pressHealth(tester, 'report');
      await pressHealth(tester, 'report-action');
      expect(find.text('645 kcal/dia'), findsOneWidget);
      expect(find.textContaining('Almoço 395 kcal'), findsOneWidget);
      await pressHealth(tester, 'report-back');
      await pressHealth(tester, 'distribution');
      expect(find.text('60,5 g/dia'), findsOneWidget);
      await pressHealth(tester, 'presentation');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      expect(
        tester
            .widget<HealthReportWidget>(find.byType(HealthReportWidget))
            .vivid,
        isTrue,
      );
      expect(find.text('64 g/dia'), findsOneWidget);
      final emptyIndex = seed.day.weekday == 1 ? 1 : 0;
      await pressHealth(tester, 'chart/0/$emptyIndex');
      expect(find.textContaining('Sem registros'), findsOneWidget);
      expect(sessionOf(tester).total.calories, 0);
      await pressHealth(tester, 'chart/1/${seed.day.weekday - 1}');
      expect(sessionOf(tester).total.calories, 645);
      await pressHealth(tester, 'report-back');
      await pressHealth(tester, 'report-back');
      expect(find.text('Semana selecionada'), findsOneWidget);
      expect(find.text('Últimos 7 dias'), findsNothing);
      await pressHealth(tester, 'meal/1');
      await pressHealth(tester, 'remove/1');
      await pressHealth(tester, 'save');
      await pressGym(tester, find.text('Relatório alimentar'));
      await pressHealth(tester, 'report-action');
      expect(find.text('570 kcal/dia'), findsOneWidget);
      expect(sessionOf(tester).journal.entries.length, 3);
    },
    variant: ios,
  );

  testWidgets(
    'Compact reduced motion keeps the week selector and diary action reachable',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          healthStart: (presentation: HealthIcons(), stage: WeeklyOverview()),
          locale: Locale('en'),
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final header = find.byKey(const ValueKey('health/week-previous'));
      final original = tester.getRect(header);
      final index = seed.day.weekday - 1;
      await pressHealth(tester, 'chart/energy/$index');
      expect(tester.getRect(header), original);
      final semantics = tester.ensureSemantics();
      try {
        expect(
          find.bySemanticsLabel(RegExp('Intake and goal.*570 kcal')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp('Intake and goal.*No entries')),
          findsWidgets,
        );
      } finally {
        semantics.dispose();
      }
      await pressHealth(tester, 'week-previous');
      expect(find.text('No entries this week'), findsOneWidget);
      expect(sessionOf(tester).day, DateUtils.addDaysToDate(seed.day, -7));
      await pressHealth(tester, 'week-next');
      await pressHealth(tester, 'report-action');
      expect(find.text('570 kcal/day'), findsOneWidget);
      await pressHealth(tester, 'week-next');
      await pressHealth(tester, 'report-action');
      expect(find.byType(HealthIntakeWidget), findsOneWidget);
      expect(find.text('Selected week'), findsOneWidget);
      expect(find.text('Last 7 days'), findsNothing);
      expect(sessionOf(tester).day, DateUtils.addDaysToDate(seed.day, 7));
      expect(sessionOf(tester).total.calories, 0);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
