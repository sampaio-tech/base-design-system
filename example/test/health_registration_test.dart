import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_week.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/macros/macros_data.dart' show Lunch;
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show openHealth, prepareHealth, pressHealth;

HealthSession sessionOf(WidgetTester tester) => tester
    .widget<HealthFlowWidget>(
      find.byType(HealthFlowWidget, skipOffstage: false),
    )
    .session;

Future<void> openLunch(WidgetTester tester) async {
  await pressHealth(tester, 'quick');
  await pressHealth(tester, 'action/2');
  await pressGym(
    tester,
    find.descendant(
      of: find.byType(HealthEditorWidget),
      matching: find.text('Almoço'),
    ),
  );
  await pressHealth(tester, 'browse');
  await tester.enterText(
    find.byKey(const ValueKey('health/search')),
    'IOGURTE',
  );
  await tester.pumpAndSettle();
  expect(find.text('Banana'), findsNothing);
  await pressHealth(tester, 'favorite/1');
}

Future<void> enterPortion(WidgetTester tester, String value) async {
  final field = find.byKey(const ValueKey('health/portion'));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test(
    'Decimal input rejects nonpositive quantities and malformed separators',
    () {
      expect(portionNumber('85,0'), 85);
      expect(portionNumber('7.5'), 7.5);
      for (final value in [
        '',
        '0',
        '-1',
        '1,2.3',
        '1,',
        'NaN',
        '1e4',
        '0.000',
      ]) {
        expect(portionNumber(value), isNull);
      }
      final seeded = HealthSession.seed();
      expect(seeded.favorites[1].food!.nutrition.grams, [15, 12, 2]);
      expect(HealthProduct.manual.food!.nutrition.grams, [20, 12, 4]);
      expect(seeded.total.grams, [53, 58, 14]);
    },
  );

  testWidgets(
    'Yesterday lunch stays pending through review and saves only once across presentations',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao inicio', '/1');
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'previous');
      final yesterday = DateTime(
        HealthSession.today.year,
        HealthSession.today.month,
        HealthSession.today.day - 1,
      );
      expect(sessionOf(tester).day, yesterday);
      expect(sessionOf(tester).total.calories, 0);
      await openLunch(tester);
      for (final invalid in ['0', '1,2,3']) {
        await enterPortion(tester, invalid);
        expect(
          tester
              .widget<HealthActionWidget>(find.byType(HealthActionWidget))
              .onPressed,
          isNull,
        );
        expect(sessionOf(tester).total.calories, 0);
      }
      await enterPortion(tester, '85,0');
      await pressGym(tester, find.text('Revisar alimento'));
      final review = tester.widget<HealthReviewWidget>(
        find.byType(HealthReviewWidget),
      );
      expect(review.entry.amount, 85);
      expect(review.entry.day, yesterday);
      expect(review.entry.meal, isA<Lunch>());
      expect(review.entry.value.calories, 75);
      expect(review.entry.value.grams, [7.5, 6, 1]);
      expect(find.text('7,5 g'), findsOneWidget);
      expect(sessionOf(tester).journal.items(yesterday), isEmpty);
      await pressHealth(tester, 'registration-back');
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('health/portion')),
      );
      expect(field.controller!.text, '85,0');
      await pressHealth(tester, 'discard');
      expect(sessionOf(tester).total.calories, 0);
      await openLunch(tester);
      await enterPortion(tester, '85');
      await pressGym(tester, find.text('Revisar alimento'));
      final button = find.text('Salvar refeição');
      await tester.tap(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await pressHealth(tester, 'presentation');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      expect(
        tester
            .widget<HealthIntakeWidget>(find.byType(HealthIntakeWidget))
            .vivid,
        isTrue,
      );
      final saved = sessionOf(tester);
      final entry = saved.journal.items(yesterday).single;
      expect(entry.meal, isA<Lunch>());
      expect(entry.amount, 85);
      expect(saved.total.calories, 75);
      expect(saved.total.grams, [7.5, 6, 1]);
      expect(saved.journal.total(HealthSession.today).calories, 570);
      final sameWeek = HealthSession.today.weekday != DateTime.monday;
      await pressHealth(tester, 'report');
      await pressHealth(tester, 'report-action');
      expect(
        find.text(sameWeek ? '322,5 kcal/dia' : '75 kcal/dia'),
        findsOneWidget,
      );
      final week = tester
          .widget<HealthReportWidget>(find.byType(HealthReportWidget))
          .week;
      expect(week.total.calories, sameWeek ? 645 : 75);
      expect(week.count, sameWeek ? 2 : 1);
      expect(week.selected, yesterday);
      await pressHealth(tester, 'report-back');
      await pressHealth(tester, 'report-back');
      await pressHealth(tester, 'meal/1');
      expect(find.text('85 g · 75 kcal'), findsOneWidget);
      await pressHealth(tester, 'remove/0');
      await pressHealth(tester, 'save');
      final restored = HealthWeek.from(
        sessionOf(tester).journal,
        HealthSession.today,
      );
      expect(restored.total.calories, 570);
      expect(restored.count, 1);
      expect(sessionOf(tester).total.calories, 0);
      await pressHealth(tester, 'back');
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'today');
      expect(find.text('570'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'Direct review has no side effects and rescales both ingredients before saving',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude icones revisao da refeicao', ' Icons/6');
      expect(find.byType(HealthPhotoFallbackWidget), findsOneWidget);
      expect(sessionOf(tester).total.calories, 570);
      await pressGym(tester, find.text('Editar'));
      await enterPortion(tester, '90');
      await pressGym(tester, find.text('Revisar alimento'));
      final entry = tester
          .widget<HealthReviewWidget>(find.byType(HealthReviewWidget))
          .entry;
      expect(entry.value.calories, 180);
      expect(entry.value.grams, [27, 6.75, 5]);
      expect(find.text('70 g'), findsOneWidget);
      expect(find.text('20 g'), findsOneWidget);
      await pressHealth(tester, 'star');
      expect(sessionOf(tester).favorites.length, 7);
      await pressGym(tester, find.text('Salvar refeição'));
      expect(sessionOf(tester).total.calories, 750);
      expect(sessionOf(tester).favorites.length, 6);
      expect(sessionOf(tester).journal.entries.length, 4);
    },
    variant: ios,
  );

  testWidgets(
    'Compact manual form keeps its own snapshot above the keyboard with reduced motion',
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
        const ExampleApplicationWidget(
          healthStart: (presentation: HealthIcons(), stage: HealthManual()),
          locale: Locale('en'),
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      await enterPortion(tester, '170');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.text('Review food')).dy,
        lessThanOrEqualTo(358),
      );
      await pressGym(tester, find.text('Review food'));
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<HealthReviewWidget>(find.byType(HealthReviewWidget))
            .entry
            .value
            .grams,
        [20, 12, 4],
      );
      expect(sessionOf(tester).total.calories, 570);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
