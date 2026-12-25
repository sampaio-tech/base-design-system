import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> launchRecipe(
  WidgetTester tester,
  KitchenStage initial, {
  Brightness brightness = Brightness.dark,
  KitchenEdition edition = const KitchenRevision(),
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        kitchenStart: initial,
        kitchenEdition: edition,
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  Future<void> pull(WidgetTester tester, double distance) async {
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

  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} keeps recipe portions on a cancelled swipe and pops the correct page',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const DishDetail(),
          edition: edition,
        );
        await tester.tap(find.textContaining('Home kitchen'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 125));
        expect(tester.getCenter(find.byTooltip('+')).dx, greaterThan(350));
        await frame(tester, key, 'forward');
        await tester.pumpAndSettle();
        await pressGym(tester, find.byTooltip('+'));
        expect(find.text('300 g'), findsOneWidget);
        await swipe(tester, 95, key);
        expect(find.text('300 g'), findsOneWidget);
        await swipe(tester, 295, key);
        expect(find.text('Start cooking'), findsOneWidget);
        expect(find.text('300 g'), findsOneWidget);
      },
      variant: ios,
    );
    testWidgets(
      '${edition.label} can pull to cancel or dismiss the nested add sheet and reopen it',
      (tester) async {
        final key = await launchRecipe(
          tester,
          const Cookbooks(),
          edition: edition,
          brightness: Brightness.light,
        );
        await pressGym(tester, find.byTooltip('Add recipe'));
        expect(sheet, findsOneWidget);
        await frame(tester, key, 'sheet');
        await pull(tester, 20);
        expect(sheet, findsOneWidget);
        await pull(tester, 325);
        expect(sheet, findsNothing);
        expect(find.byType(KitchenTabsWidget), findsOneWidget);
        await pressGym(tester, find.byTooltip('Add recipe'));
        await pressGym(tester, find.text('Paste link'));
        expect(find.text('Review example'), findsOneWidget);
        await swipe(tester, 295, key);
        expect(find.byType(KitchenTabsWidget), findsOneWidget);
        expect(sheet, findsNothing);
      },
      variant: ios,
    );
  }
  testWidgets(
    'book editor cancels and validates a name with a compact keyboard',
    (tester) async {
      await launchRecipe(tester, const OpenBook());
      final cover = find.byType(DishPhotoWidget).first;
      await pressGym(tester, cover);
      await tester.enterText(find.byType(TextFormField).last, 'Draft');
      await pull(tester, 290);
      expect(find.text('Quick dinners'), findsOneWidget);
      await pressGym(tester, cover);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      for (final value in ['   ', 'Dinner party']) {
        await tester.enterText(find.byType(TextFormField).last, value);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(sheet, value.trim().isEmpty ? findsOneWidget : findsNothing);
      }
      expect(find.text('Dinner party'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'a meal picker cancels and commits changes while the dock and generation button stay fixed',
    (tester) async {
      await launchRecipe(tester, const MealWeek());
      await pressGym(tester, find.byTooltip('Dinner'));
      await pull(tester, 640);
      expect(sheet, findsNothing);
      expect(find.text('Pesto farfalle'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Dinner'));
      await pressGym(tester, find.text('Grilled chicken').last);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final header = find.text('Weekly plan'),
          footer = find.text('Generate grocery list'),
          dock = find.byType(KitchenTabsWidget);
      final top = tester.getRect(header),
          bottom = tester.getRect(footer),
          bar = tester.getRect(dock);
      await tester.ensureVisible(find.text('Grilled chicken'));
      await tester.pumpAndSettle();
      expect(find.text('Grilled chicken').hitTestable(), findsOneWidget);
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(tester.getRect(dock), bar);
      await pressGym(tester, footer);
      await pressGym(tester, find.byKey(const ValueKey((0, 2))));
      expect(find.text('Grilled chicken'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'cooking pauses on interruption and interactive back traverses steps',
    (tester) async {
      final key = await launchRecipe(tester, const DishDetail());
      await pressGym(tester, find.text('Start cooking'));
      await pressGym(tester, find.text('Start'));
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('09:55'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 8));
      expect(find.text('09:55'), findsOneWidget);
      await pressGym(tester, find.text('Next step'));
      await swipe(tester, 295, key);
      expect(find.text('10:00'), findsOneWidget);
      await swipe(tester, 295, key);
      expect(find.text('Start cooking'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'ingredient selection animates with a reversible state and exposes its check',
    (tester) async {
      await launchRecipe(tester, const DishDetail());
      final row = find.byType(IngredientWidget).first;
      await tester.tap(row);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));
      expect(tester.widget<IngredientWidget>(row).checked, isTrue);
      expect(
        tester.getSemantics(row),
        isSemantics(isChecked: true, hasTapAction: true),
      );
      expect(
        tester
            .widget<FadeTransition>(
              find
                  .descendant(of: row, matching: find.byType(FadeTransition))
                  .first,
            )
            .opacity
            .value,
        inExclusiveRange(0.0, 1.0),
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.widget<IngredientWidget>(row).checked, isFalse);
    },
    variant: ios,
  );
  testWidgets('reduced motion updates a grocery row immediately', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await launchRecipe(tester, const GrocerySelection());
    final row = find.byType(IngredientWidget).first;
    await tester.tap(row);
    await tester.pump();
    expect(
      tester
          .widget<AnimatedSwitcher>(
            find.descendant(of: row, matching: find.byType(AnimatedSwitcher)),
          )
          .duration,
      Duration.zero,
    );
    expect(tester.widget<IngredientWidget>(row).checked, isFalse);
  });

  testWidgets(
    'gallery theme and reset remain available above a nested recipe route',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.byKey(
          const ValueKey<(KitchenEdition, KitchenStage)>((
            KitchenRevision(),
            AddDish(),
          )),
        ),
      );
      expect(sheet, findsOneWidget);
      final initial = Theme.of(tester.element(sheet)).brightness;
      await pressGym(tester, find.byTooltip('Switch theme'));
      expect(Theme.of(tester.element(sheet)).brightness, isNot(initial));
      await pressGym(tester, find.text('Paste link'));
      await tester.enterText(find.byType(TextFormField), 'invalid');
      await tester.pumpAndSettle();
      await pressGym(tester, find.byTooltip('Reset entry screen'));
      expect(sheet, findsOneWidget);
      expect(find.text('invalid'), findsNothing);
      await pressGym(tester, find.byTooltip('Flows'));
      expect(sheet, findsNothing);
      expect(find.text('ReciMe v2'), findsOneWidget);
    },
    variant: ios,
  );

  for (final edition in KitchenEdition.values) {
    testWidgets(
      '${edition.label} uses contrasting sign-in surfaces on dark backgrounds',
      (tester) async {
        await launchRecipe(tester, const KitchenAccount(), edition: edition);
        for (final label in ['Continue with Apple', 'Continue with Google']) {
          final button = find.widgetWithText(BasePressButtonWidget, label);
          final style = tester.widget<BasePressButtonWidget>(button).style!;
          final background = style.backgroundColor!.resolve({})!,
              foreground = style.foregroundColor!.resolve({})!;
          expect(
            background.computeLuminance(),
            label.endsWith('Apple') ? greaterThan(.95) : lessThan(.05),
          );
          expect(
            (foreground.computeLuminance() - background.computeLuminance())
                .abs(),
            greaterThan(.85),
          );
        }
        await pressGym(tester, find.text('Continue with Apple'));
        expect(find.textContaining('Local preview'), findsOneWidget);
      },
      variant: ios,
    );
  }
}
