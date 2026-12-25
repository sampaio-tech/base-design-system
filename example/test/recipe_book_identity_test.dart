import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/profile_widget.dart';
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

KitchenLibraryWidget library(WidgetTester tester) =>
    tester.widget<KitchenLibraryWidget>(find.byType(KitchenLibraryWidget));

final cover = find.byType(DishPhotoWidget).first;
final sheet = find.byType(BaseAdaptiveSheetWidget);
final field = find.descendant(of: sheet, matching: find.byType(TextFormField));

Future<void> changeName(WidgetTester tester, String name) async {
  await pressGym(tester, cover);
  final input = tester.widget<EditableText>(
    find.descendant(of: sheet, matching: find.byType(EditableText)),
  );
  expect(input.focusNode.hasFocus, isTrue);
  await tester.enterText(field, name);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  expect(sheet, findsNothing);
}

Future<void> review(WidgetTester tester, {bool english = true}) async {
  await pressGym(
    tester,
    find.byTooltip(english ? 'Add recipe' : 'Adicionar receita'),
  );
  for (final label
      in english
          ? ['Paste link', 'Review example', 'Choose books']
          : ['Colar link', 'Revisar exemplo', 'Escolher livros']) {
    await pressGym(tester, find.text(label));
  }
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} blank, dismissed, unchanged and obsolete book edits are inert',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const Cookbooks(),
          edition: edition,
        );
        await pressGym(tester, find.text('Quick dinners'));
        final previous = library(tester);
        final first = previous.shelf.books.first;
        final coverIcon = find.descendant(
          of: cover,
          matching: find.byIcon(Icons.restaurant_menu),
        );
        final focus = Focus.of(tester.element(coverIcon));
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
        await tester.enterText(field, '  ');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await tester.enterText(field, 'Discard');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(focus.hasFocus, isTrue);
        await changeName(tester, ' Quick dinners ');
        expect(library(tester).shelf, same(previous.shelf));
        await pressGym(tester, cover);
        previous.rename(first);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await tester.enterText(field, '  Sunday  ');
        await tester.pumpAndSettle();
        final save = find.descendant(
          of: sheet,
          matching: find.byType(FilledButton),
        );
        final staleSave = tester.widget<FilledButton>(save).onPressed!;
        await tester.tap(save);
        staleSave();
        await tester.pumpAndSettle();
        previous.rename(first);
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(library(tester).shelf.books.first.items, same(first.items));
        await swipe(tester, 310, key);
        expect(find.text('Sunday'), findsOneWidget);
        await pressGym(tester, find.text('Sunday'));
        previous.rename(library(tester).shelf.books.first);
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(library(tester).book, 0);
        expect(find.text('Sunday'), findsOneWidget);
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} identical names keep independent choices and membership',
      (tester) async {
        await launchRecipe(tester, const OpenBook(), edition: edition);
        final original = library(tester).shelf;
        await changeName(tester, 'Favorites');
        await review(tester);
        final choices = find.text('Favorites');
        expect(choices, findsNWidgets(2));
        expect(find.text('12 recipes'), findsOneWidget);
        expect(find.text('10 recipes'), findsOneWidget);
        await pressGym(tester, choices.first);
        await pressGym(tester, find.text('Save to 1 book'));
        final result = library(tester);
        expect(result.book, 5);
        expect(result.shelf.books.first.title, 'Favorites');
        expect(
          result.shelf.books.first.items,
          same(original.books.first.items),
        );
        expect(result.shelf.books.first.count, 12);
        expect(result.shelf.books.last.items, const [
          Pasta(),
          Toast(),
          Pancakes(),
          Chicken(),
        ]);
        expect(result.shelf.books.last.count, 11);
        expect(result.imports, isEmpty);
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} favorite tooltips and selection follow the renamed book',
      (tester) async {
        await launchRecipe(tester, const Cookbooks(), edition: edition);
        await pressGym(tester, find.text('Favorites'));
        await changeName(tester, 'Weekend picks');
        expect(find.byTooltip('Weekend picks'), findsNWidgets(3));
        await pressGym(tester, find.text('Grilled chicken'));
        expect(find.byTooltip('Weekend picks'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await review(tester);
        expect(find.text('Weekend picks'), findsOneWidget);
        expect(find.text('Favorites'), findsNothing);
        await pressGym(tester, find.text('Quick dinners'));
        await pressGym(tester, find.text('Save to 1 book'));
        expect(library(tester).book, 5);
        expect(library(tester).shelf.books.last.title, 'Weekend picks');
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} a sorted grid still opens the renamed third destination',
      (tester) async {
        await launchRecipe(tester, const Cookbooks(), edition: edition);
        await pressGym(tester, find.text('To try'));
        await changeName(tester, 'A collection');
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.byTooltip('Sort'));
        await pressGym(tester, find.text('A collection'));
        expect(library(tester).book, 4);
        await review(tester);
        await pressGym(tester, find.text('A collection'));
        await pressGym(tester, find.text('Quick dinners'));
        await pressGym(tester, find.text('Favorites'));
        await pressGym(tester, find.text('Save to 1 book'));
        final result = library(tester);
        expect(result.book, 4);
        expect(result.shelf.books[4].title, 'A collection');
        expect(result.shelf.books[4].items, const [
          Pasta(),
          Mushrooms(),
          Pizza(),
          Salmon(),
        ]);
        expect(result.shelf.books.map((book) => book.count), [
          12,
          8,
          6,
          14,
          8,
          10,
        ]);
      },
      variant: ios,
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language $brightness $scale destination uses the current shelf',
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
                  kitchenStart: const OpenBook(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final original = library(tester).shelf;
              final english = language == 'en';
              final name = english ? 'Dinner at home' : 'Jantar em casa';
              await changeName(tester, '  $name  ');
              expect(find.text(name), findsOneWidget);
              await review(tester, english: english);
              final choices = tester.widgetList<OptionWidget>(
                find.byType(OptionWidget),
              );
              expect(choices.map((option) => option.title), [
                name,
                english ? 'Favorites' : 'Favoritas',
                english ? 'To try' : 'Para testar',
              ]);
              expect(choices.map((option) => option.selected), [
                true,
                true,
                false,
              ]);
              expect(find.text(original.books.first.title), findsNothing);
              final label = tester.widget<Text>(find.text(name));
              expect(label.overflow, isNot(TextOverflow.ellipsis));
              await pressGym(tester, find.text(name));
              expect(
                find.text(english ? 'Save to 1 book' : 'Salvar em 1 livro'),
                findsOneWidget,
              );
              await pressGym(tester, find.text(name));
              await pressGym(tester, find.byType(BackButton));
              await pressGym(
                tester,
                find.text(english ? 'Choose books' : 'Escolher livros'),
              );
              await pressGym(
                tester,
                find.text(english ? 'Save to 2 books' : 'Salvar em 2 livros'),
              );
              final result = library(tester);
              expect(result.book, 5);
              expect(
                result.shelf.books.last.title,
                english ? 'Favorites' : 'Favoritas',
              );
              expect(result.shelf.books.first.title, name);
              expect(
                result.shelf.books.first.items,
                same(original.books.first.items),
              );
              for (final index in [1, 2, 3, 4]) {
                expect(result.shelf.books[index], same(original.books[index]));
              }
              expect(result.shelf.books.map((book) => book.count), [
                12,
                8,
                6,
                14,
                7,
                11,
              ]);
              expect(result.shelf.books.last.items.first, const Pasta());
              expect(
                result.title(const Pasta()),
                english ? 'Pesto farfalle' : 'Gravata ao pesto',
              );
              expect(result.imports, isEmpty);
              expect(tester.takeException(), isNull);
            },
            variant: ios,
          );
        }
      }
    }
  }
}
