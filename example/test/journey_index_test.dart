import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/showcase/journey_group_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openIndex(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
  await tester.pumpAndSettle();
}

Future<void> activate(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      280,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final concept in const <Concept>[
    MacroSecret(),
    Fitness(),
    Camera(),
    Menu(),
  ]) {
    testWidgets(
      'open both flows and all fifteen entries for ${concept.title}',
      (tester) async {
        await openIndex(tester);
        for (final index in [0, 12]) {
          await activate(
            tester,
            find.byKey(ValueKey('${concept.title}/start/$index')),
          );
          expect(
            tester.widget<JourneyWidget>(find.byType(JourneyWidget)).start,
            JourneyGroupWidget.steps[index],
          );
          await activate(tester, find.byTooltip('Flows'));
        }
        await activate(
          tester,
          find.descendant(
            of: find.byKey(PageStorageKey(concept.title)),
            matching: find.text('All screens'),
          ),
        );
        for (final (index, step) in JourneyGroupWidget.steps.indexed) {
          await activate(
            tester,
            find.byKey(ValueKey('${concept.title}/screen/$index')),
          );
          final journey = find.byType(JourneyWidget);
          expect(Concept.of(tester.element(journey)).title, concept.title);
          expect(tester.widget<JourneyWidget>(journey).start, step);
          final action = find.byType(FilledButton);
          if (action.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              action,
              160,
              scrollable: find.byType(Scrollable).first,
            );
          }
          await tester.ensureVisible(action);
          await tester.pumpAndSettle();
          expect(action.hitTestable(), findsOneWidget, reason: "Screen $index");
          await activate(tester, find.byTooltip('Flows'));
        }
      },
    );
  }
  testWidgets('theme persists across reset, system back and index changes', (
    tester,
  ) async {
    await openIndex(tester);
    await activate(tester, find.byKey(const ValueKey('MacroSecret/start/0')));
    await activate(tester, find.byType(FilledButton));
    await tester.enterText(find.byType(TextField), 'Ari');
    await activate(tester, find.byTooltip('Switch theme'));
    expect(find.text('Ari'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(TextField))).brightness,
      Brightness.dark,
    );
    await activate(tester, find.byTooltip('Reset entry screen'));
    expect(find.byType(TextField), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(JourneyWidget), findsNothing);
    expect(
      Theme.of(tester.element(find.byType(ListView).first)).brightness,
      Brightness.dark,
    );
    await activate(tester, find.text('Other examples'));
    expect(find.text('30 interactive examples'), findsOneWidget);
    await activate(tester, find.text('Flows'));
    await activate(tester, find.byKey(const ValueKey('MacroSecret/start/12')));
    await activate(tester, find.byType(FilledButton));
    await activate(tester, find.byType(FilledButton));
    expect(find.byType(TimelineWidget), findsOneWidget);
  });
}
