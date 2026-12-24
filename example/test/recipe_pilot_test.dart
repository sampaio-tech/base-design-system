import 'dart:io';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_flow_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/kitchen/serving_controls_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> openRecipe(
  WidgetTester tester,
  Brightness brightness, {
  bool compact = false,
}) async {
  await configurePhone(tester);
  tester.view.physicalSize = compact
      ? const Size(320, 568)
      : const Size(390, 844);
  if (!compact) {
    tester.view.padding = const FakeViewPadding();
    tester.view.viewPadding = const FakeViewPadding();
  }
  await tester.runAsync(() async {
    for (final icon in [
      BaseIconData.back,
      BaseIconData.heart,
      BaseIconData.clock,
      BaseIconData.following,
      BaseIconData.pause,
      BaseIconData.timer,
      BaseIconData.play,
      BaseIconData.plus,
      BaseIconData.minus,
      BaseIconData.check,
    ]) {
      await SvgAssetLoader(
        icon.path,
        packageName: 'base_design_system',
      ).loadBytes(null);
    }
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
  final key = GlobalKey();
  final path = Platform.environment['SERVING_PHOTO'];
  final photo = path == null ? null : MemoryImage(File(path).readAsBytesSync());
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        kitchenStart: const DishDetail(),
        kitchenPhotos: photo == null ? null : (dish) => photo,
        locale: const Locale('pt'),
        initialBrightness: brightness,
      ),
    ),
  );
  if (photo != null) {
    final context = tester.element(find.byType(KitchenFlowWidget));
    await tester.runAsync(() async {
      await precacheImage(photo, context);
    });
  }
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final mode in Brightness.values) {
    testWidgets(
      'Keep recipe state through portions and cooking in ${mode.name}',
      (tester) async {
        final key = await openRecipe(tester, mode);
        final name = mode.name;
        final favorite = find.byType(RecipeFavoriteWidget);
        final tomato = find.byType(IngredientWidget).at(1);
        final edit = find.byType(RecipeEditWidget);
        expect(tester.getSize(edit).shortestSide, greaterThanOrEqualTo(48));
        final button = tester.widget<Text>(find.text('Começar a cozinhar'));
        expect(button.style?.fontFamily, 'RecipeAction');
        expect(button.style?.fontWeight, FontWeight.w800);
        expect(button.style?.fontSize, 18);
        await frame(tester, key, 'detail-$name');
        final press = await tester.startGesture(tester.getCenter(edit));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester
              .widget<AnimatedScale>(
                find.descendant(of: edit, matching: find.byType(AnimatedScale)),
              )
              .scale,
          lessThan(1),
        );
        await frame(tester, key, 'pressed-$name');
        await press.cancel();
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);
        await pressGym(tester, favorite);
        expect(
          tester.getSemantics(favorite),
          isSemantics(isToggled: true, hasTapAction: true),
        );
        await pressGym(tester, find.text('2 porções'));
        for (int count = 0; count < 2; count++) {
          await pressGym(tester, find.byTooltip('+'));
        }
        expect(find.text('400 g'), findsOneWidget);
        await frame(tester, key, 'portions-$name');
        await pressGym(tester, tomato);
        await pressGym(tester, find.byTooltip('+'));
        expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
        await frame(tester, key, 'selected-$name');
        await pressGym(
          tester,
          find.byTooltip(
            MaterialLocalizations.of(tester.element(edit)).backButtonTooltip,
          ),
        );
        expect(find.text('5 porções'), findsOneWidget);
        expect(find.text('500 g'), findsOneWidget);
        expect(find.text('7,5 colheres (sopa)'), findsOneWidget);
        expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
        expect(tester.getSemantics(favorite), isSemantics(isToggled: true));
        await pressGym(tester, find.text('Preparo'));
        expect(find.textContaining('500 g'), findsOneWidget);
        await frame(tester, key, 'directions-$name');
        await pressGym(tester, find.text('Ingredientes'));
        expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
        await pressGym(tester, find.text('Começar a cozinhar'));
        expect(find.textContaining('500 g'), findsOneWidget);
        expect(find.text('10:00'), findsOneWidget);
        await tester.tap(find.text('Iniciar'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.text('09:56'), findsOneWidget);
        await frame(tester, key, 'running-$name');
        await pressGym(tester, find.text('Pausar'));
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('09:56'), findsOneWidget);
        await pressGym(tester, find.text('Próxima etapa'));
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('02:00'), findsOneWidget);
        expect(find.text('Iniciar'), findsOneWidget);
        await pressGym(
          tester,
          find.byTooltip(
            MaterialLocalizations.of(
              tester.element(find.byType(ServingHeaderWidget)),
            ).closeButtonTooltip,
          ),
        );
        expect(find.text('5 porções'), findsOneWidget);
        expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
        await tester.pumpWidget(const SizedBox.shrink());
      },
      variant: ios,
    );
    testWidgets('Start the two-serving timer in ${mode.name}', (tester) async {
      final key = await openRecipe(tester, mode);
      await pressGym(tester, find.text('Começar a cozinhar'));
      expect(find.textContaining('200 g'), findsOneWidget);
      await frame(tester, key, 'ready-${mode.name}');
    }, variant: ios);
  }
  testWidgets(
    'Reach the last ingredient with large text and reduced motion while both bars stay fixed',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.7;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openRecipe(tester, Brightness.light, compact: true);
      final header = find.byType(ServingHeaderWidget),
          footer = find.byType(ServingFooterWidget);
      final top = tester.getRect(header), bottom = tester.getRect(footer);
      expect(top.top, greaterThanOrEqualTo(62));
      expect(bottom.bottom, lessThanOrEqualTo(534));
      final edit = find.byType(RecipeEditWidget);
      await tester.ensureVisible(edit);
      await tester.pumpAndSettle();
      final press = await tester.startGesture(tester.getCenter(edit));
      await tester.pump();
      expect(
        tester
            .widget<AnimatedScale>(
              find.descendant(of: edit, matching: find.byType(AnimatedScale)),
            )
            .duration,
        Duration.zero,
      );
      await press.cancel();
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Sal'));
      expect(
        tester.getSemantics(find.byType(IngredientWidget).last),
        isSemantics(isChecked: true),
      );
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      await pressGym(tester, find.text('Começar a cozinhar'));
      await pressGym(tester, find.text('Iniciar'));
      await pressGym(tester, find.text('Pausar'));
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
