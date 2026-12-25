import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_library_widget.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'journey_motion_test.dart' show swipe;
import 'kitchen_motion_test.dart' show launchRecipe;

void main() {
  const address = 'https://recipes.example.org/private?note=local';
  final field = find.byType(TextFormField);
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  test(
    'link validation distinguishes missing input from invalid addresses',
    () {
      expect(RecipeLinkInput.parse('  '), isA<EmptyRecipeLink>());
      for (final value in [
        'https://user:password@example.org/',
        'https://@example.org/',
        'https://no..host',
        'https://example.org:99999',
        'https://example.org:/',
        'https://example.org/%xy',
        'https://-recipe.org',
        'file:///example.org',
      ]) {
        expect(RecipeLinkInput.parse(value), isA<InvalidRecipeLink>());
      }
      final accepted =
          RecipeLinkInput.parse('  HTTP://Food.Example.org:8080/a  ')
              as AcceptedRecipeLink;
      expect(accepted.host, 'food.example.org');
    },
  );

  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} stale sample cannot save after cancelling and reopening',
      (tester) async {
        await launchRecipe(tester, const ImportLink(), edition: edition);
        await pressGym(tester, find.text('Review example'));
        await pressGym(tester, find.text('Choose books'));
        final previous = tester
            .widget<FilledButton>(find.byType(FilledButton))
            .onPressed!;
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.text('Cancel'));
        await pressGym(tester, find.text('Review example'));
        await pressGym(tester, find.text('Choose books'));
        previous();
        await tester.pumpAndSettle();
        expect(find.text('Save to 2 books'), findsOneWidget);
        expect(find.byType(KitchenLibraryWidget), findsNothing);
        await pressGym(tester, find.text('Save to 2 books'));
        final library = tester.widget<KitchenLibraryWidget>(
          find.byType(KitchenLibraryWidget),
        );
        expect(library.imports, isEmpty);
        expect(library.shelf.books.map((book) => book.count), [
          12,
          8,
          6,
          14,
          7,
          11,
        ]);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      '${edition.label} link keyboard focus returns on short and full pull or system back',
      (tester) async {
        await launchRecipe(tester, const ImportLink(), edition: edition);
        await tester.enterText(field, address);
        await tester.pumpAndSettle();
        final button = find.text('Review link');
        final focus = Focus.of(tester.element(button));
        focus.requestFocus();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        Future<void> pull(double distance) async {
          final drag = await tester.startGesture(
            tester.getTopLeft(sheet) + const Offset(196, 7),
          );
          await drag.moveBy(const Offset(0, 24));
          await tester.pump();
          await drag.moveBy(Offset(0, distance));
          await tester.pump(const Duration(milliseconds: 340));
          await drag.up();
          await tester.pumpAndSettle();
        }

        await pull(20);
        expect(sheet, findsOneWidget);
        await pull(340);
        expect(sheet, findsNothing);
        expect(find.text(address), findsOneWidget);
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(find.text(address), findsOneWidget);
        expect(focus.hasFocus, isTrue);
        final action = tester
            .widget<FilledButton>(find.byType(FilledButton))
            .onPressed!;
        action();
        action();
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await pressGym(tester, find.text('Cancel'));
        expect(sheet, findsNothing);
        expect(focus.hasFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
    testWidgets(
      '${edition.label} dismisses review without deriving a recipe or saving',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const Cookbooks(),
          edition: edition,
        );
        await pressGym(tester, find.byTooltip('Add recipe'));
        await pressGym(tester, find.text('Paste link'));
        await tester.enterText(field, address);
        await tester.pumpAndSettle();
        expect(find.text('Pesto farfalle'), findsNothing);
        expect(find.byType(DishPhotoWidget), findsNothing);
        await pressGym(tester, find.text('Review link'));
        expect(find.text('recipes.example.org'), findsOneWidget);
        expect(
          find.descendant(of: sheet, matching: find.textContaining('private')),
          findsNothing,
        );
        final drag = await tester.startGesture(
          tester.getTopLeft(sheet) + const Offset(196, 7),
        );
        await drag.moveBy(const Offset(0, 24));
        await tester.pump();
        await drag.moveBy(const Offset(0, 340));
        await tester.pump(const Duration(milliseconds: 340));
        await drag.up();
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(find.text(address), findsOneWidget);
        await pressGym(tester, find.text('Review link'));
        await pressGym(tester, find.text('Review example'));
        await pressGym(tester, find.text('Choose books'));
        await pressGym(tester, find.text('To try'));
        await swipe(tester, 65, key);
        expect(find.text('Save to 3 books'), findsOneWidget);
        await swipe(tester, 295, key);
        await pressGym(tester, find.text('Choose books'));
        expect(find.text('Save to 3 books'), findsOneWidget);
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.text('Cancel'));
        expect(find.text(address), findsOneWidget);
        await pressGym(tester, find.byType(CloseButton));
        final library = tester.widget<KitchenLibraryWidget>(
          find.byType(KitchenLibraryWidget),
        );
        expect(library.imports, isEmpty);
        expect(library.shelf.books.map((book) => book.count), [
          12,
          8,
          6,
          14,
          7,
          10,
        ]);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      '${edition.label} commits the sample once without a URL record',
      (tester) async {
        await launchRecipe(tester, const ImportLink(), edition: edition);
        await tester.enterText(field, address);
        await tester.pumpAndSettle();
        await pressGym(tester, find.text('Review link'));
        await pressGym(tester, find.text('Review example'));
        expect(find.text('Sample recipe'), findsOneWidget);
        await pressGym(tester, find.text('Choose books'));
        final save = find.text('Save to 2 books');
        await tester.tap(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        final library = tester.widget<KitchenLibraryWidget>(
          find.byType(KitchenLibraryWidget),
        );
        expect(library.imports, isEmpty);
        expect(library.shelf.books.map((book) => book.count), [
          12,
          8,
          6,
          14,
          7,
          11,
        ]);
        for (final index in [0, 5]) {
          expect(
            library.shelf.books[index].items.whereType<Pasta>(),
            hasLength(1),
          );
        }
        expect(find.textContaining('recipes.example.org'), findsNothing);
      },
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        testWidgets(
          '${edition.label} $language $brightness compact link entry is local',
          (tester) async {
            configureGym(tester);
            tester.view.physicalSize = const Size(320, 568);
            tester.platformDispatcher.textScaleFactorTestValue = 1.3;
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            await tester.pumpWidget(
              ExampleApplicationWidget(
                kitchenStart: const ImportLink(),
                kitchenEdition: edition,
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final english = language == 'en';
            final sample = find.text(
              english ? 'Review example' : 'Revisar exemplo',
            );
            final review = find.text(english ? 'Review link' : 'Conferir link');
            expect(sample, findsOneWidget);
            await pressGym(tester, field);
            await tester.enterText(field, 'oops');
            await tester.pumpAndSettle();
            expect(sample, findsNothing);
            expect(find.textContaining('https://.'), findsOneWidget);
            expect(
              tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
              isNull,
            );
            expect(find.byType(DishPhotoWidget), findsNothing);
            await tester.enterText(field, address);
            tester.view.viewInsets = const FakeViewPadding(bottom: 210);
            await tester.pumpAndSettle();
            expect(tester.getBottomLeft(review).dy, lessThanOrEqualTo(358));
            await tester.testTextInput.receiveAction(TextInputAction.done);
            tester.view.resetViewInsets();
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<EditableText>(find.byType(EditableText))
                  .focusNode
                  .hasFocus,
              isFalse,
            );
            expect(sheet, findsNothing);
            expect(
              find.text(
                english
                    ? 'Valid format. No recipe was imported.'
                    : 'Formato válido. Nenhuma receita foi importada.',
              ),
              findsOneWidget,
            );
            await pressGym(tester, review);
            await pressGym(tester, find.text(english ? 'Cancel' : 'Cancelar'));
            expect(find.text(address), findsOneWidget);
            await tester.enterText(field, '');
            await tester.pumpAndSettle();
            await pressGym(tester, sample);
            expect(
              find.text(english ? 'Choose books' : 'Escolher livros'),
              findsOneWidget,
            );
            await pressGym(tester, find.text(english ? 'Cancel' : 'Cancelar'));
            expect(sample, findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
