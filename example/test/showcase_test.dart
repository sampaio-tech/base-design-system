import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'nutrition diary renders and recalculates in ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ExampleApplicationWidget(initialBrightness: brightness),
        );
        await tester.pumpAndSettle();
        expect(find.text('570'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Add food to Breakfast'));
        await tester.pumpAndSettle();
        expect(find.text('665'), findsOneWidget);
        expect(find.text('Apple'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('actual catalog opens and resets new component controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ExampleApplicationWidget(showCatalog: true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(
      find.text('Navigation and feedback'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Activity'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Selected: Activity'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Open confirmation'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Open confirmation'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Reset preferences?'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Reset preferences?'), findsNothing);
    expect(find.text('Selected: Overview'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
