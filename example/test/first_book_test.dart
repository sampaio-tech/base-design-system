import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_intro_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;

KitchenIntroWidget introduction(WidgetTester tester) =>
    tester.widget<KitchenIntroWidget>(find.byType(KitchenIntroWidget));

void main() {
  test('undo preserves the renamed book, order and other memberships', () {
    final initial = RecipeShelf.sample(const ['A', 'B', 'C', 'D', 'E', 'F']);
    const salmon = Salmon();
    const mushrooms = Mushrooms();
    for (final index in [0, 4]) {
      expect(FirstBookSelection(index).change(initial, salmon), isNull);
      expect(FirstBookSelection(index).change(initial, mushrooms), isNull);
    }
    final original = initial.books.last;
    final first = const FirstBookSelection(5).change(initial, salmon)!;
    final second = first.selection.change(first.shelf, mushrooms)!;
    expect(second.shelf.books.last.count, 12);
    final renamed = second.shelf.replace(
      5,
      second.shelf.books.last.rename('Dinner'),
    );
    final undo = second.selection.change(renamed, salmon)!;
    expect(undo.shelf.books.last.items, [mushrooms, ...original.items]);
    expect(undo.shelf.books.last.count, 11);
    final done = undo.selection.change(undo.shelf, mushrooms)!;
    expect(done.shelf.books.last.title, 'Dinner');
    expect(done.shelf.books.last.count, 10);
    expect(done.shelf.books.last.items, original.items);
    expect(done.selection.additions, isEmpty);
    for (int index = 0; index < 5; index++) {
      expect(done.shelf.books[index], same(initial.books[index]));
    }
  });

  testWidgets('edition changes discard drafts and invalidate old actions', (
    tester,
  ) async {
    await configurePhone(tester);
    await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
    await tester.pumpAndSettle();
    KitchenIntroWidget? previous;
    for (final edition in KitchenEdition.values) {
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(PageStorageKey(edition.key)),
          matching: find.text('All screens'),
        ),
      );
      await pressGym(tester, find.byKey(ValueKey('${edition.key}/screen/6')));
      await pressGym(tester, find.text('Favorites'));
      final draft = introduction(tester);
      expect(draft.book.count, 10);
      await pressGym(tester, find.byTooltip('Reset entry screen'));
      expect(introduction(tester).book.title, 'Quick dinners');
      draft.onChoice(2);
      await tester.pumpAndSettle();
      expect(introduction(tester).book.count, 12);
      await pressGym(tester, find.text('Favorites'));
      expect(introduction(tester).book.count, 10);
      await pressGym(tester, find.text('Create my book'));
      previous?.changeSuggestion(const Mushrooms());
      await tester.pumpAndSettle();
      expect(introduction(tester).book.count, 11);
      await pressGym(tester, find.byTooltip('Save Salmon bowl to this book'));
      previous = introduction(tester);
      await pressGym(tester, find.byTooltip('Switch theme'));
      expect(introduction(tester).book.count, 12);
      expect(find.byTooltip('Undo adding Salmon bowl'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Flows'));
    }
  });

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} opens confirmation with both saved recipes protected',
      (tester) async {
        await configurePhone(tester);
        await tester.pumpWidget(
          ExampleApplicationWidget(
            kitchenStart: const BookCreated(),
            kitchenEdition: edition,
          ),
        );
        await tester.pumpAndSettle();
        final initial = introduction(tester);
        expect(initial.book.count, 12);
        expect(initial.additions, isEmpty);
        for (final name in ['Salmon bowl', 'Mushroom pasta']) {
          final label = '$name is already in this book';
          final marker = find.bySemanticsLabel(label);
          await tester.ensureVisible(find.text(name));
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(marker),
            isSemantics(label: label, hasTapAction: false),
          );
          await tester.tapAt(tester.getCenter(marker));
          await tester.pumpAndSettle();
        }
        initial.changeSuggestion(const Salmon());
        await tester.pumpAndSettle();
        expect(introduction(tester).book, same(initial.book));
      },
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        final compact = brightness == Brightness.dark;
        testWidgets(
          '${edition.label} first book $language $brightness isolates edits',
          (tester) async {
            await configurePhone(tester);
            tester.view.physicalSize = compact
                ? const Size(320, 568)
                : const Size(390, 844);
            if (compact) {
              tester.platformDispatcher.textScaleFactorTestValue = 1.3;
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(disableAnimations: true);
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            final key = GlobalKey();
            await tester.pumpWidget(
              RepaintBoundary(
                key: key,
                child: ExampleApplicationWidget(
                  kitchenStart: const FirstBook(),
                  kitchenEdition: edition,
                  initialBrightness: brightness,
                  locale: Locale(language),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final portuguese = language == 'pt';
            final favorite = portuguese ? 'Favoritas' : 'Favorites';
            final other = portuguese ? 'Para testar' : 'To try';
            final create = find.text(
              portuguese ? 'Criar meu livro' : 'Create my book',
            );
            final saveSalmon = find.byTooltip(
              portuguese
                  ? 'Salvar Bowl de salmão neste livro'
                  : 'Save Salmon bowl to this book',
            );
            final undoSalmon = find.byTooltip(
              portuguese
                  ? 'Desfazer inclusão de Bowl de salmão'
                  : 'Undo adding Salmon bowl',
            );
            final saveMushrooms = find.byTooltip(
              portuguese
                  ? 'Salvar Massa com cogumelos neste livro'
                  : 'Save Mushroom pasta to this book',
            );
            await pressGym(tester, find.text(favorite));
            final draft = introduction(tester);
            expect(draft.book.count, 10);
            expect(draft.book.items, isNot(contains(const Pasta())));
            await pressGym(tester, create);
            expect(introduction(tester).book.count, 11);
            expect(introduction(tester).book.items.first, const Pasta());
            expect(find.textContaining(favorite), findsOneWidget);
            final oldAdd = introduction(tester).changeSuggestion;
            await tester.ensureVisible(saveSalmon);
            await tester.pumpAndSettle();
            final addButton = find.ancestor(
              of: saveSalmon,
              matching: find.byType(IconButton),
            );
            expect(tester.getSize(addButton), const Size(48, 48));
            expect(
              tester.getSemantics(saveSalmon).rect.size,
              const Size(48, 48),
            );
            final icon = find.byIcon(Icons.add).first;
            final focus = Focus.of(tester.element(icon));
            focus.requestFocus();
            await tester.pumpAndSettle();
            expect(focus.hasFocus, isTrue);
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pumpAndSettle();
            expect(introduction(tester).book.count, 12);
            oldAdd(const Salmon());
            await tester.pumpAndSettle();
            expect(introduction(tester).book.count, 12);
            await pressGym(tester, saveMushrooms);
            expect(introduction(tester).book.count, 13);
            final oldUndo = introduction(tester).changeSuggestion;
            await tester.ensureVisible(undoSalmon);
            await tester.pumpAndSettle();
            final undoButton = find.ancestor(
              of: undoSalmon,
              matching: find.byType(IconButton),
            );
            final undoBounds = tester.getRect(undoButton);
            expect(undoBounds.size, const Size(48, 48));
            expect(
              tester.getSemantics(undoSalmon).rect.size,
              const Size(48, 48),
            );
            await tester.tapAt(
              Offset(undoBounds.right - 1, undoBounds.center.dy),
            );
            await tester.pumpAndSettle();
            oldUndo(const Salmon());
            await tester.pumpAndSettle();
            expect(introduction(tester).book.items, [
              const Mushrooms(),
              const Pasta(),
              ...draft.book.items,
            ]);
            expect(introduction(tester).book.count, 12);
            await pressGym(tester, saveSalmon);
            final latest = introduction(tester);
            expect(latest.book.count, 13);
            if (compact) {
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
            } else {
              await swipe(tester, 70, key);
              expect(introduction(tester).book, same(latest.book));
              expect(undoSalmon, findsOneWidget);
              await swipe(tester, 295, key);
            }
            expect(create, findsOneWidget);
            await pressGym(tester, find.text(other));
            await pressGym(tester, create);
            final second = introduction(tester).book;
            expect(second.title, other);
            expect(second.count, 8);
            expect(saveSalmon, findsNothing);
            expect(undoSalmon, findsNothing);
            latest.changeSuggestion(const Salmon());
            draft.onChoice(0);
            await tester.pumpAndSettle();
            expect(introduction(tester).book, same(second));
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            await pressGym(tester, find.text(favorite));
            await pressGym(tester, create);
            latest.changeSuggestion(const Salmon());
            await tester.pumpAndSettle();
            expect(introduction(tester).book, same(latest.book));
            expect(introduction(tester).additions, isEmpty);
            expect(undoSalmon, findsNothing);
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }
}
