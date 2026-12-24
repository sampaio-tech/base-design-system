import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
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
    for (final family in [
      'Inter',
      'UberMove-Bold',
      'UberMoveText-Regular',
      'UberMoveText-Medium',
      'UberMoveText-Bold',
    ]) {
      final weight = family.endsWith('Bold') ? 'Bold' : 'Regular';
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'))).load();
    }
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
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
      await tester.pumpWidget(const ExampleApplicationWidget(journey: Name()));
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      final next = find.byType(FilledButton);
      final back = find.byType(BackButton);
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
        expect(find.byIcon(Icons.error), findsOneWidget);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        await reveal(tester, next);
        expect(tester.widget<FilledButton>(next).onPressed, isNull);
        await reveal(tester, field);
        await tester.showKeyboard(field);
        tester.testTextInput.updateEditingValue(input);
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        tester.testTextInput.hide();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        await tester.showKeyboard(field);
        tester.view.viewInsets = const FakeViewPadding(bottom: 264);
        await tester.pumpAndSettle();
        expect(readInput(tester), input);
        await reveal(tester, next);
        expect(tester.widget<FilledButton>(next).onPressed, isNotNull);
        expect(tester.getBottomRight(next).dy, lessThanOrEqualTo(304));
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.byType(BaseWheelGroupWidget), findsOneWidget);
      await press(tester, back);
      await reveal(tester, field);
      expect(readInput(tester), username);
      await press(tester, back);
      await reveal(tester, field);
      expect(readInput(tester), name);
      await tester.showKeyboard(field);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      await reveal(tester, field);
      expect(readInput(tester), username);
    },
  );
  testWidgets(
    'trial amounts share the trailing edge and each charge reads as a unit',
    (tester) async {
      await configure(tester);
      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.textScaleFactorTestValue = 1;
      await tester.pumpWidget(
        const ExampleApplicationWidget(journey: Trial(), locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      final charges = find.byType(TrialChargeWidget);
      expect(charges, findsNWidgets(2));
      for (final charge in tester.widgetList<TrialChargeWidget>(charges)) {
        final amount = find.text(charge.amount);
        expect(tester.getTopRight(amount).dx, closeTo(354, 0.01));
        expect(tester.getSemantics(amount).label, contains(charge.label));
        expect(tester.getSemantics(amount).label, contains(charge.amount));
      }
    },
  );

  testWidgets(
    'enlarged trial charges wrap without hiding the local confirmation',
    (tester) async {
      await configure(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(journey: Trial(), locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      final charge = find.byType(TrialChargeWidget).last;
      await reveal(tester, charge);
      final details = tester.widget<TrialChargeWidget>(charge);
      expect(
        tester.getTopLeft(find.text(details.amount)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text(details.label)).dy),
      );
      await press(tester, find.byType(FilledButton));
      expect(find.byType(AlertDialog), findsOneWidget);
      await press(tester, find.text('OK'));
      expect(find.byType(AlertDialog), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MacroPlansWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
