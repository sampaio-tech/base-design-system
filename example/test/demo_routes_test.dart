import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/showcase/demo_flow_widget.dart';
import 'package:base_design_system_example/showcase/showcase_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('registry exposes thirty uniquely identified implemented routes', () {
    final routes = ShowcaseRegistry.routes;
    expect(routes.length, 30);
    expect(routes.map((route) => route.id).toSet().length, 30);
    expect(
      routes.where((route) => route.flow == ShowcaseRegistry.health).length,
      12,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('all thirty onboarding routes render in ${brightness.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final theme = brightness == Brightness.dark
          ? const BaseDarkThemeData()
          : const BaseLightThemeData();
      for (final route in ShowcaseRegistry.routes) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(route.id),
            theme: theme.toMaterialTheme(),
            home: BaseThemeWidget(
              data: theme,
              child: DemoFlowWidget(key: ValueKey(route.id), route: route),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(route.step.title), findsOneWidget, reason: route.id);
        expect(tester.takeException(), isNull, reason: route.id);
      }
    });
  }

  testWidgets(
    'route index opens a real profile flow, validates name, and advances',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showExamples: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('30 interactive examples'), findsOneWidget);
      await tester.tap(find.text('Know what you eat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('What should we call you?'), findsOneWidget);
      final nextButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Continue'),
      );
      expect(nextButton.onPressed, isNull);
      await tester.enterText(find.byType(TextFormField), 'Jamie');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a username'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Jamie'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'recipe choices toggle and navigate while preserving selections',
    (tester) async {
      final route = ShowcaseRegistry.routes.firstWhere(
        (route) => route.id == 'recipe-library/page-01-panel-02',
      );
      await tester.pumpWidget(MaterialApp(home: DemoFlowWidget(route: route)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save recipes'));
      await tester.pumpAndSettle();
      final card = tester.widget<BaseOptionCardWidget>(
        find.ancestor(
          of: find.text('Save recipes'),
          matching: find.byType(BaseOptionCardWidget),
        ),
      );
      expect(card.selected, isFalse);
      await tester.tap(find.text('Save recipes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('How often do you cook?'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Go back'));
      await tester.pumpAndSettle();
      final restored = tester.widget<BaseOptionCardWidget>(
        find.ancestor(
          of: find.text('Save recipes'),
          matching: find.byType(BaseOptionCardWidget),
        ),
      );
      expect(restored.selected, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('food review recalculates based on selected portion', (
    tester,
  ) async {
    final route = ShowcaseRegistry.routes.firstWhere(
      (route) => route.id == 'health-onboarding/page-04-panel-03',
    );
    await tester.pumpWidget(MaterialApp(home: DemoFlowWidget(route: route)));
    await tester.pumpAndSettle();
    expect(find.text('150 kcal'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Increase portion'));
    await tester.pumpAndSettle();
    expect(find.text('159 kcal'), findsOneWidget);
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'profile review edits return to the review, and back cancels a draft',
    (tester) async {
      final route = ShowcaseRegistry.routes.firstWhere(
        (route) => route.id == 'health-onboarding/page-04-panel-01',
      );
      await tester.pumpWidget(MaterialApp(home: DemoFlowWidget(route: route)));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Edit Name'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Jordan');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Review your profile'), findsOneWidget);
      expect(find.text('Jordan'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Edit Name'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Temporary');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Review your profile'), findsOneWidget);
      expect(find.text('Jordan'), findsOneWidget);
      expect(find.text('Temporary'), findsNothing);
    },
  );

  testWidgets(
    'onboarding progress and radio cards retain compact matched layout',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 48, bottom: 24);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      final route = ShowcaseRegistry.routes.firstWhere(
        (route) => route.id == 'health-onboarding/page-02-panel-03',
      );
      await tester.pumpWidget(MaterialApp(home: DemoFlowWidget(route: route)));
      await tester.pumpAndSettle();
      final header = tester.widget<BaseStepIndicatorWidget>(
        find.byType(BaseStepIndicatorWidget),
      );
      expect(header.inline, isTrue);
      expect(header.current, 6);
      expect(header.total, 12);
      final card = find.byType(BaseOptionCardWidget).first;
      expect(tester.getRect(card).left, 20);
      expect(tester.getSize(card).height, 68);
      await tester.tap(find.text('Lose weight'));
      await tester.pumpAndSettle();
      expect(tester.widget<BaseOptionCardWidget>(card).selected, isTrue);
      final action = tester.getRect(
        find.widgetWithText(TextButton, 'Continue'),
      );
      expect(action.left, 20);
      expect(action.height, 56);
    },
  );

  testWidgets(
    'recipe choice renders a two-column grid and persists selected recipe',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final route = ShowcaseRegistry.routes.firstWhere(
        (route) => route.id == 'recipe-library/page-02-panel-02',
      );
      await tester.pumpWidget(MaterialApp(home: DemoFlowWidget(route: route)));
      await tester.pumpAndSettle();
      final tiles = find.byType(BaseMediaOptionWidget);
      expect(tiles, findsNWidgets(4));
      expect(
        tester.getTopLeft(tiles.at(0)).dy,
        tester.getTopLeft(tiles.at(1)).dy,
      );
      expect(
        tester.getTopLeft(tiles.at(2)).dy,
        greaterThan(tester.getTopLeft(tiles.at(0)).dy),
      );
      expect(find.text('4 of 6'), findsOneWidget);
      await tester.tap(find.text('Berry pancakes'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<BaseMediaOptionWidget>(tiles.at(1)).selected,
        isTrue,
      );
      await tester.tap(find.text('Save recipe'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Go back'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<BaseMediaOptionWidget>(tiles.at(1)).selected,
        isTrue,
      );
    },
  );
}
