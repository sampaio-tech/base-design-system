import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/gym/gym_flow_widget.dart';
import 'package:base_design_system_example/gym/gym_plan_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void configureGym(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pressGym(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      200,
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
  testWidgets('plan preserves changes and validates muscle selection', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(const ExampleApplicationWidget(gymStart: 0));
    await tester.pumpAndSettle();
    final next = find.byType(FilledButton);
    await pressGym(tester, next);
    await pressGym(tester, find.text('Gain strength'));
    await pressGym(tester, next);
    await pressGym(tester, find.text('Lack of motivation'));
    await pressGym(tester, next);
    await pressGym(tester, find.text('Chest'));
    await pressGym(tester, find.text('Back'));
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await pressGym(tester, find.text('Arms'));
    await pressGym(tester, next);
    await pressGym(tester, find.text('Just starting'));
    await pressGym(tester, next);
    await pressGym(tester, find.text('Home'));
    await pressGym(tester, find.byType(Switch));
    await pressGym(tester, next);
    await pressGym(tester, find.text('Monday'));
    await pressGym(tester, find.text('Tuesday'));
    await pressGym(tester, find.byType(FilledButton).last);
    await pressGym(tester, find.text('60 min'));
    await pressGym(tester, next);
    expect(find.text('Gain strength'), findsWidgets);
    expect(find.text('Home · 60 min per session'), findsOneWidget);
    expect(find.text('Tuesday · Upper body'), findsOneWidget);
    expect(find.text('Focus on arms.'), findsOneWidget);
    await pressGym(tester, find.text('Tuesday · Upper body'));
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, next);
    await pressGym(tester, find.byType(Switch).last);
    await pressGym(tester, next);
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, next);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(GymSummaryWidget), findsOneWidget);
  });
  testWidgets(
    'gallery reaches every gym entry and can reset and change theme',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(tester, find.byKey(const ValueKey('gym/start')));
      await pressGym(tester, find.byType(FilledButton));
      await pressGym(tester, find.byTooltip('Switch theme'));
      expect(
        Theme.of(tester.element(find.byType(GymFlowWidget))).brightness,
        Brightness.dark,
      );
      await pressGym(tester, find.byTooltip('Reset entry screen'));
      expect(find.text('Build my plan'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Flows'));
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('gym')),
          matching: find.text('All screens'),
        ),
      );
      for (int index = 0; index < GymStage.order.length; index++) {
        await pressGym(tester, find.byKey(ValueKey('gym/screen/$index')));
        expect(
          tester.widget<GymFlowWidget>(find.byType(GymFlowWidget)).initial,
          index,
        );
        await pressGym(tester, find.byTooltip('Flows'));
      }
    },
  );
  testWidgets('compact enlarged plan keeps the primary action reachable', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const ExampleApplicationWidget(gymStart: 0, locale: Locale('pt')),
    );
    await tester.pumpAndSettle();
    for (int index = 0; index <= const GymReminders().position; index++) {
      await pressGym(tester, find.byType(FilledButton));
    }
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
