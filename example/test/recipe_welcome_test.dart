import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

void main() {
  for (final edition in KitchenEdition.values) {
    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        for (final compact in [false, true]) {
          testWidgets(
            '${edition.label} $language $brightness compact=$compact keeps the cover and time together',
            (tester) async {
              configureGym(tester);
              if (compact) {
                tester.view.physicalSize = const Size(320, 568);
                tester.platformDispatcher.textScaleFactorTestValue = 1.4;
                tester.platformDispatcher.accessibilityFeaturesTestValue =
                    const FakeAccessibilityFeatures(disableAnimations: true);
                addTearDown(
                  tester.platformDispatcher.clearTextScaleFactorTestValue,
                );
                addTearDown(
                  tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
                );
              }
              final requested = <Dish>[];
              await tester.pumpWidget(
                ExampleApplicationWidget(
                  kitchenEdition: edition,
                  kitchenStart: const KitchenWelcome(),
                  kitchenPhotos: (dish) {
                    requested.add(dish);
                    return null;
                  },
                  initialBrightness: brightness,
                  locale: Locale(language),
                ),
              );
              await tester.pumpAndSettle();
              final english = language == 'en';
              final back = find.byType(BackButton);

              void checkCover(Dish expected, int minutes) {
                final photo = find.byType(DishPhotoWidget);
                expect(
                  tester.widget<DishPhotoWidget>(photo).dish,
                  same(expected),
                );
                expect(requested, contains(expected));
                expect(
                  find.descendant(
                    of: photo,
                    matching: find.text(
                      english ? '$minutes minutes' : '$minutes minutos',
                    ),
                  ),
                  findsOneWidget,
                );
              }

              Future<void> selectRecipe() async {
                await pressGym(
                  tester,
                  find.text(english ? 'Get started' : 'Começar'),
                );
                for (var step = 0; step < 2; step++) {
                  await pressGym(
                    tester,
                    find.text(english ? 'Continue' : 'Continuar'),
                  );
                }
                await pressGym(tester, find.text(english ? 'Skip' : 'Pular'));
              }

              Future<void> returnToCover() async {
                for (var step = 0; step < 4; step++) {
                  if (step == 3) requested.clear();
                  await pressGym(tester, back);
                }
              }

              checkCover(const Pasta(), 20);
              await selectRecipe();
              await pressGym(
                tester,
                find.text(english ? 'Grilled chicken' : 'Frango grelhado'),
              );
              await returnToCover();
              checkCover(const Chicken(), 30);
              await selectRecipe();
              final search = find.text(
                english ? 'Find another recipe' : 'Buscar outra receita',
              );
              await pressGym(tester, search);
              await pressGym(tester, find.byType(CloseButton));
              await returnToCover();
              checkCover(const Chicken(), 30);
              await selectRecipe();
              await pressGym(
                tester,
                find.text(english ? 'Salmon bowl' : 'Bowl de salmão'),
              );
              await returnToCover();
              checkCover(const Salmon(), 25);
              if (!compact) {
                await selectRecipe();
                await pressGym(tester, search);
                await pressGym(
                  tester,
                  find.text(
                    english ? 'Chickpea salad' : 'Salada de grão-de-bico',
                  ),
                );
                await returnToCover();
                checkCover(const Salad(), 15);
              }
            },
            variant: TargetPlatformVariant.only(TargetPlatform.iOS),
          );
        }
      }
    }
  }
}
