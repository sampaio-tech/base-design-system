import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/guided_setup_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/lunch_plan.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;
import 'journey_motion_test.dart' show configurePhone;

Future<void> openLunchScreen(WidgetTester tester, int index) async {
  await openIndex(tester);
  await activate(
    tester,
    find.descendant(
      of: find.byKey(const PageStorageKey('MyFitnessPal')),
      matching: find.text('All screens'),
    ),
  );
  await activate(tester, find.byKey(ValueKey('MyFitnessPal/screen/$index')));
}

Finder lunchDay(int index) => find.byType(LunchDayWidget).at(index);

Finder setupBack() => find.descendant(
  of: find.byType(SetupProgressWidget),
  matching: find.byType(BackButton),
);

Finder editorDay(String label) => find.descendant(
  of: find.byType(LunchEditorWidget),
  matching: find.bySemanticsLabel(label),
);

void expectDays(WidgetTester tester, List<int> expected) {
  final days = tester.widgetList<LunchDayWidget>(find.byType(LunchDayWidget));
  expect(days.length, 7);
  expect(days.where((day) => day.selected).map((day) => day.index), expected);
}

Future<void> advanceToFrequency(WidgetTester tester) async {
  await activate(tester, find.text('Continue'));
  await activate(tester, find.text('Continue'));
  expect(tester.widget<BaseRulerWidget>(find.byType(BaseRulerWidget)).value, 4);
}

