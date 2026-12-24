import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'typed options expose a selection and only commit explicit choices',
    (tester) async {
      int? current = 2;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  final result = await BaseOptionSheetWidget.show<int>(
                    context,
                    title: 'Range',
                    selected: current,
                    options: const [
                      (value: 1, label: 'Week'),
                      (value: 2, label: 'Month'),
                    ],
                  );
                  if (result != null) current = result;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Month')),
        isSemantics(isSelected: true, hasTapAction: true),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(current, 2);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(current, 1);
      expect(find.byType(BaseAdaptiveSheetWidget), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
