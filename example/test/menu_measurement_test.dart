import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/menu_measurement.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'camera_weight_test.dart' show moveWeight, ruler, ticks;
import 'journey_index_test.dart' show activate, openIndex;
import 'journey_motion_test.dart' show configurePhone, swipe;

void expectReading(WidgetTester tester, int amount, String label, String unit) {
  final control = tester.widget<BaseRulerWidget>(ruler);
  expect(control.value, amount);
  expect(control.unit, unit);
  final labels = find.descendant(of: ruler, matching: find.byType(Text));
  expect(tester.widget<Text>(labels.first).data, label);
}

Future<void> adjustReading(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.ensureVisible(ticks);
  await tester.pumpAndSettle();
  Focus.of(tester.element(ticks)).requestFocus();
  await tester.pumpAndSettle();
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  test('Display conversion preserves metric positions and carries inches', () {
    const height = MenuHeight();
    const weight = MenuWeight();
    expect(MenuHeight.split(175), (feet: 5, inches: 8.9));
    expect(MenuHeight.split(176), (feet: 5, inches: 9.3));
    expect(MenuHeight.split(61), (feet: 2, inches: 0.0));
    expect(MenuWeight.pounds(70), closeTo(154.32358, .00001));
    for (var position = 1; position <= 300; position++) {
      final metric = height.update(amount: position);
      final imperial = metric.update(imperial: true);
      expect(imperial.update(imperial: false).amount, position);
      expect(MenuHeight.split(position).inches, lessThan(12));
      expect(metric.imperial, isFalse);
    }
    expect(weight.update(imperial: true).amount, 70);
    expect(weight.imperial, isFalse);
  });

  testWidgets(
    'Gallery confirms measurements separately and resets the session',
    (tester) async {
      await openIndex(tester);
      await activate(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('Alimente-se')),
          matching: find.text('All screens'),
        ),
      );
      await activate(
        tester,
        find.byKey(const ValueKey('Alimente-se/screen/4')),
      );
      expectReading(tester, 70, '70', 'kg');
      expect(find.textContaining('history'), findsNothing);
      await moveWeight(tester, 1, cancel: true);
      expectReading(tester, 70, '70', 'kg');
      await moveWeight(tester, 1);
      await activate(tester, find.text('Pounds'));
      expectReading(tester, 71, '156.5', 'lb');
      expect(
        find.text('This weight is for this session only.'),
        findsOneWidget,
      );
      final confirmWeight = tester.getCenter(find.text('Continue'));
      await tester.tapAt(confirmWeight);
      await tester.tapAt(confirmWeight);
      await tester.pumpAndSettle();
      expectReading(tester, 175, '175', 'cm');
      await moveWeight(tester, 1);
      await activate(tester, find.text('Feet and inches'));
      await activate(tester, find.text('Continue'));
      await activate(tester, find.byType(BackButton));
      expectReading(tester, 176, '5 ft 9.3', 'in');
      await moveWeight(tester, -1);
      await activate(tester, find.text('Centimeters'));
      await activate(tester, find.byType(BackButton));
      expectReading(tester, 71, '156.5', 'lb');
      expect(find.text('Confirmed this session: 156.5 lb.'), findsOneWidget);
      await activate(tester, find.text('Continue'));
      expectReading(tester, 176, '5 ft 9.3', 'in');
      await activate(tester, find.byTooltip('Reset entry screen'));
      expectReading(tester, 70, '70', 'kg');
      expect(find.textContaining('Confirmed this session'), findsNothing);
    },
  );

  testWidgets(
    'Short swipe retains a height draft and full swipe discards it',
    (tester) async {
      await configurePhone(tester);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: const ExampleApplicationWidget(
            concept: Menu(),
            journey: Profile(5),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await activate(tester, find.text('Continue'));
      await activate(tester, find.text('Feet and inches'));
      await moveWeight(tester, 1);
      await swipe(tester, 52, boundary);
      expectReading(tester, 176, '5 ft 9.3', 'in');
      await swipe(tester, 300, boundary);
      expectReading(tester, 70, '70', 'kg');
      await activate(tester, find.text('Continue'));
      expectReading(tester, 175, '175', 'cm');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact measurement controls in $language and $brightness', (
        tester,
      ) async {
        await configurePhone(tester);
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          ExampleApplicationWidget(
            concept: const Menu(),
            journey: const Profile(5),
            initialBrightness: brightness,
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        final action = find.text(portuguese ? 'Continuar' : 'Continue');
        final bounds = tester.getRect(action);
        await activate(tester, find.text(portuguese ? 'Libras' : 'Pounds'));
        await adjustReading(tester, LogicalKeyboardKey.arrowRight);
        expectReading(tester, 71, portuguese ? '156,5' : '156.5', 'lb');
        expect(tester.getRect(action), bounds);
        await activate(tester, action);
        final imperial = find.text(
          portuguese ? 'Pés e polegadas' : 'Feet and inches',
        );
        await activate(tester, imperial);
        final options = [
          (imperial, portuguese ? 'Pés e polegadas' : 'Feet and inches', true),
          (
            find.text(portuguese ? 'Centímetros' : 'Centimeters'),
            portuguese ? 'Centímetros' : 'Centimeters',
            false,
          ),
        ];
        for (final (option, label, selected) in options) {
          final group = find.ancestor(
            of: option,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  widget.properties.inMutuallyExclusiveGroup == true,
            ),
          );
          expect(group, findsOneWidget);
          final parent = tester.getSemantics(group);
          final child = tester.getSemantics(option);
          expect(
            parent,
            isSemantics(isSelected: selected, isInMutuallyExclusiveGroup: true),
          );
          expect(child.parent, same(parent));
          expect(
            child,
            isSemantics(label: label, isButton: true, hasTapAction: true),
          );
        }
        await adjustReading(tester, LogicalKeyboardKey.arrowLeft);
        expectReading(
          tester,
          174,
          portuguese ? '5 pés 8,5' : '5 ft 8.5',
          portuguese ? 'pol' : 'in',
        );
        await activate(
          tester,
          find.text(portuguese ? 'Centímetros' : 'Centimeters'),
        );
        expectReading(tester, 174, '174', 'cm');
        expect(
          find.textContaining(portuguese ? '1,74 m' : '1.74 m'),
          findsOneWidget,
        );
        expect(tester.getRect(action), bounds);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expectReading(tester, 71, portuguese ? '156,5' : '156.5', 'lb');
        await activate(tester, action);
        expectReading(tester, 175, '175', 'cm');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
