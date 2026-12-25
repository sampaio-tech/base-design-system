import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/weight_selection.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'camera_setup_test.dart' show launchCamera;
import 'journey_index_test.dart' show activate, openIndex;
import 'journey_motion_test.dart' show configurePhone;
import 'measurement_editor_test.dart' show turnWheel;

Future<void> openCameraStep(WidgetTester tester, int index) async {
  await openIndex(tester);
  await activate(
    tester,
    find.descendant(
      of: find.byKey(const PageStorageKey('Cal AI')),
      matching: find.text('All screens'),
    ),
  );
  await activate(tester, find.byKey(ValueKey('Cal AI/screen/$index')));
}

Finder get ruler => find.byType(BaseRulerWidget);

Finder get ticks => find.descendant(
  of: ruler,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is GestureDetector && widget.onHorizontalDragUpdate != null,
  ),
);

Future<void> moveWeight(
  WidgetTester tester,
  int direction, {
  bool cancel = false,
}) async {
  await tester.ensureVisible(ticks);
  await tester.pumpAndSettle();
  final drag = await tester.startGesture(tester.getCenter(ticks));
  await drag.moveBy(Offset(-24.0 * direction, 0));
  await tester.pump();
  await drag.moveBy(Offset(-tester.getSize(ticks).width * direction / 4, 0));
  await tester.pump();
  if (cancel) {
    await drag.cancel();
  } else {
    await drag.up();
  }
  await tester.pumpAndSettle();
}

void expectWeight(WidgetTester tester, String text, bool valid) {
  final fields = find.descendant(of: ruler, matching: find.byType(Text));
  expect(tester.widget<Text>(fields.first).data, text);
  final button = tester.widget<BaseStepActionsWidget>(
    find.byType(BaseStepActionsWidget),
  );
  expect(button.onPressed != null, valid);
}

Future<void> continueSetup(WidgetTester tester, int steps) async {
  for (var index = 0; index < steps; index++) {
    await activate(tester, find.text('Continue'));
  }
}

Future<void> goBack(WidgetTester tester, int steps) async {
  for (var index = 0; index < steps; index++) {
    await activate(tester, find.byType(BackButton));
  }
}

