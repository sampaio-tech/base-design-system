import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/health/health_samples.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'health_description_test.dart' show fieldValue;
import 'health_flow_test.dart' show openHealth, prepareHealth, pressHealth;
import 'health_registration_test.dart' show sessionOf;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test('Only the supplied calendar date has sample readings', () {
    final wednesday = DateTime(2025, 1, 1);
    final tuesday = DateTime(2024, 12, 31);
    final samples = HealthSamples(wednesday);
    final week = samples.week(tuesday);
    expect(week.first, DateTime(2024, 12, 30));
    expect(week[1], tuesday);
    expect(week[2], wednesday);
    expect(week.last, DateTime(2025, 1, 5));
    expect(week.map((day) => samples.forDate(day)?.beatsPerMinute), [
      null,
      null,
      78,
      null,
      null,
      null,
      null,
    ]);
    expect(
      samples.week(DateTime(2025, 1, 6)).map(samples.forDate),
      everyElement(isNull),
    );
    final sample = samples.forDate(DateTime(2025, 1, 1, 23, 59))!;
    expect(sample.morningPoints, 62);
    expect(sample.afternoonPoints, 43);
    expect(sample.energyTime, const TimeOfDay(hour: 16, minute: 0));
    expect(sample.heartTime, const TimeOfDay(hour: 9, minute: 35));
    expect(sample.restingBeatsPerMinute, 72);
    expect(sample.oxygenPercent, 98);
    expect(sample.variabilityMilliseconds, 83);
    expect(sample.pressure, '120/80');
    expect(sample.glucose, 98);
  });

  testWidgets(
    'Energy and heart use the diary date without modifying food or workouts',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao inicio', '/1');
      final original = sessionOf(tester);
      await pressGym(tester, find.text('Energia'));
      expect(find.text('43'), findsOneWidget);
      expect(find.text('62 pts'), findsOneWidget);
      expect(
        find.text('Duas amostras fictícias. Sem sensores.'),
        findsOneWidget,
      );
      await pressHealth(tester, 'history-day');
      await pressHealth(tester, 'previous');
      expect(find.text('Ontem'), findsOneWidget);
      expect(find.text('Sem dados neste dia'), findsOneWidget);
      expect(find.text('43'), findsNothing);
      final day = DateUtils.addDaysToDate(original.day, -1);
      expect(sessionOf(tester).day, day);
      await pressHealth(tester, 'heart');
      await pressHealth(tester, 'presentation');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      final heart = tester.widget<HealthHeartWidget>(
        find.byType(HealthHeartWidget),
      );
      expect(heart.vivid, isTrue);
      expect(heart.day, day);
      expect(find.text('Sem amostras neste dia'), findsOneWidget);
      expect(find.text('120/80'), findsNothing);
      await pressHealth(tester, 'sample-calendar');
      await pressHealth(tester, 'today');
      expect(
        find.text('Amostras fictícias  •  Sem dispositivo'),
        findsOneWidget,
      );
      expect(find.text('120/80'), findsOneWidget);
      expect(find.text('mmHg'), findsOneWidget);
      expect(find.text('mg/dL'), findsOneWidget);
      final semantics = tester.ensureSemantics();
      try {
        expect(find.bySemanticsLabel('Freq. cardíaca, 78 bpm'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
      await pressHealth(tester, 'sample-back');
      expect(find.text('43 pts'), findsOneWidget);
      await pressGym(tester, find.text('Visão geral'));
      expect(sessionOf(tester).journal, same(original.journal));
      expect(sessionOf(tester).activity, same(original.activity));
      expect(sessionOf(tester).total.calories, 570);
    },
    variant: ios,
  );

  testWidgets('Voice can only return to writing and never fills nutrients', (
    tester,
  ) async {
    await prepareHealth(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        locale: Locale('pt'),
        healthStart: (presentation: HealthIcons(), stage: HealthVoice()),
      ),
    );
    await tester.pumpAndSettle();
    final original = sessionOf(tester);
    expect(find.text('Microfone indisponível'), findsOneWidget);
    expect(find.textContaining('não grava áudio'), findsOneWidget);
    await pressHealth(tester, 'voice-write');
    expect(fieldValue(tester, 'description'), isEmpty);
    await tester.enterText(
      find.byKey(const ValueKey('health/description')),
      '1 maçã',
    );
    await tester.pumpAndSettle();
    await pressHealth(tester, 'voice-info');
    await pressHealth(tester, 'voice-close');
    expect(fieldValue(tester, 'description'), '1 maçã');
    await pressHealth(tester, 'description-next');
    expect(fieldValue(tester, 'name'), '1 maçã');
    for (final id in [
      'portion',
      'energy',
      'nutrient/0',
      'nutrient/1',
      'nutrient/2',
    ]) {
      expect(fieldValue(tester, id), isEmpty);
    }
    expect(find.textContaining('360'), findsNothing);
    await pressHealth(tester, 'registration-back');
    expect(fieldValue(tester, 'description'), '1 maçã');
    await pressHealth(tester, 'description-close');
    expect(sessionOf(tester).journal, same(original.journal));
    expect(sessionOf(tester).total.calories, 570);
  }, variant: ios);

  testWidgets(
    'Only a confirmed manual entry after Voice changes the selected journal',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          locale: Locale('pt'),
          healthStart: (presentation: HealthStandard(), stage: HealthVoice()),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Texto'));
      await tester.enterText(
        find.byKey(const ValueKey('health/description')),
        'Iogurte grego',
      );
      await tester.pumpAndSettle();
      await pressHealth(tester, 'description-next');
      for (final (id, value) in [
        ('portion', '85'),
        ('energy', '75'),
        ('nutrient/0', '7,5'),
        ('nutrient/1', '6'),
        ('nutrient/2', '1'),
      ]) {
        final field = find.byKey(ValueKey('health/$id'));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }
      await pressGym(tester, find.text('Revisar alimento'));
      expect(sessionOf(tester).total.calories, 570);
      expect(sessionOf(tester).journal.entries.length, 3);
      await pressGym(tester, find.text('Salvar refeição'));
      expect(sessionOf(tester).journal.entries.length, 4);
      expect(sessionOf(tester).total.calories, 645);
      expect(sessionOf(tester).total.grams, [60.5, 64, 15]);
      await pressHealth(tester, 'back');
      await pressGym(tester, find.text('Energia'));
      expect(find.text('43 pts'), findsOneWidget);
      await pressHealth(tester, 'heart');
      expect(find.text('120/80'), findsOneWidget);
      expect(sessionOf(tester).total.calories, 645);
    },
    variant: ios,
  );

  for (final dark in [false, true]) {
    testWidgets(
      'Compact sample pages remain reachable with reduced motion, dark $dark',
      (tester) async {
        await prepareHealth(tester);
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          ExampleApplicationWidget(
            locale: const Locale('en'),
            initialBrightness: dark ? Brightness.dark : Brightness.light,
            healthStart: const (
              presentation: HealthIcons(),
              stage: HealthEnergy(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final history = find.byKey(const ValueKey('health/history-day'));
        final calendar = find.byKey(const ValueKey('health/sample-calendar'));
        final top = tester.getRect(calendar);
        final bottom = tester.getRect(history);
        expect(bottom.height, greaterThanOrEqualTo(48));
        await tester.ensureVisible(find.byKey(const ValueKey('health/heart')));
        await tester.pumpAndSettle();
        expect(tester.getRect(calendar), top);
        expect(tester.getRect(history), bottom);
        final palette = HealthPalette.of(tester.element(history));
        final first = palette.action.computeLuminance() + .05;
        final second = palette.onAction.computeLuminance() + .05;
        expect(
          first > second ? first / second : second / first,
          greaterThan(4.5),
        );
        await pressHealth(tester, 'heart');
        await tester.ensureVisible(find.text('Source  •  Local app example'));
        await tester.pumpAndSettle();
        expect(
          find.text('Source  •  Local app example').hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );
  }
}
