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
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  final grid = find.byType(DishGridWidget);
  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} lesson keeps the selection across pulls, back and preview',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const ImportLesson(),
          edition: edition,
        );
        await pressGym(tester, find.text('Skip'));
        await pressGym(tester, find.text('Grilled chicken'));
        await pressGym(tester, find.byType(BackButton));
        final attempt = find.text('Try it');
        final focus = Focus.of(tester.element(attempt));
        focus.requestFocus();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        expect(find.text('Sample recipe'), findsOneWidget);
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
        expect(attempt, findsOneWidget);
        expect(focus.hasFocus, isTrue);
        await pressGym(tester, find.text('Video recipe'));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        if (edition is KitchenRevision) {
          for (final provider in ['Instagram', 'TikTok']) {
            await pressGym(tester, find.text(provider));
            expect(find.text('Sample recipe'), findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
          }
        }
        await pressGym(tester, attempt);
        await pressGym(tester, find.text('Review example'));
        expect(find.text('Pesto farfalle'), findsOneWidget);
        expect(find.text('Import recipe'), findsNothing);
        await swipe(tester, 40, key);
        expect(find.text('Choose books'), findsOneWidget);
        await swipe(tester, 325, key);
        await pressGym(tester, find.text('Skip'));
        expect(tester.widget<DishGridWidget>(grid).selected, const Chicken());
      },
      variant: ios,
    );

    testWidgets(
      '${edition.label} only the current explicit save adds the local sample',
      (tester) async {
        await launchRecipe(tester, const ImportLesson(), edition: edition);
        await pressGym(tester, find.text('Review the ingredients and save.'));
        await pressGym(tester, find.text('Choose books'));
        final stale = tester
            .widget<FilledButton>(find.byType(FilledButton))
            .onPressed!;
        await pressGym(tester, find.text('Favorites'));
        expect(find.text('Save to 1 book'), findsOneWidget);
        await pressGym(tester, find.byType(BackButton));
        await pressGym(tester, find.text('Cancel'));
        await pressGym(tester, find.text('Try it'));
        await pressGym(tester, find.text('Review example'));
        await pressGym(tester, find.text('Choose books'));
        stale();
        await tester.pumpAndSettle();
        final save = find.text('Save to 2 books');
        expect(save, findsOneWidget);
        expect(find.byType(KitchenLibraryWidget), findsNothing);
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
      },
      variant: ios,
    );

    for (final language in ['en', 'pt']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language $brightness $scale skips without adopting the sample',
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
                  kitchenStart: const ImportLesson(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final english = language == 'en';
              final skip = find.text(english ? 'Skip' : 'Pular');
              await pressGym(tester, skip);
              expect(sheet, findsNothing);
              await pressGym(
                tester,
                find.text(english ? 'Salmon bowl' : 'Bowl de salmão'),
              );
              await pressGym(tester, find.byType(BackButton));
              await pressGym(
                tester,
                find.text(english ? 'Try it' : 'Experimentar'),
              );
              expect(sheet, findsOneWidget);
              await pressGym(
                tester,
                find.text(english ? 'Review example' : 'Revisar exemplo'),
              );
              expect(
                find.text(english ? 'Sample recipe' : 'Receita de exemplo'),
                findsOneWidget,
              );
              await pressGym(
                tester,
                find.text(english ? 'Cancel' : 'Cancelar'),
              );
              await pressGym(tester, skip);
              expect(
                tester.widget<DishGridWidget>(grid).selected,
                const Salmon(),
              );
              expect(find.byType(KitchenLibraryWidget), findsNothing);
            },
            variant: ios,
          );
        }
      }
    }
  }
}
