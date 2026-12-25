import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;
import 'gym_flow_test.dart' show pressGym;
import 'gym_motion_test.dart' show launchGym;

Future<GlobalKey> launchHevy(
  WidgetTester tester,
  HevyStage stage, {
  Brightness brightness = Brightness.dark,
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        hevyStart: stage,
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  testWidgets(
    'gallery catalog reaches the final row without moving header or dock',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const ExampleApplicationWidget(showFlows: true),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('gym')),
          matching: find.text('All screens'),
        ),
      );
      await pressGym(
        tester,
        find.byKey(ValueKey('gym/screen/${const GymHome().position}')),
      );
      final tabs = find.byType(TrainingTabsWidget);
      await pressGym(
        tester,
        find.descendant(of: tabs, matching: find.text('Exercises')),
      );
      final header = find.byType(BaseActionBarWidget);
      final dock = tester.getRect(tabs), bar = tester.getRect(header);
      final last = find.text('Lat pulldown');
      final row = find.ancestor(
        of: last,
        matching: find.byType(WorkoutRowWidget),
      );
      final start = tester.getRect(row);
      await frame(tester, key, 'catalog-start');
      await tester.dragFrom(const Offset(190, 575), const Offset(0, -295));
      await tester.pumpAndSettle();
      expect(tester.getRect(row).bottom, lessThan(start.bottom));
      expect(tester.getRect(row).bottom, lessThanOrEqualTo(dock.top));
      expect(tester.getRect(row).top, greaterThan(bar.bottom));
      expect(tester.getRect(tabs), dock);
      expect(tester.getRect(header), bar);
      expect(last.hitTestable(), findsOneWidget);
      await frame(tester, key, 'catalog-end');
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(find.text('Working sets'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets('load editor rejects invalid values and swipe cancels changes', (
    tester,
  ) async {
    final key = await launchGym(tester, const GymExercise());
    await pressGym(tester, find.text('20').last);
    final sheet = find.byType(BaseAdaptiveSheetWidget);
    await tester.enterText(find.byType(TextFormField), '99');
    await tester.pumpAndSettle();
    await frame(tester, key, 'load');
    await tester.dragFrom(
      tester.getTopLeft(sheet) + const Offset(192, 9),
      const Offset(0, 288),
    );
    await tester.pumpAndSettle();
    expect(find.text('99'), findsNothing);
    await pressGym(tester, find.text('20').last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 294);
    for (final value in ['-1', '1000', '35']) {
      await tester.enterText(find.byType(TextFormField), value);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(sheet, value == '35' ? findsNothing : findsOneWidget);
    }
    expect(find.text('35'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'plan changes animate and survive a cancelled and completed review swipe',
    (tester) async {
      final key = await launchHevy(tester, const HevyPlans());
      final monthly = find.text('Monthly');
      await tester.tap(monthly);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 65));
      await frame(tester, key, 'selection');
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(monthly),
        isSemantics(isSelected: true, isChecked: true, hasTapAction: true),
      );
      await tester.tap(find.text('Subscribe monthly'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      final review = find.text('Review monthly plan');
      expect(tester.getTopLeft(review).dx, inExclusiveRange(22, 402));
      await frame(tester, key, 'forward');
      await tester.pumpAndSettle();
      await swipe(tester, 95, key);
      expect(review, findsOneWidget);
      await swipe(tester, 295, key);
      expect(
        tester.getSemantics(monthly),
        isSemantics(isSelected: true, isChecked: true),
      );
    },
    variant: ios,
  );
  testWidgets('the routine sheet supports dismissal and keyboard submission', (
    tester,
  ) async {
    final key = await launchHevy(
      tester,
      const HevyRoutine(),
      brightness: Brightness.light,
    );
    await pressGym(tester, find.byTooltip('Name a copy'));
    final sheet = find.byType(BaseAdaptiveSheetWidget);
    final field = find.byType(TextFormField);
    final initial = tester
        .widget<EditableText>(find.byType(EditableText))
        .controller
        .text;
    await tester.enterText(field, 'Changed');
    await tester.pumpAndSettle();
    await frame(tester, key, 'sheet');
    await tester.dragFrom(
      tester.getTopLeft(sheet) + const Offset(200, 7),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(initial, 'Upper A (copy)');
    expect(find.text('Upper A'), findsOneWidget);
    await pressGym(tester, find.byTooltip('Name a copy'));
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.viewInsets = const FakeViewPadding(bottom: 214);
    tester.view.padding = const FakeViewPadding(top: 62);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Morning');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text('Morning'), findsWidgets);
  }, variant: ios);
  testWidgets(
    'search focus and filter remain usable with keyboard and large text',
    (tester) async {
      final key = await launchHevy(tester, const HevyDiscover());
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final header = find.byType(BaseActionBarWidget);
      final top = tester.getTopLeft(header);
      await tester.enterText(find.byType(TextField), 'Bruno');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(header), top);
      expect(find.text('Ana Martins'), findsNothing);
      expect(find.text('Bruno Reis'), findsOneWidget);
      await frame(tester, key, 'compact');
      await pressGym(tester, find.byTooltip('Search'));
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.controller.text, isEmpty);
      expect(input.focusNode.hasFocus, isTrue);
      expect(find.text('Ana Martins'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'rest controls count only when running and accept repeated taps',
    (tester) async {
      await launchHevy(tester, const HevyRest());
      await pressGym(tester, find.text('Pause'));
      await pressGym(tester, find.text('+15 s'));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('01:15'), findsOneWidget);
      await pressGym(tester, find.text('Resume'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('01:13'), findsOneWidget);
      await pressGym(tester, find.text('Skip rest'));
      expect(find.text('Finish'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'reduced motion opens the selected plan without a sliding frame',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchHevy(tester, const HevyPlans(), brightness: Brightness.light);
      for (final text in ['Monthly', 'Annual', 'Monthly']) {
        await tester.tap(find.text(text));
        await tester.pump();
        expect(
          tester.getSemantics(find.text(text)),
          isSemantics(isSelected: true, isChecked: true),
        );
      }
      await tester.tap(find.text('Subscribe monthly'));
      await tester.pump();
      await tester.pump();
      final title = find.text('Review monthly plan');
      final first = tester.getRect(title);
      await tester.pumpAndSettle();
      expect(tester.getRect(title), first);
      expect(first.left, 20);
    },
    variant: ios,
  );
}
