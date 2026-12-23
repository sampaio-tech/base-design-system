import 'package:base_design_system_example/comparison_demo_widget.dart' as demo;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo connects the selected option to the timeline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    demo.main();
    await tester.pumpAndSettle();
    expect(find.text('Write your first note.'), findsOneWidget);
    await tester.tap(find.text('Five seats'));
    await tester.pumpAndSettle();
    expect(find.text('Invite collaborators.'), findsOneWidget);
    expect(find.text('Write your first note.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
