import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_library_widget.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'journey_motion_test.dart' show swipe;
import 'kitchen_motion_test.dart' show launchRecipe;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final field = find.byType(TextFormField);
  final editor = find.byType(RecipeTextEntryWidget);
  const soup = 'Sopa de abóbora';
  String draft(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} back preserves the library and stale reviews cannot save',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const DishLibrary(),
          edition: edition,
        );
        KitchenLibraryWidget library() => tester.widget<KitchenLibraryWidget>(
          find.byType(KitchenLibraryWidget),
        );
        final original = library().shelf;
        await pressGym(tester, find.text('Grilled chicken'));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        final add = find.byTooltip('Add recipe');
        await pressGym(tester, add);
        await pressGym(tester, find.text('Write recipe'));
        await tester.enterText(field, soup);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        final stale = tester.widget<RecipeTextEntryWidget>(editor);
        final review = find.text('Review example');
        await pressGym(tester, review);
        await swipe(tester, 40, key);
        expect(find.text('Choose books'), findsOneWidget);
        await swipe(tester, 315, key);
        expect(draft(tester), soup);
        await swipe(tester, 315, key);
        expect(library().shelf, same(original));
        expect(library().imports, isEmpty);
        expect(library().title(const Chicken()), 'Grilled chicken');
        await pressGym(tester, add);
        await pressGym(tester, find.text('Write recipe'));
        stale.changed('obsolete');
        stale.reviewExample();
        stale.close();
        await tester.pumpAndSettle();
        expect(draft(tester), soup);
        await tester.tap(review);
        await tester.tap(review);
        await tester.pumpAndSettle();
        expect(find.text(soup), findsNothing);
        expect(find.text('Pesto farfalle'), findsOneWidget);
        expect(find.byTooltip('Edit'), findsNothing);
        await pressGym(tester, find.text('Choose books'));
        final previous = tester
            .widget<FilledButton>(find.byType(FilledButton))
            .onPressed!;
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.text('Cancel'));
        expect(draft(tester), soup);
        await pressGym(tester, review);
        await pressGym(tester, find.text('Choose books'));
        previous();
        await tester.pumpAndSettle();
        final save = find.text('Save to 2 books');
        await tester.tap(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(library().imports, isEmpty);
        expect(library().shelf.books.map((book) => book.count), [
          12,
          8,
          6,
          14,
          7,
          11,
        ]);
        for (final index in [0, 5]) {
          expect(
            library().shelf.books[index].items.whereType<Pasta>(),
            hasLength(1),
          );
        }
      },
      variant: ios,
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language $brightness $scale keeps both sources independent of the example',
            (tester) async {
              configureGym(tester);
              if (scale > 1) {
                tester.view.physicalSize = const Size(320, 568);
                tester.platformDispatcher.textScaleFactorTestValue = scale;
                tester.platformDispatcher.accessibilityFeaturesTestValue =
                    const FakeAccessibilityFeatures(disableAnimations: true);
                addTearDown(
                  tester.platformDispatcher.clearTextScaleFactorTestValue,
                );
                addTearDown(
                  tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
                );
              }
              await tester.pumpWidget(
                ExampleApplicationWidget(
                  kitchenStart: const AddDish(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final english = language == 'en';
              final paste = find.text(english ? 'Paste text' : 'Colar texto');
              final write = find.text(
                english ? 'Write recipe' : 'Escrever receita',
              );
              final chicken = english ? 'Grilled chicken' : 'Frango grelhado';
              final choose = find.text(
                english ? 'Choose books' : 'Escolher livros',
              );
              for (final source in [paste, write]) {
                await pressGym(tester, source);
                expect(draft(tester), isEmpty);
                final text = source == paste ? soup : chicken;
                await tester.enterText(field, text);
                await tester.pumpAndSettle();
                final input = tester.widget<EditableText>(
                  find.byType(EditableText),
                );
                expect(input.focusNode.hasFocus, isTrue);
                await tester.testTextInput.receiveAction(TextInputAction.done);
                await tester.pumpAndSettle();
                expect(draft(tester), text);
                expect(find.byType(IngredientWidget), findsNothing);
                expect(find.byType(DishPhotoWidget), findsNothing);
                expect(find.byType(RecipeMethodWidget), findsNothing);
                expect(choose, findsNothing);
                expect(
                  find.textContaining(
                    english ? 'this session' : 'nesta sessão',
                  ),
                  findsOneWidget,
                );
                await pressGym(
                  tester,
                  find.text(english ? 'Review example' : 'Revisar exemplo'),
                );
                expect(find.text(text), findsNothing);
                expect(
                  find.text(english ? 'Sample recipe' : 'Receita de exemplo'),
                  findsOneWidget,
                );
                expect(
                  find.text(english ? 'Pesto farfalle' : 'Gravata ao pesto'),
                  findsOneWidget,
                );
                final rows = tester.widgetList<IngredientWidget>(
                  find.byType(IngredientWidget),
                );
                expect(rows, hasLength(6));
                for (final row in rows) {
                  expect(row.dish, const Pasta());
                  expect(row.portions, 2);
                  expect(row.toggle, isNull);
                }
                await pressGym(
                  tester,
                  find.text(english ? 'Cancel' : 'Cancelar'),
                );
                expect(draft(tester), text);
                await pressGym(tester, find.byType(CloseButton));
              }
              await pressGym(tester, paste);
              expect(draft(tester), soup);
              expect(tester.takeException(), isNull);
            },
            variant: ios,
          );
        }
      }
    }
  }
}
