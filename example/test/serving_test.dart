import 'dart:io';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_flow_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_method_widget.dart';
import 'package:base_design_system_example/kitchen/serving_controls_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame;
import 'gym_flow_test.dart' show pressGym;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final brightness in Brightness.values) {
    testWidgets('Scale ingredients and select tomato in ${brightness.name}', (
      tester,
    ) async {
      await configurePhone(tester);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.padding = const FakeViewPadding();
      tester.view.viewPadding = const FakeViewPadding();
      final key = GlobalKey();
      final path = Platform.environment['SERVING_PHOTO'];
      final photo = path == null
          ? null
          : MemoryImage(File(path).readAsBytesSync());
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ExampleApplicationWidget(
            kitchenStart: const ServingSize(),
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
      expect(find.text('400 g'), findsOneWidget);
      expect(find.text('300 g'), findsOneWidget);
      expect(find.byType(IngredientSpotWidget), findsNWidgets(6));
      await frame(tester, key, 'serving-${brightness.name}-4');
      final tomato = find.byType(IngredientWidget).at(1);
      await pressGym(tester, find.byTooltip('+'));
      expect(find.text('500 g'), findsOneWidget);
      expect(find.text('375 g'), findsOneWidget);
      expect(find.text('7,5 colheres (sopa)'), findsOneWidget);
      expect(
        tester.getSemantics(tomato),
        isSemantics(isEnabled: true, isChecked: false, hasTapAction: true),
      );
      tester.semantics.tap(find.semantics.byLabel('Tomate-cereja, 375 g'));
      await tester.pumpAndSettle();
      expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
      await frame(tester, key, 'serving-${brightness.name}-5');
      await pressGym(tester, find.byTooltip('−'));
      expect(tester.getSemantics(tomato), isSemantics(isChecked: true));
      expect(find.text('300 g'), findsOneWidget);
      await pressGym(tester, find.byTooltip('+'));
      await pressGym(tester, find.text('Adicionar à lista de compras'));
      expect(find.byType(ServingFooterWidget), findsNothing);
      expect(find.text('500 g'), findsOneWidget);
    }, variant: ios);
  }
  testWidgets(
    'Compact large text keeps the controls and last ingredient reachable with reduced motion',
    (tester) async {
      await configurePhone(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(kitchenStart: ServingSize()),
      );
      await tester.pumpAndSettle();
      final header = find.byType(ServingHeaderWidget),
          footer = find.byType(ServingFooterWidget);
      final top = tester.getRect(header), bottom = tester.getRect(footer);
      expect(top.top, greaterThanOrEqualTo(62));
      expect(bottom.bottom, lessThanOrEqualTo(534));
      await pressGym(tester, find.byTooltip('+'));
      await pressGym(tester, find.text('Salt'));
      expect(
        tester.getSemantics(find.byType(IngredientWidget).last),
        isSemantics(isChecked: true),
      );
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
