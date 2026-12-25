import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_library_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'journey_motion_test.dart' show swipe;
import 'kitchen_motion_test.dart' show launchRecipe;

void verifyBooks(WidgetTester tester, String title, {bool extra = false}) {
  final library = tester.widget<KitchenLibraryWidget>(
    find.byType(KitchenLibraryWidget),
  );
  expect(library.imports, isEmpty);
  expect(library.book, 0);
  expect(library.title(const Pasta()), title);
  final books = library.shelf.books;
  expect(books.map((book) => book.count), [12, 8, 6, 14, extra ? 8 : 7, 11]);
  expect(books.first.items, const [
    Pasta(),
    Salmon(),
    Mushrooms(),
    Chicken(),
    Rice(),
  ]);
  expect(books[2].items, const [Salad(), Pasta(), Rice()]);
  expect(books[4].items, [
    if (extra) const Pasta(),
    const Mushrooms(),
    const Pizza(),
    const Salmon(),
  ]);
  expect(books.last.items, const [Pasta(), Toast(), Pancakes(), Chicken()]);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final field = find.byType(TextFormField);
  final pencil = find.byTooltip('Edit');
  final bring = find.text('Import recipe');
  final submit = find.text('Save to 2 books');
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  final confirm = find.descendant(
    of: sheet,
    matching: find.byType(FilledButton),
  );
  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} review without opening the editor reuses the recipe',
      (tester) async {
        await launchRecipe(tester, const ImportPreview(), edition: edition);
        await pressGym(tester, bring);
        await pressGym(tester, submit);
        verifyBooks(tester, 'Pesto farfalle');
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} title draft survives a swipe and stale actions cannot save',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const ImportPreview(),
          edition: edition,
        );
        final focus = Focus.of(
          tester.element(find.byIcon(Icons.edit_outlined)),
        );
        focus.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        for (final distance in [20.0, 400.0]) {
          final drag = await tester.startGesture(
            tester.getTopLeft(sheet) + const Offset(196, 7),
          );
          await drag.moveBy(const Offset(0, 24));
          await tester.pump();
          await drag.moveBy(Offset(0, distance));
          await tester.pump(const Duration(milliseconds: 340));
          await drag.up();
          await tester.pumpAndSettle();
          expect(sheet, distance < 100 ? findsOneWidget : findsNothing);
        }
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await tester.enterText(field, '    ');
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
        await tester.enterText(field, 'Discard this');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Pesto farfalle'), findsOneWidget);
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, pencil);
        await tester.enterText(field, '  My pasta  ');
        await pressGym(tester, confirm);
        await pressGym(tester, bring);
        final old = tester
            .widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget))
            .onPressed!;
        await swipe(tester, 310, key);
        expect(find.text('My pasta'), findsOneWidget);
        await pressGym(tester, bring);
        old();
        await tester.pumpAndSettle();
        expect(submit, findsOneWidget);
        await pressGym(tester, find.text('My pasta'));
        await tester.enterText(field, 'Do not use');
        await pressGym(
          tester,
          find.descendant(of: sheet, matching: find.byType(TextButton)),
        );
        expect(find.text('My pasta'), findsOneWidget);
        final beforeToggle = tester
            .widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget))
            .onPressed!;
        await pressGym(tester, find.text('To try'));
        beforeToggle();
        await tester.pumpAndSettle();
        await pressGym(tester, find.text('Save to 3 books'));
        verifyBooks(tester, 'My pasta', extra: true);
        expect(
          tester
              .widget<KitchenLibraryWidget>(find.byType(KitchenLibraryWidget))
              .title(const Chicken()),
          'Grilled chicken',
        );
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} direct destination can rename then restore its original title',
      (tester) async {
        await launchRecipe(tester, const SaveDish(), edition: edition);
        await pressGym(tester, find.text('Pesto farfalle'));
        await tester.enterText(field, 'New name');
        await pressGym(tester, confirm);
        await pressGym(tester, find.text('New name'));
        await tester.enterText(field, ' Pesto farfalle ');
        await pressGym(tester, confirm);
        await pressGym(tester, submit);
        verifyBooks(tester, 'Pesto farfalle');
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} a matching display name never merges recipe identities',
      (tester) async {
        await launchRecipe(tester, const SaveDish(), edition: edition);
        await pressGym(tester, find.text('Pesto farfalle'));
        await tester.enterText(field, 'Grilled chicken');
        await pressGym(tester, confirm);
        await pressGym(tester, submit);
        verifyBooks(tester, 'Grilled chicken');
        final library = tester.widget<KitchenLibraryWidget>(
          find.byType(KitchenLibraryWidget),
        );
        expect(library.title(const Chicken()), 'Grilled chicken');
        expect(library.title(const Salmon()), 'Salmon bowl');
      },
      variant: ios,
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language $brightness $scale unchanged title keeps identity',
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
                  kitchenStart: const ImportPreview(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final english = language == 'en';
              final title = english ? 'Pesto farfalle' : 'Gravata ao pesto';
              await pressGym(
                tester,
                find.byTooltip(english ? 'Edit' : 'Editar'),
              );
              final input = tester.widget<EditableText>(
                find.byType(EditableText),
              );
              expect(input.controller.text, title);
              expect(input.focusNode.hasFocus, isTrue);
              if (scale == 1) {
                await pressGym(tester, confirm);
              } else {
                await tester.enterText(field, '  $title  ');
                await tester.testTextInput.receiveAction(TextInputAction.done);
                await tester.pumpAndSettle();
              }
              expect(sheet, findsNothing);
              await pressGym(
                tester,
                english ? bring : find.text('Importar receita'),
              );
              final save = english ? submit : find.text('Salvar em 2 livros');
              expect(save.hitTestable(), findsOneWidget);
              await tester.tap(save);
              await tester.tap(save);
              await tester.pumpAndSettle();
              verifyBooks(tester, title);
              expect(tester.takeException(), isNull);
            },
            variant: ios,
          );
        }
      }
    }
  }
}
