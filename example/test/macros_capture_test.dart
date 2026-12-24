import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/macros/macros_data.dart';
import 'package:base_design_system_example/macros/macros_flow_widget.dart';
import 'journey_motion_test.dart' show configurePhone, frame;

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'Render every Macros state in ${dark ? "dark" : "light"} mode',
      (tester) async {
        await configurePhone(tester);
        for (final (index, stage) in MacrosStage.order.indexed) {
          final key = GlobalKey();
          tester.view.viewInsets = FakeViewPadding(
            bottom: stage is Portion ? 295 : 0,
          );
          tester.view.padding = FakeViewPadding(
            top: 62,
            bottom: stage is Portion ? 0 : 34,
          );
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: ExampleApplicationWidget(
                macrosStart: stage,
                initialBrightness: dark ? Brightness.dark : Brightness.light,
                locale: const Locale('pt'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byType(MacrosFlowWidget, skipOffstage: false),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull, reason: stage.english);
          await frame(tester, key, '${dark ? "dark" : "light"}-$index');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
