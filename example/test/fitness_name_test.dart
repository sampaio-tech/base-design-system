import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:base_design_system_example/journey/profile_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate;
import 'journey_motion_test.dart' show configurePhone;
import 'lunch_plan_test.dart' show openLunchScreen, setupBack;

Future<void> reachReview(WidgetTester tester) async {
  for (final label in [
    'Continue',
    'Continue',
    'Continue',
    "I'll try it",
    'Continue',
    'Continue',
    'Not now',
    'Continue',
  ]) {
    await activate(tester, find.text(label));
  }
  expect(find.text('Check your details'), findsOneWidget);
}

void main() {
  testWidgets('One confirmed name survives review, back and re-entry', (
    tester,
  ) async {
    await openLunchScreen(tester, 1);
    final field = find.byType(TextFormField);
    expect(find.text('Lucas'), findsOneWidget);
    await tester.enterText(field, '   ');
    await tester.pumpAndSettle();
    final actions = tester.widget<BaseStepActionsWidget>(
      find.byType(BaseStepActionsWidget),
    );
    expect(actions.onPressed, isNull);
    await tester.enterText(field, '  Ana  ');
    await tester.pumpAndSettle();
    await reachReview(tester);
    await activate(tester, find.text('Ana'));
    await tester.enterText(field, 'Rejected');
    await activate(tester, find.text('Cancel'));
    await activate(tester, find.text('Ana'));
    await tester.enterText(field, '  Bia ');
    await tester.pumpAndSettle();
    final save = tester.getCenter(find.text('OK'));
    await tester.tapAt(save);
    await tester.tapAt(save);
    await tester.pumpAndSettle();
    expect(find.text('Bia'), findsOneWidget);
    for (var step = 0; step < 2; step++) {
      await activate(tester, find.text('Continue'));
    }
    expect(find.text('Your week, Bia'), findsOneWidget);
    for (var step = 0; step < 10; step++) {
      await activate(tester, find.byType(BackButton));
    }
    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.controller.text, 'Bia');
    await tester.enterText(field, 'Lia');
    await tester.pumpAndSettle();
    await reachReview(tester);
    expect(find.text('Lia'), findsOneWidget);
    expect(find.text('Bia'), findsNothing);
    await activate(tester, find.byTooltip('Reset entry screen'));
    expect(find.text('Lucas'), findsOneWidget);
  });

  testWidgets(
    'Going back discards an unconfirmed field and sheet',
    (tester) async {
      await openLunchScreen(tester, 9);
      final row = find.text('Lucas');
      final focus = Focus.of(tester.element(row));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(RevisionWidget), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Rejected');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final start = tester.getTopLeft(sheet) + const Offset(190, 8);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 350));
      await gesture.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Rejected',
      );
      await tester.dragFrom(start, const Offset(0, 380));
      await tester.pumpAndSettle();
      expect(find.byType(RevisionWidget), findsNothing);
      expect(row, findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
      final point = tester.getCenter(row);
      await tester.tapAt(point);
      await tester.tapAt(point);
      await tester.pumpAndSettle();
      expect(find.byType(RevisionWidget), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Discard');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Lucas'), findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
      for (var step = 0; step < 8; step++) {
        await activate(tester, find.byType(BackButton));
      }
      await tester.enterText(find.byType(TextFormField), 'Discard');
      await activate(tester, setupBack());
      await activate(tester, find.text('Get started'));
      expect(find.text('Lucas'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact name review in $language and $brightness', (
        tester,
      ) async {
        await configurePhone(tester);
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          ExampleApplicationWidget(
            concept: const Fitness(),
            journey: const Profile(10),
            initialBrightness: brightness,
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        final action = find.text(portuguese ? 'Continuar' : 'Continue');
        final bounds = tester.getRect(action);
        await activate(tester, find.text('Lucas'));
        tester.view.viewInsets = const FakeViewPadding(bottom: 232);
        await tester.pumpAndSettle();
        final field = find.byType(TextFormField);
        await tester.enterText(field, '   ');
        await tester.pumpAndSettle();
        final save = find.text('OK');
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(save), isSemantics(hasTapAction: false));
        await tester.enterText(field, '  João  ');
        await tester.pumpAndSettle();
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(336));
        await activate(tester, save);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.text('João'), findsOneWidget);
        expect(tester.getRect(action), bounds);
        await activate(tester, action);
        await activate(tester, action);
        expect(
          find.text(portuguese ? 'Sua semana, João' : 'Your week, João'),
          findsOneWidget,
        );
        await activate(tester, setupBack());
        await activate(tester, setupBack());
        expect(find.text('João'), findsOneWidget);
      });
    }
  }
}