void main() {
  test(
    'Both controls cover the same inclusive range without rounding drift',
    () {
      const sample = WeightSelection.example();
      expect(sample.choice, isNull);
      for (final value in [20, 70, 71, 300, 301, 350]) {
        var selection = sample.withReference(value);
        expect(selection.kilograms, value);
        expect(selection.matchesGoal, isTrue);
        expect(WeightSelection.kilogramsAt(selection.position), value);
        for (var index = 0; index < 20; index++) {
          selection = selection.withMetric(false).withMetric(true);
        }
        expect(selection.reference, value);
        expect(selection.choice, isNull);
      }
      expect(sample.moveTo(1).kilograms, 20);
      expect(sample.moveTo(331).kilograms, 350);
      expect(() => sample.moveTo(0), throwsRangeError);
      expect(() => sample.moveTo(332), throwsRangeError);
      expect(() => sample.withReference(19), throwsRangeError);
      expect(() => sample.withReference(351), throwsRangeError);
      final imperial = sample.withMetric(false);
      expect(imperial.display(71, portuguese: true), '156,5');
      expect(imperial.display(71, portuguese: false), '156.5');
      expect(imperial.display(350, portuguese: false), '771.6');
    },
  );

  test('Changing goal and reference never replaces an explicit target', () {
    const sample = WeightSelection.example();
    final gaining = sample.withGoal(const GainWeight());
    expect(gaining.matchesGoal, isFalse);
    final chosen = gaining.moveTo(52);
    expect(chosen.kilograms, 71);
    expect(chosen.matchesGoal, isTrue);
    final updated = chosen.withReference(72);
    expect(updated.kilograms, 71);
    expect(updated.matchesGoal, isFalse);
    expect(updated.withGoal(const LoseWeight()).matchesGoal, isTrue);
    expect(updated.withGoal(const MaintainWeight()).matchesGoal, isFalse);
    expect(updated.withMetric(false).withMetric(true).choice, 71);
    expect(sample.reference, 70);
    expect(sample.choice, isNull);
  });

  testWidgets('Direct gallery preserves maintenance and rejects a mismatch', (
    tester,
  ) async {
    await openCameraStep(tester, 7);
    expect(find.text('What weight do you want to maintain?'), findsOneWidget);
    expectWeight(tester, '70', true);
    expect(find.text('Review goal'), findsNothing);
    await moveWeight(tester, 1, cancel: true);
    expectWeight(tester, '70', true);
    await moveWeight(tester, 1);
    expectWeight(tester, '71', false);
    await activate(tester, find.text('Review goal'));
    await activate(tester, find.text('Gain weight'));
    await continueSetup(tester, 1);
    expectWeight(tester, '71', true);
    await continueSetup(tester, 1);
    expect(find.text('What makes logging hard?'), findsOneWidget);
  });

  testWidgets('A revised reference invalidates rather than replaces a choice', (
    tester,
  ) async {
    await openCameraStep(tester, 4);
    await continueSetup(tester, 2);
    await activate(tester, find.text('Gain weight'));
    await continueSetup(tester, 1);
    expect(find.text('Weight gain goal'), findsOneWidget);
    expectWeight(tester, '70', false);
    await moveWeight(tester, 1);
    expectWeight(tester, '71', true);
    await continueSetup(tester, 1);
    await goBack(tester, 1);
    expectWeight(tester, '71', true);
    await goBack(tester, 3);
    await turnWheel(tester, 1);
    await turnWheel(tester, 1);
    await continueSetup(tester, 3);
    expectWeight(tester, '71', false);
    expect(find.textContaining('71 kg is below 72 kg'), findsOneWidget);
    await activate(tester, find.text('Review goal'));
    await activate(tester, find.text('Lose weight'));
    await continueSetup(tester, 1);
    expect(find.text('Weight loss goal'), findsOneWidget);
    expectWeight(tester, '71', true);
    await activate(tester, find.byTooltip('Switch theme'));
    expectWeight(tester, '71', true);
    await moveWeight(tester, -1, cancel: true);
    expectWeight(tester, '71', true);
  });

  testWidgets('The wheel, ticks and target follow the same display unit', (
    tester,
  ) async {
    await configurePhone(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(concept: Camera(), journey: Profile(5)),
    );
    await tester.pumpAndSettle();
    await turnWheel(tester, 1);
    await activate(tester, find.text('Imperial'));
    expect(find.text('156.5 lb'), findsOneWidget);
    await continueSetup(tester, 3);
    expectWeight(tester, '156.5', true);
    expect(find.text(' lb'), findsOneWidget);
    expect(find.text('154.3'), findsOneWidget);
    await goBack(tester, 3);
    await activate(tester, find.text('Metric'));
    await continueSetup(tester, 3);
    expectWeight(tester, '71', true);
    expect(find.text(' kg'), findsOneWidget);
  });

  testWidgets('Portuguese scale reaches the wheel maximum and allows review', (
    tester,
  ) async {
    await launchCamera(tester, const Profile(5));
    final wheel = find.byType(ListWheelScrollView).at(1);
    final controller =
        tester.widget<ListWheelScrollView>(wheel).controller!
            as FixedExtentScrollController;
    controller.jumpToItem(330);
    await tester.pumpAndSettle();
    expect(controller.selectedItem, 330);
    await activate(tester, find.text('Imperial'));
    expect(find.text('771,6 lb'), findsOneWidget);
    for (var index = 0; index < 2; index++) {
      await activate(tester, find.text('Continuar'));
    }
    await activate(tester, find.text('Ganhar peso'));
    await activate(tester, find.text('Continuar'));
    expectWeight(tester, '771,6', false);
    await moveWeight(tester, 1);
    expectWeight(tester, '771,6', false);
    await activate(tester, find.text('Rever objetivo'));
    await activate(tester, find.text('Manter o peso'));
    await activate(tester, find.text('Continuar'));
    expectWeight(tester, '771,6', true);
    final position = tester.getCenter(find.text('Continuar'));
    await tester.tapAt(position);
    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(find.text('O que dificulta o\nregistro?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['pt', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact loss choice in $language and $brightness', (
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
            concept: const Camera(),
            journey: const Profile(7),
            locale: Locale(language),
            initialBrightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        final option = find.text(portuguese ? 'Perder peso' : 'Lose weight');
        await activate(tester, option);
        expect(
          tester.getSemantics(option),
          isSemantics(isSelected: true, isChecked: true, hasTapAction: true),
        );
        final action = find.text(portuguese ? 'Continuar' : 'Continue');
        await activate(tester, action);
        expectWeight(tester, '70', false);
        final header = tester.getRect(find.byType(BackButton));
        final footer = tester.getRect(action);
        final review = find.text(portuguese ? 'Rever objetivo' : 'Review goal');
        await tester.ensureVisible(review);
        await tester.pumpAndSettle();
        expect(review.hitTestable(), findsOneWidget);
        expect(tester.getRect(action), footer);
        expect(tester.getRect(find.byType(BackButton)), header);
        await moveWeight(tester, 1);
        expectWeight(tester, '71', false);
        Focus.of(tester.element(ticks)).requestFocus();
        await tester.pumpAndSettle();
        expect(Focus.of(tester.element(ticks)).hasFocus, isTrue);
        for (var index = 0; index < 2; index++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pumpAndSettle();
        }
        expectWeight(tester, '69', true);
        await activate(tester, action);
        await goBack(tester, 1);
        expectWeight(tester, '69', true);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
