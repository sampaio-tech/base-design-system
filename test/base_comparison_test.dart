import 'dart:ui' show SemanticsAction;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'selector exposes one checked choice and supports keyboard focus',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final changes = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BasePlanSelectorWidget<int>(
              first: const BasePlanChoice(
                value: 1,
                title: Text('First'),
                amount: Text('Small'),
                detail: Text('Local'),
              ),
              second: BasePlanChoice(
                value: 2,
                title: const Text('Second'),
                amount: const Text('Large'),
                detail: const Text('Shared'),
                focusNode: focus,
              ),
              selected: 1,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('First')),
        matchesSemantics(
          hasCheckedState: true,
          isChecked: true,
          hasSelectedState: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          label: 'First\nSmall\nLocal',
        ),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, [2]);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Second')),
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(changes, [2]);
      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(changes, [2, 2]);
    },
  );
  testWidgets(
    'unavailable options and repeated selection do not trigger changes',
    (tester) async {
      final changes = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BasePlanSelectorWidget<int>(
              first: const BasePlanChoice(
                value: 1,
                title: Text('First'),
                amount: Text('Small'),
                detail: Text('Local'),
              ),
              second: const BasePlanChoice(
                value: 2,
                title: Text('Second'),
                amount: Text('Large'),
                detail: Text('Shared'),
                enabled: false,
              ),
              selected: 1,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      await tester.tap(find.text('First'));
      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(
        tester
            .getSemantics(find.text('Second'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
    },
  );
  testWidgets('comparison announces full rows and follows text direction', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: BaseComparisonWidget(
              heading: BaseComparisonHeading(
                label: Text('Item'),
                first: Text('One'),
                second: Text('Two'),
              ),
              features: [
                BaseComparisonFeature(
                  semanticLabel: 'Support in both',
                  label: Text('Support'),
                  first: Icon(Icons.check),
                  second: Icon(Icons.check),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Support in both'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Two')).dx,
      lessThan(tester.getCenter(find.text('One')).dx),
    );
    expect(tester.getSize(find.byType(BaseComparisonWidget)).height, 98);
  });
  testWidgets('large text stacks choices and keeps timeline labels readable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                BasePlanSelectorWidget<int>(
                  first: BasePlanChoice(
                    value: 1,
                    title: Text('First'),
                    amount: Text('Small'),
                    detail: Text('Local'),
                  ),
                  second: BasePlanChoice(
                    value: 2,
                    title: Text('Second'),
                    amount: Text('Large'),
                    detail: Text('Shared'),
                  ),
                  selected: 1,
                  onChanged: null,
                ),
                BaseComparisonWidget(
                  heading: BaseComparisonHeading(
                    label: Text('Tools'),
                    first: Text('One'),
                    second: Text('Two'),
                  ),
                  features: [
                    BaseComparisonFeature(
                      semanticLabel: 'Both',
                      label: Text('Support'),
                      first: Icon(Icons.check),
                      second: Icon(Icons.check),
                    ),
                  ],
                ),
                BaseTimelineWidget(
                  steps: [
                    BaseTimelineStep(
                      marker: Icon(Icons.place),
                      title: Text('Begin'),
                      description: Text('Select the first location.'),
                    ),
                    BaseTimelineStep(
                      marker: Icon(Icons.check),
                      title: Text('Finish'),
                      description: Text('Confirm your selection.'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('First')).dy,
      lessThan(tester.getTopLeft(find.text('Second')).dy),
    );
    expect(find.text('Finish'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
