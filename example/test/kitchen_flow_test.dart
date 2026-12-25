import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_flow_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart'
    show TipEntry;
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launchKitchen(WidgetTester tester, KitchenStage stage) async {
  configureGym(tester);
  await tester.pumpWidget(ExampleApplicationWidget(kitchenStart: stage));
  await tester.pumpAndSettle();
}

void main() {
  test('invalid or over-precise tip amounts are rejected', () {
    for (final text in ['1.234', '-1', '0,999', '1.9.0', 'NaN', '1000000']) {
      expect(() => TipEntry(digits: text).cents, throwsFormatException);
    }
    expect(const TipEntry(digits: '0,09').cents, 9);
    expect(const TipEntry(digits: '.5').cents, 50);
    expect(const TipEntry(digits: '').cents, 0);
  });
  test('links must be absolute and web based', () {
    expect(validRecipeLink('https://example.org/recipe'), isTrue);
    for (final value in [
      'file:///example.org',
      'example.org',
      'test',
      'https://user@example.org',
      'https://a b.com',
    ]) {
      expect(validRecipeLink(value), isFalse);
    }
  });
  for (final edition in KitchenEdition.values) {
    testWidgets('each ${edition.label} gallery route opens and returns', (
      tester,
    ) async {
      configureGym(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(PageStorageKey(edition.key)),
          matching: find.text('All screens'),
        ),
      );
      for (final (index, stage) in KitchenStage.order.indexed) {
        await pressGym(
          tester,
          find.byKey(ValueKey('${edition.key}/screen/$index')),
        );
        expect(
          tester
              .widget<KitchenFlowWidget>(find.byType(KitchenFlowWidget))
              .initial,
          stage,
        );
        expect(
          tester
              .widget<KitchenFlowWidget>(find.byType(KitchenFlowWidget))
              .edition,
          edition,
        );
        if (stage is ServingSize) {
          await pressGym(tester, find.byTooltip('+'));
          expect(find.text('500 g'), findsOneWidget);
          final tomato = find.byType(IngredientWidget).at(1);
          await pressGym(tester, tomato);
          await pressGym(tester, find.byTooltip('Switch theme'));
          expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
          expect(find.text('500 g'), findsOneWidget);
          await pressGym(tester, find.byTooltip('Reset entry screen'));
          expect(find.text('400 g'), findsOneWidget);
          expect(tester.getSemantics(tomato), isSemantics(isChecked: false));
        }
        await pressGym(tester, find.byTooltip('Flows'));
      }
    });
  }
  testWidgets('a chosen recipe is stored in the chosen book', (tester) async {
    await launchKitchen(tester, const KitchenWelcome());
    for (final label in [
      'Get started',
      'Continue',
      'Continue',
      'Try it',
      'Berry pancakes',
      'Save recipe',
      'Continue',
      'To try',
      'Create my book',
    ]) {
      await pressGym(tester, find.text(label));
    }
    expect(find.text('Berry pancakes is now in To try.'), findsOneWidget);
  });
  testWidgets('local link review, editing and destination selection', (
    tester,
  ) async {
    await launchKitchen(tester, const AddDish());
    await pressGym(tester, find.text('Paste link'));
    await tester.enterText(find.byType(TextFormField), 'invalid');
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(
      find.byType(TextFormField),
      'https://example.org/recipe',
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Review link'));
    await pressGym(tester, find.text('Review example'));
    await pressGym(tester, find.byTooltip('Edit'));
    await tester.enterText(find.byType(TextFormField), 'Weeknight pasta');
    await pressGym(tester, find.byType(FilledButton).last);
    await pressGym(tester, find.text('Choose books'));
    await pressGym(tester, find.text('To try'));
    await pressGym(tester, find.text('Save to 3 books'));
    expect(find.text('Weeknight pasta'), findsOneWidget);
    expect(find.text('Pesto farfalle'), findsOneWidget);
  });
  testWidgets('search and vegetarian filter update the visible dishes', (
    tester,
  ) async {
    await launchKitchen(tester, const DiscoverDish());
    expect(find.text('Salmon bowl'), findsOneWidget);
    await pressGym(tester, find.text('Meatless'));
    expect(find.text('Salmon bowl'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'basil');
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Basil pizza'));
    expect(find.text('Start cooking'), findsOneWidget);
  });
  testWidgets('change portions and check groceries by recipe', (tester) async {
    await launchKitchen(tester, const DishDetail());
    await pressGym(tester, find.textContaining('Home kitchen'));
    await pressGym(tester, find.byTooltip('+'));
    expect(find.text('300 g'), findsOneWidget);
    await pressGym(tester, find.text('Add to grocery list'));
    await pressGym(tester, find.text('Salt'));
    await pressGym(tester, find.text('Add 6 items'));
    await pressGym(tester, find.text('By recipe'));
    await pressGym(tester, find.text('Farfalle'));
    expect(find.text('1 of 6'), findsOneWidget);
    expect(find.text('300 g'), findsOneWidget);
  });
  testWidgets('meal planner replaces a meal and opens its ingredient picker', (
    tester,
  ) async {
    await launchKitchen(tester, const MealWeek());
    await pressGym(tester, find.byTooltip('Dinner'));
    await pressGym(tester, find.text('Grilled chicken').last);
    await pressGym(tester, find.text('Generate grocery list'));
    await pressGym(tester, find.byKey(const ValueKey((0, 2))));
    expect(find.text('Grilled chicken'), findsOneWidget);
  });
  testWidgets('step timer tracks fake time and pauses between steps', (
    tester,
  ) async {
    await launchKitchen(tester, const CookingStep());
    await pressGym(tester, find.text('Start'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('09:50'), findsOneWidget);
    await pressGym(tester, find.text('Pause'));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('09:50'), findsOneWidget);
    await pressGym(tester, find.text('Next step'));
    expect(find.text('02:00'), findsOneWidget);
    await pressGym(tester, find.text('Next step'));
    await pressGym(tester, find.text('Next step'));
    await pressGym(tester, find.text('Finish'));
    expect(find.text('Start cooking'), findsOneWidget);
  });
  testWidgets('trial and monthly price only open a local dialog', (
    tester,
  ) async {
    await launchKitchen(tester, const TrialExplainer());
    for (final label in [
      'Choose trial period',
      'See all plans',
      'Monthly',
      'Review monthly plan',
    ]) {
      await pressGym(tester, find.text(label));
    }
    expect(find.textContaining('Local preview with sample'), findsOneWidget);
  });
  testWidgets('original guest path stays local and opens the trial', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        kitchenEdition: KitchenOriginal(),
        kitchenStart: KitchenAccount(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Continue with Facebook'), findsNothing);
    await pressGym(tester, find.text('Continue without an account'));
    expect(find.text('How the trial works'), findsOneWidget);
    await pressGym(tester, find.text('Try free for 7 days'));
    expect(find.text('7 days free'), findsOneWidget);
  });
  testWidgets('original post selector opens the review for the local app', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        kitchenEdition: KitchenOriginal(),
        kitchenStart: SocialPost(),
      ),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Messages'));
    expect(find.textContaining('Local preview'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, find.text('Open in ReciMe'));
    expect(find.text('Import recipe'), findsOneWidget);
  });
  testWidgets('all 27 entries permit large text on a compact viewport', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final edition in KitchenEdition.values) {
      for (final stage in KitchenStage.order) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: ValueKey((edition, stage)),
            kitchenEdition: edition,
            kitchenStart: stage,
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
    }
  });
}
