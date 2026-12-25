import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/plus_preview_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'kitchen_motion_test.dart' show launchRecipe;

Future<void> loadPlusFont(WidgetTester tester) async {
  await tester.runAsync(() async {
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
}

void main() {
  const paid = r'30 days for R$ 4.90';
  const paidSummary = r'30 days for R$ 4.90. Then R$ 119.40 a year.';
  const monthlySummary = r'R$ 19.90 per month, no trial.';
  final primary = find.byKey(const ValueKey('plus-review'));
  final previous = find.byTooltip('Back');
  final reminder = find.byType(SwitchListTile);

  testWidgets(
    'Gallery keeps the selected period across theme changes and clears it on reset',
    (tester) async {
      await configurePhone(tester);
      await loadPlusFont(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('kitchen')),
          matching: find.text('All screens'),
        ),
      );
      await pressGym(tester, find.byKey(const ValueKey('kitchen/screen/10')));
      final choice = find.byType(PlusChoiceWidget).last;
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(choice),
        isSemantics(isChecked: false, hasTapAction: true),
      );
      await tester.tap(find.text(paid));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final opacity = find.descendant(
        of: choice,
        matching: find.byType(FadeTransition),
      );
      expect(
        tester
            .widgetList<FadeTransition>(opacity)
            .any(
              (transition) =>
                  transition.opacity.value > 0 && transition.opacity.value < 1,
            ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(choice),
        isSemantics(isChecked: true, hasTapAction: true),
      );
      await pressGym(tester, find.byTooltip('Switch theme'));
      expect(find.text(paidSummary), findsOneWidget);
      await pressGym(tester, find.byTooltip('Reset entry screen'));
      expect(find.text(r'7 days free. Then R$ 119.40 a year.'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Flows'));
      expect(find.byType(PlusPreviewWidget), findsNothing);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'Changing the trial updates both the explanation and the review in ${brightness.name}',
      (tester) async {
        await loadPlusFont(tester);
        await launchRecipe(
          tester,
          const TrialExplainer(),
          brightness: brightness,
        );
        expect(find.text(r'R$ 0.00'), findsOneWidget);
        expect(find.text('Trial ends in 7 days'), findsOneWidget);
        await pressGym(tester, find.text('Choose trial period'));
        await pressGym(tester, find.text(paid));
        expect(find.text(paidSummary), findsOneWidget);
        await pressGym(tester, find.text('See all plans'));
        expect(find.text(paidSummary), findsOneWidget);
        await pressGym(tester, previous);
        await pressGym(tester, previous);
        expect(find.text('Trial ends in 30 days'), findsOneWidget);
        expect(find.text(r'R$ 4.90'), findsOneWidget);
        expect(find.text(r'R$ 119.40 per year'), findsOneWidget);
        expect(find.text('After trial'), findsOneWidget);
        expect(find.text('Preview · No charge'), findsOneWidget);
        expect(find.text(r'R$ 0.00'), findsNothing);
        expect(find.textContaining('7 days'), findsNothing);
        await pressGym(tester, primary);
        await pressGym(tester, find.text('7 days free'));
        expect(
          find.text(r'7 days free. Then R$ 119.40 a year.'),
          findsOneWidget,
        );
        await pressGym(tester, find.text('Review 7 days free'));
        expect(
          find.textContaining('No account, network, purchase'),
          findsOneWidget,
        );
        await pressGym(tester, find.text('Cancel'));
        await pressGym(tester, previous);
        expect(find.text(r'R$ 0.00'), findsOneWidget);
        expect(find.text('Trial ends in 7 days'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Monthly suspends reminders and restores the last annual trial on demand',
    (tester) async {
      await loadPlusFont(tester);
      await launchRecipe(tester, const TrialExplainer());
      await pressGym(tester, primary);
      await pressGym(tester, find.text(paid));
      await pressGym(tester, find.text('Email reminder'));
      expect(tester.widget<SwitchListTile>(reminder).value, isFalse);
      await pressGym(tester, find.text('See all plans'));
      await pressGym(tester, find.text('Monthly'));
      expect(find.text(monthlySummary), findsOneWidget);
      final choices = tester
          .widgetList<PlusChoiceWidget>(find.byType(PlusChoiceWidget))
          .toList();
      expect(
        choices.singleWhere((choice) => choice.label == 'Annual').price,
        r'R$ 119.40',
      );
      expect(
        choices.singleWhere((choice) => choice.label == 'Annual').selected,
        isFalse,
      );
      expect(
        choices.singleWhere((choice) => choice.label == 'Monthly').price,
        r'R$ 19.90',
      );
      expect(
        choices.singleWhere((choice) => choice.label == 'Monthly').selected,
        isTrue,
      );
      expect(find.text(paidSummary), findsNothing);
      expect(
        find.text('Automatic renewal. Cancel before the trial ends.'),
        findsNothing,
      );
      expect(reminder, findsNothing);
      await pressGym(tester, find.text('Terms'));
      expect(
        find.text(
          'Plans and prices are illustrative. No subscription is created or renewed.',
        ),
        findsOneWidget,
      );
      await pressGym(tester, find.text('OK'));
      await pressGym(tester, find.text('Restore purchases'));
      expect(
        find.text(
          'This demo cannot access your store account or restore purchases.',
        ),
        findsOneWidget,
      );
      await pressGym(tester, find.text('OK'));
      await pressGym(tester, find.text('Review monthly plan'));
      expect(
        find.textContaining('No account, network, purchase'),
        findsOneWidget,
      );
      await pressGym(tester, find.text('Cancel'));
      expect(find.text(monthlySummary), findsOneWidget);
      await pressGym(tester, find.text('Annual'));
      expect(find.text(paidSummary), findsOneWidget);
      expect(tester.widget<SwitchListTile>(reminder).value, isFalse);
      await pressGym(tester, find.text('Monthly'));
      await pressGym(tester, previous);
      expect(find.text(monthlySummary), findsOneWidget);
      expect(reminder, findsNothing);
      expect(
        tester
            .widgetList<PlusChoiceWidget>(find.byType(PlusChoiceWidget))
            .every((choice) => !choice.selected),
        isTrue,
      );
      await pressGym(tester, previous);
      expect(find.text(r'R$ 19.90'), findsOneWidget);
      expect(find.textContaining('Trial ends'), findsNothing);
      expect(find.textContaining('119.40'), findsNothing);
      await pressGym(tester, find.text('See all plans'));
      await pressGym(tester, find.text('Annual'));
      await pressGym(tester, find.text('Change trial period'));
      expect(find.text(paidSummary), findsOneWidget);
      await pressGym(tester, find.text('Review $paid'));
      await pressGym(tester, find.text('Cancel'));
      expect(find.text(paidSummary), findsOneWidget);
    },
  );

  testWidgets(
    'A cancelled edge swipe preserves a paid selection and a completed swipe updates the timeline',
    (tester) async {
      await loadPlusFont(tester);
      final key = await launchRecipe(tester, const TrialExplainer());
      await pressGym(tester, primary);
      await pressGym(tester, find.text(paid));
      await swipe(tester, 56, key);
      expect(find.text('Review $paid'), findsOneWidget);
      await swipe(tester, 310, key);
      expect(find.text('Trial ends in 30 days'), findsOneWidget);
      expect(find.text(r'R$ 4.90'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Compact Portuguese options support reduced motion and a local exit',
    (tester) async {
      await configurePhone(tester);
      await loadPlusFont(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          locale: Locale('pt'),
          kitchenStart: TrialPicker(),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text(r'30 dias por R$ 4,90'));
      expect(
        find.text(r'30 dias por R$ 4,90. Depois, R$ 119,40 por ano.'),
        findsOneWidget,
      );
      final selection = find.byType(BaseSelectionMotionWidget).last;
      expect(
        tester.widget<BaseSelectionMotionWidget>(selection).selected,
        isTrue,
      );
      final fade = find.descendant(
        of: selection,
        matching: find.byType(AnimatedOpacity),
      );
      expect(tester.widget<AnimatedOpacity>(fade).duration, Duration.zero);
      await pressGym(tester, primary);
      expect(find.textContaining('Sem conta, rede, compras'), findsOneWidget);
      await pressGym(tester, find.text('Cancelar'));
      await pressGym(tester, find.text('Ver todos os planos'));
      await pressGym(tester, find.text('Mensal'));
      expect(find.text(r'R$ 19,90 por mês, sem teste.'), findsOneWidget);
      await pressGym(tester, primary);
      await pressGym(tester, find.text('OK'));
      expect(find.text('Meus livros'), findsWidgets);
      expect(find.byType(PlusPreviewWidget), findsNothing);
    },
  );
}
