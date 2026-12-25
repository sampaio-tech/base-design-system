import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_copy.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, frame;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final stage in const <KitchenStage>[
    DishDetail(),
    ServingSize(),
    GrocerySelection(),
    GroceryList(),
    ImportPreview(),
  ]) {
    testWidgets('ingredient accessibility in ${stage.runtimeType}', (
      tester,
    ) async {
      await configurePhone(tester);
      await tester.pumpWidget(ExampleApplicationWidget(kitchenStart: stage));
      await tester.pumpAndSettle();
      final row = find.byType(IngredientWidget).first;
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      final enabled = stage is! ImportPreview;
      final before = tester.widget<IngredientWidget>(row).checked;
      final node = tester.getSemantics(row);
      expect(node.childrenCount, 0);
      expect(
        node,
        isSemantics(
          hasEnabledState: true,
          isEnabled: enabled,
          hasCheckedState: true,
          isChecked: before,
          hasTapAction: enabled,
        ),
      );
      final target = find.semantics.byLabel(node.label);
      expect(target, findsOneWidget);
      if (enabled) {
        tester.semantics.tap(target);
      } else {
        await tester.tap(row, warnIfMissed: false);
      }
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(row),
        isSemantics(isChecked: enabled ? !before : before),
      );
    }, variant: ios);
  }
  test(
    'sample dishes group all six ingredients exactly once and localize remaining counts',
    () {
      const portuguese = PortugueseKitchenCopy(),
          english = EnglishKitchenCopy();
      for (final dish in Dish.all) {
        final indices = List.generate(
          portuguese.ingredientsFor(dish).length,
          (i) => i,
        );
        final batch = GroceryBatch(dish, 2, indices.toSet(), const {});
        expect(
          batch.sections.expand((group) => group.indices),
          unorderedEquals(indices),
        );
      }
      const chicken = GroceryBatch(Chicken(), 2, {0, 1, 2, 3, 4, 5}, {});
      expect(
        chicken.sections
            .singleWhere((group) => group.aisle is ProduceAisle)
            .indices,
        [1, 3, 4],
      );
      expect(
        chicken.sections
            .singleWhere((group) => group.aisle is MeatAndFishAisle)
            .indices,
        [0],
      );
      expect(
        chicken.sections
            .singleWhere((group) => group.aisle is PantryAisle)
            .indices,
        [2, 5],
      );
      expect(
        portuguese.missing(1, chicken.dish, 'Frango grelhado'),
        'Falta 1 item para o frango grelhado.',
      );
      expect(
        portuguese.missing(2, const Pancakes(), 'Panquecas com frutas'),
        'Faltam 2 itens para as panquecas com frutas.',
      );
      expect(
        portuguese.missing(3, const Pasta(), 'Gravata ao pesto'),
        'Faltam 3 itens para a gravata ao pesto.',
      );
      expect(
        english.missing(1, chicken.dish, 'Grilled chicken'),
        '1 item left for grilled chicken.',
      );
      expect(
        english.missing(0, chicken.dish, 'Grilled chicken'),
        'Shopping list complete.',
      );
    },
  );
  testWidgets(
    'Portuguese chicken shopping uses accessible controls from planning to completion',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const ExampleApplicationWidget(
            kitchenStart: MealWeek(),
            locale: Locale('pt'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.byTooltip('Jantar'));
      await pressGym(tester, find.text('Frango grelhado').last);
      await pressGym(tester, find.text('Gerar lista de compras'));
      await pressGym(tester, find.byKey(const ValueKey((0, 2))));
      expect(find.text('Adicionar 5 itens'), findsOneWidget);
      await tester.ensureVisible(find.text('Sal'));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Sal, A gosto'), findsNothing);
      tester.semantics.tap(
        find.semantics.byLabel('Sal, Quantidade não informada'),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Adicionar 6 itens'));
      expect(
        find.text('Faltam 6 itens para o frango grelhado.'),
        findsOneWidget,
      );
      expect(find.text('Laticínios'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Alho')).dy,
        lessThan(tester.getTopLeft(find.text('Mercearia')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Frango')).dy,
        greaterThan(tester.getTopLeft(find.text('Carnes e peixes')).dy),
      );
      await tester.ensureVisible(find.text('Limão'));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Limão, 150 g'), findsNothing);
      tester.semantics.tap(
        find.semantics.byLabel('Limão, Quantidade não informada'),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 de 6'), findsOneWidget);
      await frame(tester, key, 'chicken');
    },
    variant: ios,
  );
}
