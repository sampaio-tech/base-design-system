import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/meal_plan_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;
import 'kitchen_motion_test.dart' show launchRecipe;

void main() {
  test(
    'Recipe identity and yield scope purchases independently of row order',
    () {
      const original = GroceryBasket.sample;
      final expanded = original.add(const Pasta(), 2, {5, 1});
      expect(original.batches.single.items, {0, 1, 2, 3, 4});
      expect(expanded.batches.single.items, {0, 1, 2, 3, 4, 5});
      expect(expanded.batches.single.checked, {0, 1});
      expect(expanded.add(const Pasta(), 2, {1, 5}), same(expanded));
      expect(expanded.toggle(original.batches.single, 0), same(expanded));
      final mixed = expanded
          .add(const Chicken(), 2, {0})
          .add(const Pasta(), 4, {0})
          .add(const ImportedSample(7), 2, {0})
          .add(const ImportedSample(8), 2, {0});
      expect(mixed.batches, hasLength(5));
      final marked = mixed.toggle(mixed.find(const ImportedSample(7), 2)!, 0);
      expect(marked.find(const ImportedSample(7), 2)!.checked, {0});
      expect(marked.find(const ImportedSample(8), 2)!.checked, isEmpty);
      expect(marked.find(const Chicken(), 2)!.checked, isEmpty);
      expect(marked.find(const Pasta(), 4)!.checked, isEmpty);
      expect(marked.find(const Pasta(), 2)!.checked, {0, 1});
      expect(marked.find(const Pasta(), 3), isNull);
    },
  );

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final edition in KitchenEdition.values) {
    for (final portuguese in [false, true]) {
      final language = portuguese ? 'pt' : 'en';
      final add = find.byTooltip(
        portuguese ? 'Adicionar à lista de compras' : 'Add to grocery list',
      );
      final salt = find.text(portuguese ? 'Sal' : 'Salt');
      final confirm = find.text(portuguese ? 'Adicionar 1 item' : 'Add 1 item');
      final view = find.text(portuguese ? 'Ver lista' : 'View list');
      final tomato = find.text(
        portuguese ? 'Tomate-cereja' : 'Cherry tomatoes',
      );
      final pasta = find.text(portuguese ? 'Massa gravata' : 'Farfalle');
      for (final brightness in Brightness.values) {
        testWidgets(
          '${edition.label} $language ${brightness.name} keeps purchases through list additions',
          (tester) async {
            await configurePhone(tester);
            tester.view.physicalSize = const Size(320, 568);
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
            tester.platformDispatcher.textScaleFactorTestValue = 1.3;
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await tester.pumpWidget(
              ExampleApplicationWidget(
                kitchenStart: const GroceryList(),
                kitchenEdition: edition,
                initialBrightness: brightness,
                locale: Locale(language),
              ),
            );
            await tester.pumpAndSettle();
            void progress(int purchased, int total) {
              expect(
                find.text(
                  portuguese ? '$purchased de $total' : '$purchased of $total',
                ),
                findsOneWidget,
              );
            }

            IngredientWidget row(Finder text) =>
                tester.widget<IngredientWidget>(
                  find.ancestor(
                    of: text,
                    matching: find.byType(IngredientWidget),
                  ),
                );

            progress(2, 5);
            expect(row(tomato).checked, isTrue);
            expect(row(pasta).checked, isTrue);
            await pressGym(tester, add);
            expect(row(pasta).toggle, isNull);
            await pressGym(tester, view);
            progress(2, 5);
            await pressGym(tester, add);
            await pressGym(tester, salt);
            final stale = tester
                .widget<BaseStepActionsWidget>(
                  find.byType(BaseStepActionsWidget),
                )
                .onPressed!;
            await pressGym(tester, find.byType(CloseButton));
            progress(2, 5);
            expect(salt, findsNothing);
            await pressGym(tester, add);
            stale();
            await tester.pumpAndSettle();
            expect(view, findsOneWidget);
            expect(row(salt).checked, isFalse);
            await pressGym(tester, salt);
            await tester.tap(confirm);
            await tester.tap(confirm, warnIfMissed: false);
            await tester.pumpAndSettle();
            progress(2, 6);
            expect(salt, findsOneWidget);
            expect(row(tomato).checked, isTrue);
            expect(row(pasta).checked, isTrue);
            expect(row(salt).checked, isFalse);
            await pressGym(tester, salt);
            progress(3, 6);
            await pressGym(
              tester,
              find.text(portuguese ? 'Por receita' : 'By recipe'),
            );
            expect(row(salt).checked, isTrue);
            await pressGym(tester, tomato);
            progress(2, 6);
            await pressGym(tester, add);
            await pressGym(tester, view);
            progress(2, 6);
            expect(row(salt).checked, isTrue);
            expect(row(tomato).checked, isFalse);
            expect(row(pasta).checked, isTrue);
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }

    testWidgets(
      '${edition.label} keeps the existing list when adding a different dinner',
      (tester) async {
        await launchRecipe(tester, const GroceryList(), edition: edition);
        await pressGym(tester, find.text('Plan'));
        await pressGym(tester, find.byTooltip('Dinner'));
        await pressGym(tester, find.text('Grilled chicken').last);
        await pressGym(tester, find.text('Generate grocery list'));
        await pressGym(tester, find.byKey(const ValueKey((0, 2))));
        await pressGym(tester, find.text('Add 5 items'));
        expect(find.text('2 of 10'), findsOneWidget);
        await pressGym(tester, find.text('By recipe'));
        final chicken = find.text('Chicken');
        final pasta = find.text('Farfalle');
        await pressGym(tester, chicken);
        expect(find.text('3 of 10'), findsOneWidget);
        await pressGym(tester, pasta);
        expect(find.text('2 of 10'), findsOneWidget);
        await pressGym(tester, find.byTooltip('Add to grocery list'));
        expect(find.text('Grilled chicken'), findsOneWidget);
        await pressGym(tester, find.text('Salt'));
        await pressGym(tester, find.text('Add 1 item'));
        expect(find.text('2 of 11'), findsOneWidget);
        expect(find.text('Salt'), findsOneWidget);
        await pressGym(tester, find.text('By aisle'));
        expect(find.text('2 of 11'), findsOneWidget);
        await pressGym(tester, chicken);
        expect(find.text('1 of 11'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} returns from the picker without committing and accepts keyboard input',
      (tester) async {
        await launchRecipe(tester, const GroceryList(), edition: edition);
        final button = find.byTooltip('Add to grocery list');
        final focus = tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
            .focusNode!;
        focus.requestFocus();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        await pressGym(tester, find.text('Salt'));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('2 of 5'), findsOneWidget);
        expect(find.text('Salt'), findsNothing);
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, button);
        await pressGym(tester, find.text('Salt'));
        Future<void> swipe(double distance) async {
          final drag = await tester.startGesture(const Offset(3, 340));
          await drag.moveBy(const Offset(28, 0));
          await tester.pump();
          await drag.moveBy(Offset(distance, 0));
          await tester.pump(const Duration(milliseconds: 360));
          await drag.up();
          await tester.pumpAndSettle();
        }

        await swipe(65);
        expect(find.text('Add 1 item'), findsOneWidget);
        await swipe(308);
        expect(find.text('2 of 5'), findsOneWidget);
        expect(find.text('Salt'), findsNothing);
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('View list'), findsOneWidget);
        await pressGym(tester, find.text('2 servings'));
        await pressGym(tester, find.byTooltip('+'));
        await pressGym(tester, find.byTooltip('+'));
        await pressGym(tester, find.text('Add to grocery list'));
        expect(find.text('4 servings'), findsOneWidget);
        await pressGym(tester, find.text('Add 5 items'));
        expect(find.text('2 of 10'), findsOneWidget);
        final basket = tester
            .widget<GroceryWidget>(find.byType(GroceryWidget))
            .basket;
        final two = basket.find(const Pasta(), 2)!;
        final four = basket.find(const Pasta(), 4)!;
        expect(two.items, {0, 1, 2, 3, 4});
        expect(four.items, two.items);
        expect(two.checked, {0, 1});
        expect(four.checked, isEmpty);
        await pressGym(tester, find.text('By recipe'));
        final firstFour = find.byWidgetPredicate(
          (widget) =>
              widget is IngredientWidget &&
              widget.portions == 4 &&
              widget.index == 0,
        );
        final firstTwo = find.byWidgetPredicate(
          (widget) =>
              widget is IngredientWidget &&
              widget.portions == 2 &&
              widget.index == 0,
        );
        await pressGym(tester, firstFour);
        expect(find.text('3 of 10'), findsOneWidget);
        expect(tester.widget<IngredientWidget>(firstTwo).checked, isTrue);
        expect(tester.widget<IngredientWidget>(firstFour).checked, isTrue);
        await pressGym(tester, button);
        expect(find.text('4 servings'), findsOneWidget);
        await pressGym(tester, find.text('View list'));
        expect(find.text('3 of 10'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );
  }
}
