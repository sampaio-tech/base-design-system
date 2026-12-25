import 'package:base_design_system_example/kitchen/kitchen_copy.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

void main() {
  const english = EnglishKitchenCopy();
  const portuguese = PortugueseKitchenCopy();

  test('Only the farfalle sample has documented ingredient amounts', () {
    for (final dish in Dish.all.where((dish) => dish is! Pasta)) {
      for (final count in [1, 2, 5, 24]) {
        for (int index = 0; index < 6; index++) {
          final measure = dish.measureAt(index);
          expect(measure, isNull);
          expect(english.amount(measure, count), 'Quantity not provided');
          expect(portuguese.amount(measure, count), 'Quantidade não informada');
        }
        for (final copy in [english, portuguese]) {
          final first = copy.directions(dish, count).first;
          expect(RegExp(r'[0-9]').hasMatch(first), isFalse);
          expect(first, isNot(contains(copy.unknownAmount)));
        }
      }
    }
  });

  test(
    'Farfalle scales from two servings without rounding or scaling salt',
    () {
      for (final dish in const [Pasta(), ImportedSample(9)]) {
        List<String> amounts(KitchenCopy copy, int count) => [
          for (int index = 0; index < 6; index++)
            copy.amount(dish.measureAt(index), count),
        ];
        expect(amounts(english, 1), [
          '100 g',
          '75 g',
          '1.5 tbsp',
          '15 g',
          '3 leaves',
          'To taste',
        ]);
        expect(amounts(portuguese, 2), [
          '200 g',
          '150 g',
          '3 colheres (sopa)',
          '30 g',
          '6 folhas',
          'A gosto',
        ]);
        expect(amounts(portuguese, 5), [
          '500 g',
          '375 g',
          '7,5 colheres (sopa)',
          '75 g',
          '15 folhas',
          'A gosto',
        ]);
        expect(amounts(english, 24), [
          '2400 g',
          '1800 g',
          '36 tbsp',
          '360 g',
          '72 leaves',
          'To taste',
        ]);
        expect(english.directions(dish, 5).first, contains('500 g'));
      }
    },
  );

  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} keeps the five-serving farfalle measurements in the list',
      (tester) async {
        await configurePhone(tester);
        await tester.pumpWidget(
          ExampleApplicationWidget(
            kitchenStart: const ServingSize(),
            kitchenEdition: edition,
            locale: const Locale('pt'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('400 g'), findsOneWidget);
        await pressGym(tester, find.byTooltip('+'));
        void checkQuantities() {
          expect(find.text('500 g'), findsOneWidget);
          expect(find.text('375 g'), findsOneWidget);
          expect(find.text('7,5 colheres (sopa)'), findsOneWidget);
          expect(find.text('75 g'), findsOneWidget);
          expect(find.text('15 folhas'), findsOneWidget);
          expect(find.text('A gosto'), findsOneWidget);
          expect(find.text('Quantidade não informada'), findsNothing);
        }

        checkQuantities();
        await pressGym(tester, find.text('Adicionar à lista de compras'));
        checkQuantities();
        await pressGym(tester, find.text('Sal'));
        await pressGym(tester, find.text('Adicionar 6 itens'));
        checkQuantities();
        await pressGym(tester, find.text('Pesto'));
        expect(find.text('1 de 6'), findsOneWidget);
        await pressGym(tester, find.text('Por receita'));
        checkQuantities();
        expect(find.text('1 de 6'), findsOneWidget);
      },
    );

    for (final language in ['pt', 'en']) {
      final pt = language == 'pt';
      final berry = pt ? 'Mirtilo' : 'Blueberry';
      final unknown = pt ? 'Quantidade não informada' : 'Quantity not provided';
      final list = pt ? 'Adicionar à lista de compras' : 'Add to grocery list';
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language ${brightness.name} $scale keeps unknown units through shopping',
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
                  initialBrightness: brightness,
                  locale: Locale(language),
                ),
              );
              await tester.pumpAndSettle();
              final row = find.ancestor(
                of: find.text(berry),
                matching: find.byType(IngredientWidget),
              );
              Future<void> checkBerry(int portions, bool checked) async {
                await tester.ensureVisible(row);
                await tester.pumpAndSettle();
                expect(tester.widget<IngredientWidget>(row).portions, portions);
                expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
                expect(
                  find.descendant(of: row, matching: find.text(unknown)),
                  findsOneWidget,
                );
                expect(
                  tester.getSemantics(row),
                  isSemantics(
                    label: '$berry, $unknown',
                    hasCheckedState: true,
                    isChecked: checked,
                    hasTapAction: true,
                  ),
                );
                expect(
                  find.textContaining(pt ? 'folhas' : 'leaves'),
                  findsNothing,
                );
                expect(tester.takeException(), isNull);
              }

              await pressGym(
                tester,
                find.text(pt ? 'Panquecas com frutas' : 'Berry pancakes'),
              );
              await checkBerry(2, false);
              await pressGym(tester, find.text(berry));
              await checkBerry(2, true);
              await pressGym(
                tester,
                find.textContaining(pt ? '2 porções' : '2 servings'),
              );
              await pressGym(tester, find.byTooltip('+'));
              await checkBerry(3, true);
              await pressGym(tester, find.text(list));
              await checkBerry(3, true);
              await pressGym(
                tester,
                find.text(pt ? 'Adicionar 5 itens' : 'Add 5 items'),
              );
              await checkBerry(3, false);
              await pressGym(tester, find.text(berry));
              await checkBerry(3, true);
              expect(find.text(pt ? '1 de 5' : '1 of 5'), findsOneWidget);
              await pressGym(tester, find.byTooltip(list));
              await pressGym(tester, find.text(pt ? 'Sal' : 'Salt'));
              await pressGym(tester, find.byType(CloseButton));
              await checkBerry(3, true);
              expect(find.text(pt ? '1 de 5' : '1 of 5'), findsOneWidget);
              await pressGym(
                tester,
                find.text(pt ? 'Por receita' : 'By recipe'),
              );
              await checkBerry(3, true);
            },
          );
        }
      }
    }
  }
}
