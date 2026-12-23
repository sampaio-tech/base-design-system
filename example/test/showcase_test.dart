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
}
