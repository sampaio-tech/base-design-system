import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/meal_plan_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'kitchen_motion_test.dart' show launchRecipe;
import 'kitchen_navigation_test.dart' show label;

final chooser = find.byType(PlannedRecipeSheetWidget);
final review = find.byType(RecipeMethodWidget);

Finder choice(int day, int meal) =>
    find.descendant(of: chooser, matching: find.byKey(ValueKey((day, meal))));

GroceryBasket basket(WidgetTester tester) =>
    tester.widget<GroceryWidget>(find.byType(GroceryWidget)).basket;

GenerateListWidget action(WidgetTester tester) =>
    tester.widget<GenerateListWidget>(find.byType(GenerateListWidget));

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test('day choices retain meal identity even with repeated dishes', () {
    final plan = MealPlan.sample
        .set(0, 0, const Pasta())
        .set(0, 1, null)
        .set(1, 1, const Chicken());
    final choices = plan.choicesFor(0);
    expect(choices.map((slot) => slot.meal), [0, 2]);
    expect(choices.every((slot) => slot.dish is Pasta), isTrue);
    expect(choices.clear, throwsUnsupportedError);
    expect(plan.choicesFor(1).single.meal, 1);
    expect(plan.choicesFor(7), isEmpty);
  });

  for (final edition in KitchenEdition.values) {
    for (final language in ['en', 'pt']) {
      final pt = language == 'pt';
      final generate = find.text(
        pt ? 'Gerar lista de compras' : 'Generate grocery list',
      );
      final confirm = find.text(pt ? 'Adicionar 5 itens' : 'Add 5 items');
      final names = pt
          ? ['Panquecas com frutas', 'Bowl de salmão', 'Gravata ao pesto']
          : ['Berry pancakes', 'Salmon bowl', 'Pesto farfalle'];
      final meals = pt
          ? ['Café da manhã', 'Almoço', 'Jantar']
          : ['Breakfast', 'Lunch', 'Dinner'];
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language ${brightness.name} $scale adds only the chosen meal',
            (tester) async {
              await configurePhone(tester);
              final compact = scale > 1;
              tester.view.physicalSize = compact
                  ? const Size(320, 568)
                  : const Size(390, 844);
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  FakeAccessibilityFeatures(disableAnimations: compact);
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
              await tester.pumpWidget(
                ExampleApplicationWidget(
                  kitchenStart: const MealWeek(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final focus = action(tester).focusNode;
              final stale = action(tester).generate;
              await tester.tap(generate);
              await tester.tap(generate);
              await tester.pumpAndSettle();
              expect(chooser, findsOneWidget);
              expect(review, findsNothing);
              expect(
                find.text(pt ? 'Escolha uma receita' : 'Choose one recipe'),
                findsOneWidget,
              );
              final date = MaterialLocalizations.of(
                tester.element(chooser),
              ).formatFullDate(DateTime.utc(2025, 5, 12));
              expect(find.text(date), findsOneWidget);
              final oldChoice = tester.widget<ListTile>(choice(0, 2)).onTap!;
              for (var i = 0; i < 3; i++) {
                final row = choice(0, i);
                await tester.ensureVisible(row);
                await tester.pumpAndSettle();
                expect(row.hitTestable(), findsOneWidget);
                expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
                expect(
                  find.descendant(of: row, matching: find.text(meals[i])),
                  findsOneWidget,
                );
                expect(
                  find.descendant(of: row, matching: find.text(names[i])),
                  findsOneWidget,
                );
                expect(
                  tester.getSemantics(row),
                  isSemantics(hasTapAction: true),
                );
              }
              await pressGym(tester, find.text(pt ? 'Cancelar' : 'Cancel'));
              expect(focus.hasFocus, isTrue);
              stale();
              await tester.pumpAndSettle();
              expect(chooser, findsNothing);
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
              await tester.pumpAndSettle();
              oldChoice();
              await tester.pumpAndSettle();
              expect(chooser, findsOneWidget);
              await pressGym(tester, choice(0, 0));
              expect(
                tester.widget<RecipeMethodWidget>(review).dish,
                isA<Pancakes>(),
              );
              final staleClose = tester
                  .widget<CloseButton>(find.byType(CloseButton))
                  .onPressed!;
              await pressGym(tester, find.byType(CloseButton));
              expect(focus.hasFocus, isTrue);
              await pressGym(tester, generate);
              final lunch = choice(0, 1);
              await tester.ensureVisible(lunch);
              await tester.pumpAndSettle();
              await tester.tap(lunch);
              await tester.tap(lunch);
              await tester.pumpAndSettle();
              staleClose();
              await tester.pumpAndSettle();
              final selected = tester.widget<RecipeMethodWidget>(review);
              expect(selected.dish, isA<Salmon>());
              expect(selected.portions, 2);
              expect(find.text(names[1]), findsOneWidget);
              final submit = tester
                  .widget<BaseStepActionsWidget>(
                    find.byType(BaseStepActionsWidget),
                  )
                  .onPressed!;
              await tester.tap(confirm);
              await tester.tap(confirm);
              await tester.pumpAndSettle();
              submit();
              await tester.pumpAndSettle();
              final batch = basket(tester).batches.single;
              expect(batch.dish, isA<Salmon>());
              expect(batch.servings, 2);
              expect(batch.items, {0, 1, 2, 3, 4});
              expect(batch.checked, isEmpty);
              expect(tester.takeException(), isNull);
            },
            variant: ios,
          );
        }
      }
    }

    testWidgets(
      '${edition.label} sheet and review gestures preserve purchases, date and focus',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const GroceryList(),
          edition: edition,
        );
        final initial = basket(tester);
        await pressGym(tester, label('Plan'));
        final generate = find.text('Generate grocery list');
        final focus = action(tester).focusNode;
        final oldDay = action(tester).generate;
        await pressGym(tester, generate);
        Future<void> pull(double distance) async {
          final start = tester.getTopLeft(find.byType(BaseAdaptiveSheetWidget));
          final drag = await tester.startGesture(start + const Offset(190, 7));
          await drag.moveBy(const Offset(0, 24));
          await tester.pump();
          await drag.moveBy(Offset(0, distance));
          await tester.pump(const Duration(milliseconds: 360));
          await drag.up();
          await tester.pumpAndSettle();
        }

        await pull(35);
        expect(chooser, findsOneWidget);
        await pull(610);
        expect(chooser, findsNothing);
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, generate);
        await pressGym(tester, choice(0, 2));
        expect(find.text('View list'), findsOneWidget);
        await swipe(tester, 65, key);
        expect(review, findsOneWidget);
        await swipe(tester, 295, key);
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, label('Groceries'));
        expect(basket(tester), same(initial));
        await pressGym(tester, label('Plan'));
        final tuesday = find.byKey(ValueKey(DateTime.utc(2025, 5, 13)));
        await pressGym(tester, tuesday);
        void empty() {
          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Generate grocery list'),
                )
                .onPressed,
            isNull,
          );
        }

        empty();
        await pressGym(tester, find.text('Lunch'));
        await pressGym(tester, find.text('Grilled chicken').last);
        oldDay();
        await tester.pumpAndSettle();
        expect(chooser, findsNothing);
        await pressGym(tester, generate);
        expect(
          tester.widget<PlannedRecipeSheetWidget>(chooser).choices,
          hasLength(1),
        );
        final selectedDate = MaterialLocalizations.of(
          tester.element(chooser),
        ).formatFullDate(DateTime.utc(2025, 5, 13));
        expect(find.text(selectedDate), findsOneWidget);
        expect(
          find.descendant(of: chooser, matching: find.text('Pesto farfalle')),
          findsNothing,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, generate);
        await pressGym(tester, choice(1, 1));
        expect(find.text('Grilled chicken'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, find.byTooltip('Next week'));
        empty();
        await pressGym(tester, find.byTooltip('Previous week'));
        await pressGym(tester, generate);
        await pressGym(tester, choice(1, 1));
        await pressGym(tester, find.text('Add 5 items'));
        final updated = basket(tester);
        expect(updated.batches, hasLength(2));
        expect(updated.find(const Pasta(), 2), same(initial.batches.single));
        expect(updated.find(const Pasta(), 2)!.checked, {0, 1});
        expect(updated.find(const Chicken(), 2)!.checked, isEmpty);
        expect(find.text('2 of 10'), findsOneWidget);
      },
      variant: ios,
    );
  }
}
