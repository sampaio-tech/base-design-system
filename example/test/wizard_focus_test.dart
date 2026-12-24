import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/showcase/demo_flow_widget.dart';
import 'package:base_design_system_example/showcase/showcase_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> configure(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.runAsync(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
  });
}

Future<void> reveal(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      120,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
}

Future<void> press(WidgetTester tester, Finder target) async {
  await reveal(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

TextEditingValue readInput(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.value;

void main() {
  testWidgets(
    'compact fields keep the insertion point across keyboard and step changes',
    (tester) async {
      await configure(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: "Inter"),
          home: DemoFlowWidget(
            route: ShowcaseRegistry.routes.firstWhere(
              (route) =>
                  route.flow == ShowcaseRegistry.health && route.index == 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      final next = find.widgetWithText(TextButton, 'Continue');
      final back = find.bySemanticsLabel('Go back');
      const name = TextEditingValue(
        text: 'Alex',
        selection: TextSelection.collapsed(offset: 2),
      );
      const username = TextEditingValue(
        text: 'alex.s',
        selection: TextSelection.collapsed(offset: 3),
      );
      for (final input in [name, username]) {
        await reveal(tester, field);
        await tester.showKeyboard(field);
        tester.view.viewInsets = const FakeViewPadding(bottom: 264);
        await tester.pumpAndSettle();
        await reveal(tester, field);
        await tester.enterText(field, input == name ? '   ' : 'bad user');
        await tester.pumpAndSettle();
        expect(tester.widget<TextButton>(next).onPressed, isNull);
        tester.testTextInput.updateEditingValue(input);
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        expect(tester.widget<TextButton>(next).onPressed, isNotNull);
        tester.testTextInput.hide();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        await tester.showKeyboard(field);
        tester.view.viewInsets = const FakeViewPadding(bottom: 264);
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        await reveal(tester, next);
        expect(tester.getBottomRight(next).dy, lessThanOrEqualTo(304));
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.text('When were you born?'), findsOneWidget);
      await press(tester, back);
      await reveal(tester, field);
      expect(readInput(tester), username);
      await press(tester, back);
      await reveal(tester, field);
      expect(readInput(tester), name);
      await press(tester, next);
      await reveal(tester, field);
      expect(readInput(tester), username);
    },
  );
  testWidgets('date wheels show the selected day after leaving and reopening', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DemoFlowWidget(
          route: ShowcaseRegistry.routes.firstWhere(
            (route) =>
                route.flow == ShowcaseRegistry.health && route.index == 3,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wheels = find.byType(ListWheelScrollView);
    int day() =>
        (tester.widget<ListWheelScrollView>(wheels.at(1)).controller!
                    as FixedExtentScrollController)
                .selectedItem %
            31 +
        1;
    expect(day(), 15);
    await tester.drag(wheels.at(1), const Offset(0, -64));
    await tester.pumpAndSettle();
    final selected = day();
    expect(selected, isNot(15));
    expect(
      tester
          .widget<BaseDateWheelWidget>(find.byType(BaseDateWheelWidget))
          .initialDate
          .day,
      selected,
    );
    await press(tester, find.widgetWithText(TextButton, 'Continue'));
    expect(find.byType(BaseDateWheelWidget), findsNothing);
    await press(tester, find.bySemanticsLabel('Go back'));
    expect(day(), selected);
  });

  testWidgets(
    'cancelling a name draft restores the saved selection on reopen',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DemoFlowWidget(
            route: ShowcaseRegistry.routes.firstWhere(
              (route) =>
                  route.flow == ShowcaseRegistry.health && route.index == 9,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final edit = find.bySemanticsLabel('Edit Name');
      final field = find.byType(TextField);
      await press(tester, edit);
      await tester.showKeyboard(field);
      const saved = TextEditingValue(
        text: 'Taylor',
        selection: TextSelection.collapsed(offset: 3),
      );
      tester.testTextInput.updateEditingValue(saved);
      await tester.pumpAndSettle();
      await press(tester, find.widgetWithText(TextButton, 'Continue'));
      await press(tester, edit);
      await tester.enterText(field, 'Draft');
      await press(tester, find.bySemanticsLabel('Go back'));
      await press(tester, edit);
      expect(readInput(tester), saved);
    },
  );
}