void main() {
  test('Suggestions are not decisions and saved weekdays are immutable', () {
    const pending = PendingLunchPlan();
    expect(pending.days, isEmpty);
    final draft = pending.draft;
    expect(draft.days, {0, 1, 2, 3});
    final saved = draft.toggle(0).toggle(3).confirm();
    expect(saved, isA<ConfirmedLunchPlan>());
    expect(saved.days, {1, 2});
    expect(() => saved.days.add(6), throwsUnsupportedError);
    final deferred = saved.draft.toggle(1).toggle(2).confirm();
    expect(deferred, isA<DeferredLunchPlan>());
    expect(deferred.draft.days, isEmpty);
    expect(saved.days, {1, 2});
    expect(draft.days, {0, 1, 2, 3});
  });

  testWidgets('Not now discards edited suggestions through review and back', (
    tester,
  ) async {
    await openLunchScreen(tester, 7);
    expectDays(tester, [0, 1, 2, 3]);
    await activate(tester, lunchDay(6));
    await activate(tester, find.text('Not now'));
    await advanceToFrequency(tester);
    await activate(tester, find.text('Continue'));
    expectDays(tester, []);
    expect(find.text('No days set yet'), findsOneWidget);
    expect(find.text('Four lunches per week'), findsNothing);
    for (var step = 0; step < 4; step++) {
      await activate(tester, setupBack());
    }
    expectDays(tester, []);
    final actions = tester.widget<BaseStepActionsWidget>(
      find.byType(BaseStepActionsWidget),
    );
    expect(actions.onPressed, isNull);
    await activate(tester, lunchDay(4));
    await activate(tester, find.text('Use these days'));
    await advanceToFrequency(tester);
    await activate(tester, find.text('Continue'));
    expectDays(tester, [4]);
    expect(find.text('1 lunch per week'), findsOneWidget);
  });

  testWidgets('Lunch selection and logging frequency stay independent', (
    tester,
  ) async {
    await openLunchScreen(tester, 7);
    await activate(tester, lunchDay(0));
    await activate(tester, lunchDay(2));
    await activate(tester, find.text('Use these days'));
    await advanceToFrequency(tester);
    final ruler = find.byType(BaseRulerWidget);
    final ticks = find.descendant(
      of: ruler,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is GestureDetector && widget.onHorizontalDragUpdate != null,
      ),
    );
    await tester.ensureVisible(ticks);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(tester.getCenter(ticks));
    await gesture.moveBy(const Offset(-24, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-88, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<BaseRulerWidget>(ruler).value, 5);
    await activate(tester, find.text('Continue'));
    expectDays(tester, [1, 3]);
    await activate(tester, find.text('2 lunches per week'));
    expect(find.byType(EditableText), findsNothing);
    await activate(tester, editorDay('Sunday, 8'));
    final save = find.text('Save days');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    final position = tester.getCenter(save);
    await tester.tapAt(position);
    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(find.byType(LunchEditorWidget), findsNothing);
    expectDays(tester, [1, 3, 6]);
    expect(find.text('3 lunches per week'), findsOneWidget);
    await activate(tester, find.byTooltip('Switch theme'));
    expectDays(tester, [1, 3, 6]);
    await activate(tester, setupBack());
    expect(tester.widget<BaseRulerWidget>(ruler).value, 5);
    await activate(tester, find.text('Continue'));
    expectDays(tester, [1, 3, 6]);
  });

  testWidgets('Direct review uses the sample until an explicit decision', (
    tester,
  ) async {
    await openLunchScreen(tester, 11);
    expectDays(tester, [0, 1, 2, 3]);
    final summary = find.text('Four lunches per week');
    await activate(tester, lunchDay(1));
    expect(find.text('3 lunches per week'), findsOneWidget);
    await activate(tester, find.text('Cancel'));
    expectDays(tester, [0, 1, 2, 3]);
    await activate(tester, summary);
    await activate(tester, editorDay('Tuesday, 3'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectDays(tester, [0, 1, 2, 3]);
    await activate(tester, summary);
    for (final label in [
      'Monday, 2',
      'Tuesday, 3',
      'Wednesday, 4',
      'Thursday, 5',
    ]) {
      await activate(tester, editorDay(label));
    }
    await activate(tester, find.text('Plan later'));
    expectDays(tester, []);
    await activate(tester, find.text('No days set yet'));
    await activate(tester, editorDay('Saturday, 7'));
    await activate(tester, find.text('Save days'));
    expectDays(tester, [5]);
    await activate(tester, find.text('1 lunch per week'));
    final selected = editorDay('Saturday, 7');
    expect(
      tester.getSemantics(selected),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    await activate(tester, find.text('Cancel'));
    expectDays(tester, [5]);
  });

  testWidgets(
    'Sheet dismissal restores the originating review focus',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          concept: Fitness(),
          journey: Profile(12),
        ),
      );
      await tester.pumpAndSettle();
      final summary = find.text('Four lunches per week');
      await activate(tester, summary);
      await activate(tester, editorDay('Tuesday, 3'));
      await activate(tester, find.text('Cancel'));
      expectDays(tester, [0, 1, 2, 3]);
      expect(Focus.of(tester.element(summary)).hasFocus, isTrue);

      await activate(tester, summary);
      await activate(tester, editorDay('Tuesday, 3'));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final primary = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Save days'),
          matching: find.byType(FilledButton),
        ),
      );
      final font = primary.style!.textStyle!.resolve({})!;
      expect(font.fontFamily, 'UberMoveText-Medium');
      expect(font.fontFamilyFallback, ['Inter']);
      expect(font.fontSize, 18);
      final foreground = primary.style!.foregroundColor!.resolve({})!;
      final background = primary.style!.backgroundColor!.resolve({})!;
      final contrast =
          (foreground.computeLuminance() + .05) /
          (background.computeLuminance() + .05);
      expect(contrast < 1 ? 1 / contrast : contrast, greaterThanOrEqualTo(4.5));
      final start = tester.getTopLeft(sheet) + const Offset(200, 8);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 350));
      await gesture.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(find.text('3 lunches per week'), findsOneWidget);
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(200, 8),
        const Offset(0, 370),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expectDays(tester, [0, 1, 2, 3]);
      expect(Focus.of(tester.element(summary)).hasFocus, isTrue);

      await activate(tester, lunchDay(1));
      await activate(tester, find.text('Save days'));
      expectDays(tester, [0, 2, 3]);
      final opener = tester.widget<InkWell>(
        find.descendant(of: lunchDay(1), matching: find.byType(InkWell)),
      );
      expect(opener.focusNode!.hasFocus, isTrue);
      await activate(tester, lunchDay(1));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expectDays(tester, [0, 2, 3]);
      expect(opener.focusNode!.hasFocus, isTrue);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact reduced motion $language $brightness', (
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
            journey: const Profile(8),
            initialBrightness: brightness,
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        final action = find.text(
          portuguese ? 'Usar estes dias' : 'Use these days',
        );
        final header = find.byType(BackButton);
        final bounds = tester.getRect(action);
        final top = tester.getRect(header);
        await activate(tester, lunchDay(6));
        expectDays(tester, [0, 1, 2, 3, 6]);
        expect(tester.getRect(action), bounds);
        expect(tester.getRect(header), top);
        expect(tester.getSize(lunchDay(6)).width, greaterThanOrEqualTo(48));
        await activate(tester, action);
        for (var step = 0; step < 3; step++) {
          await activate(
            tester,
            find.text(portuguese ? 'Continuar' : 'Continue'),
          );
        }
        final summary = find.text(
          portuguese ? '5 almoços por semana' : '5 lunches per week',
        );
        await activate(tester, summary);
        await activate(
          tester,
          editorDay(portuguese ? 'Domingo, 8' : 'Sunday, 8'),
        );
        await activate(
          tester,
          find.text(portuguese ? 'Salvar dias' : 'Save days'),
        );
        expectDays(tester, [0, 1, 2, 3]);
        expect(
          find.text(portuguese ? 'Começar minha semana' : 'Start my week'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
