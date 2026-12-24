import 'package:base_design_system/base_design_system.dart';

import 'package:base_design_system_example/journey/fitness_choices_widget.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cancelled plan gesture keeps the annual choice', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ExampleApplicationWidget(journey: Benefits()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Monthly'));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Monthly')),
    );
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<MacroPlanWidget>(find.byType(MacroPlanWidget).first)
          .selected,
      isTrue,
    );
  });
  testWidgets('profile toggles and wheel respond to input', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ExampleApplicationWidget(journey: Profile(9)),
    );
    await tester.pumpAndSettle();
    final first = find.byType(Switch).first;
    expect(tester.widget<Switch>(first).value, isTrue);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(first).value, isFalse);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final wheel = find.byType(ListWheelScrollView).first;
    await tester.drag(wheel, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(
      (tester.widget<ListWheelScrollView>(wheel).controller!
              as FixedExtentScrollController)
          .selectedItem,
      isNot(115),
    );
  });
  testWidgets('compact scaled onboarding screens remain scrollable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final concept in const <Concept>[
      MacroSecret(),
      Menu(),
      Fitness(),
      Camera(),
    ]) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(concept),
          concept: concept,
          journey: const Welcome(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('priority limit and checked state survive navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ExampleApplicationWidget(concept: Fitness(), journey: Username()),
    );
    await tester.pumpAndSettle();
    final options = find.byType(FitnessChoiceWidget);
    expect(options, findsNWidgets(5));
    await tester.ensureVisible(options.at(1));
    await tester.pumpAndSettle();
    await tester.tap(options.at(1));
    await tester.pumpAndSettle();
    expect(tester.widget<FitnessChoiceWidget>(options.at(1)).selected, isFalse);
    await tester.ensureVisible(options.first);
    await tester.pumpAndSettle();
    await tester.tap(options.first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(options.at(1));
    await tester.pumpAndSettle();
    await tester.tap(options.at(1));
    await tester.pumpAndSettle();
    expect(tester.widget<FitnessChoiceWidget>(options.at(1)).selected, isTrue);
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(tester.widget<FitnessChoiceWidget>(options.at(1)).selected, isTrue);
  });
  testWidgets('ruler uses physical distance, cancels and converts units', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ExampleApplicationWidget(concept: Menu(), journey: Profile(5)),
    );
    await tester.pumpAndSettle();
    final ruler = find.byType(BaseRulerWidget);
    await tester.ensureVisible(ruler);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(ruler) + const Offset(40, 30),
    );
    await gesture.moveBy(const Offset(-24, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-88, 0));
    await tester.pump();
    expect(tester.widget<BaseRulerWidget>(ruler).value, 71);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(tester.widget<BaseRulerWidget>(ruler).value, 70);
    await tester.ensureVisible(find.text('Pounds'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pounds'));
    await tester.pumpAndSettle();
    expect(tester.widget<BaseRulerWidget>(ruler).unit, 'lb');
    expect(find.text('154.3'), findsWidgets);
  });
  testWidgets(
    'review opens a selected answer and returns to the edited summary',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const ExampleApplicationWidget(journey: Profile(10)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Goal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gain weight'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('Gain weight'), findsOneWidget);
      expect(find.text('Create profile'), findsOneWidget);
    },
  );
}
