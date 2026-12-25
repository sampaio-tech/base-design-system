import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fitness_choices_test.dart' show launchFitness;
import 'journey_index_test.dart' show activate;
import 'journey_motion_test.dart' show configurePhone;
import 'lunch_plan_test.dart'
    show advanceToFrequency, editorDay, expectDays, lunchDay, openLunchScreen;

const sample = 'Example plan with four lunches this week.';
const annualAction = 'Try free for 7 days';
const localNotice = 'Local demo. No payment or data transfer.';

Future<void> openAnnualTrial(WidgetTester tester) async {
  await activate(tester, find.text('Start my week'));
  await activate(tester, find.text(annualAction));
  await activate(tester, find.text(annualAction));
  expect(find.byType(TimelineWidget), findsOneWidget);
}

Future<void> returnToSummary(WidgetTester tester) async {
  for (var index = 0; index < 3; index++) {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }
  expect(find.text('Start my week'), findsOneWidget);
}

void main() {
  testWidgets('Direct trial identifies the example and shows only a notice', (
    tester,
  ) async {
    await openLunchScreen(tester, 14);
    expect(find.text(sample), findsOneWidget);
    expect(find.text(r'R$ 0.00'), findsOneWidget);
    expect(find.text(r'R$ 119.40 per year'), findsOneWidget);
    await activate(tester, find.text(annualAction));
    expect(find.text(localNotice), findsOneWidget);
    await activate(tester, find.text('OK'));
    expect(find.text(sample), findsOneWidget);
  });

  testWidgets('Four sample days in direct review are not a personal choice', (
    tester,
  ) async {
    await openLunchScreen(tester, 11);
    expectDays(tester, [0, 1, 2, 3]);
    await openAnnualTrial(tester);
    expect(find.text(sample), findsOneWidget);
    await returnToSummary(tester);
    await activate(tester, find.text('Four lunches per week'));
    await activate(tester, find.text('Save days'));
    await openAnnualTrial(tester);
    expect(find.text('You picked 4 lunches this week.'), findsOneWidget);
    expect(find.text(sample), findsNothing);
  });

  testWidgets('Deferring ignores both the draft and four logging days', (
    tester,
  ) async {
    await openLunchScreen(tester, 7);
    await activate(tester, lunchDay(6));
    await activate(tester, find.text('Not now'));
    await advanceToFrequency(tester);
    await activate(tester, find.text('Continue'));
    expectDays(tester, []);
    await openAnnualTrial(tester);
    expect(find.text('You haven’t picked any lunch days yet.'), findsOneWidget);
    expect(find.textContaining('four lunches'), findsNothing);
    await returnToSummary(tester);
    expectDays(tester, []);
    await activate(tester, find.text('No days set yet'));
    await activate(tester, editorDay('Friday, 6'));
    await activate(tester, find.text('Save days'));
    await openAnnualTrial(tester);
    expect(find.text('You picked 1 lunch this week.'), findsOneWidget);
  });

  testWidgets(
    'Back, cancel, save and theme changes preserve the last decision',
    (tester) async {
      await openLunchScreen(tester, 7);
      await activate(tester, lunchDay(0));
      await activate(tester, lunchDay(2));
      await activate(tester, find.text('Use these days'));
      await advanceToFrequency(tester);
      await activate(tester, find.text('Continue'));
      await openAnnualTrial(tester);
      final pair = find.text('You picked 2 lunches this week.');
      expect(pair, findsOneWidget);
      await activate(tester, find.byTooltip('Switch theme'));
      expect(pair, findsOneWidget);
      await returnToSummary(tester);
      expectDays(tester, [1, 3]);
      await activate(tester, lunchDay(1));
      await activate(tester, find.text('Cancel'));
      await openAnnualTrial(tester);
      expect(pair, findsOneWidget);
      await returnToSummary(tester);
      await activate(tester, lunchDay(1));
      await activate(tester, find.text('Save days'));
      expectDays(tester, [3]);
      await openAnnualTrial(tester);
      expect(find.text('You picked 1 lunch this week.'), findsOneWidget);
      expect(pair, findsNothing);
    },
  );

  testWidgets('Monthly choice never enters the annual timeline', (
    tester,
  ) async {
    await openLunchScreen(tester, 13);
    await activate(tester, find.text('Monthly'));
    await activate(tester, find.text('Choose monthly'));
    expect(find.text(localNotice), findsOneWidget);
    await activate(tester, find.text('OK'));
    expect(find.byType(TimelineWidget), findsNothing);
    await activate(tester, find.text('Annual'));
    await activate(tester, find.text(annualAction));
    expect(find.text(sample), findsOneWidget);
  });

  testWidgets('Portuguese trial follows all seven selected lunch days', (
    tester,
  ) async {
    await launchFitness(tester, const Profile(8), brightness: Brightness.dark);
    for (final index in [4, 5, 6]) {
      await activate(tester, lunchDay(index));
    }
    await activate(tester, find.text('Usar estes dias'));
    for (var step = 0; step < 3; step++) {
      await activate(tester, find.text('Continuar'));
    }
    expect(find.text('7 almoços por semana'), findsOneWidget);
    await activate(tester, find.text('Começar minha semana'));
    for (var step = 0; step < 2; step++) {
      await activate(tester, find.text('Testar grátis por 7 dias'));
    }
    expect(
      find.text('Você escolheu 7 almoços para esta semana.'),
      findsOneWidget,
    );
    expect(find.textContaining('quatro almoços'), findsNothing);
    expect(find.text(r'R$ 119,40 por ano'), findsOneWidget);
  });

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact trial in $language and $brightness', (tester) async {
        await configurePhone(tester);
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          ExampleApplicationWidget(
            concept: const Fitness(),
            journey: const Trial(),
            initialBrightness: brightness,
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();
        final line = find.text(
          language == 'pt'
              ? 'Exemplo de planejamento com quatro almoços na semana.'
              : sample,
        );
        final header = find.text('MyFitnessPal Premium');
        final action = find.byType(FilledButton);
        final headerBefore = tester.getRect(header);
        final actionBefore = tester.getRect(action);
        await Scrollable.ensureVisible(tester.element(line), alignment: .15);
        await tester.pumpAndSettle();
        expect(line.hitTestable(), findsOneWidget);
        expect(tester.getRect(header), headerBefore);
        expect(tester.getRect(action), actionBefore);
        final paragraph = tester.renderObject<RenderParagraph>(line);
        expect(paragraph.didExceedMaxLines, isFalse);
        final bounds = tester.getRect(line);
        expect(bounds.left, greaterThanOrEqualTo(20));
        expect(bounds.right, lessThanOrEqualTo(300));
        expect(
          bounds.top,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.text('MyFitnessPal Premium')).dy,
          ),
        );
        expect(bounds.bottom, lessThanOrEqualTo(tester.getTopLeft(action).dy));
        final colors = BaseThemeWidget.of(tester.element(line)).colors;
        final text = tester.widget<Text>(line).style!.color!.computeLuminance();
        final surface = colors.backgroundPrimary.computeLuminance();
        final ratio = text > surface
            ? (text + .05) / (surface + .05)
            : (surface + .05) / (text + .05);
        expect(ratio, greaterThanOrEqualTo(4.5));
        await activate(tester, action);
        expect(
          find.text(
            language == 'pt'
                ? 'Demonstração local. Sem cobrança ou envio de dados.'
                : localNotice,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
