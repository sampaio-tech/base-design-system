import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/gym/report_chart_widget.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> launchServer(
  WidgetTester tester,
  ServerStage initial, {
  Brightness brightness = Brightness.dark,
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        serverStart: initial,
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test('periods span year boundaries without including the following day', () {
    const job = ServiceJob(role: 'Server');
    final book = ShiftBook([
      for (final day in [-13, -12, -6, -5, 1, 2])
        Shift(day: DateTime(2026, 1, day), job: job),
    ]);
    final first = DateTime(2026);
    expect(book.period(first, 0).items.length, 2);
    expect(book.period(first, 1).items.length, 4);
    expect(book.period(first, 2).items.length, 1);
    final zero = Shift(
      day: first,
      job: job,
      cash: 0,
      card: 0,
      share: 0,
      start: 600,
      end: 600,
    );
    expect(ShiftBook([zero]).trend, [0, 0]);
  });
  testWidgets(
    'profile choice persists across cancelled and completed interactive back',
    (tester) async {
      final key = await launchServer(tester, const ServerProfile());
      final choice = find.text('Delivery or transport');
      await tester.tap(choice);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 65));
      await frame(tester, key, 'selection');
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(choice),
        isSemantics(isSelected: true, isChecked: true),
      );
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(
        tester.getTopLeft(find.text('Cash tips')).dx,
        inExclusiveRange(63, 402),
      );
      await frame(tester, key, 'forward');
      await tester.pumpAndSettle();
      await swipe(tester, 95, key);
      expect(find.text('Cash tips'), findsOneWidget);
      await swipe(tester, 295, key);
      expect(tester.getSemantics(choice), isSemantics(isChecked: true));
    },
    variant: ios,
  );
  testWidgets('shift list reaches its last day with fixed dock and opens it', (
    tester,
  ) async {
    final key = await launchServer(
      tester,
      const ServerShifts(),
      brightness: Brightness.light,
    );
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    final header = find.byType(BaseActionBarWidget),
        dock = find.byType(TrainingTabsWidget);
    final top = tester.getRect(header), bottom = tester.getRect(dock);
    final last = find.text('June 2');
    final before = tester.getRect(last);
    for (var i = 0; i < 3; i++) {
      await tester.dragFrom(const Offset(140, 380), const Offset(0, -240));
      await tester.pumpAndSettle();
    }
    expect(tester.getRect(last).bottom, lessThan(before.bottom));
    expect(tester.getRect(last).bottom, lessThanOrEqualTo(bottom.top));
    expect(tester.getRect(header), top);
    expect(tester.getRect(dock), bottom);
    await frame(tester, key, 'list');
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.text('Edit shift'), findsOneWidget);
  }, variant: ios);
  testWidgets(
    'amount sheet cancels a draft and accepts exact decimal input above a compact keyboard',
    (tester) async {
      final key = await launchServer(tester, const ServerGoals());
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      await pressGym(tester, find.text('Goal'));
      await tester.enterText(find.byType(TextFormField), '4800');
      await tester.pumpAndSettle();
      await frame(tester, key, 'sheet');
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(196, 7),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(find.text('44%'), findsOneWidget);
      await pressGym(tester, find.text('Goal'));
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      for (final text in ['-2', '0', '1.234', '4800,00']) {
        await tester.enterText(find.byType(TextFormField), text);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(sheet, text == '4800,00' ? findsNothing : findsOneWidget);
      }
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'tip keypad preserves cents on returning from review and rejects negative net',
    (tester) async {
      final key = await launchServer(tester, const ServerTips());
      final share = find.text('Team tip-out').last;
      await pressGym(tester, share);
      expect(
        tester.getSemantics(share),
        isSemantics(isChecked: true, isSelected: true, hasTapAction: true),
      );
      for (final digit in ['2', '0', '0']) {
        await pressGym(tester, find.text(digit));
      }
      final action = find.descendant(
        of: find.byType(BaseStepActionsWidget),
        matching: find.byType(FilledButton),
      );
      expect(tester.widget<FilledButton>(action).onPressed, isNull);
      await pressGym(tester, find.byIcon(Icons.backspace_outlined));
      await pressGym(tester, find.text('.'));
      await pressGym(tester, find.text('2'));
      await pressGym(tester, find.text('5'));
      expect(find.text(r'R$ 159.75'), findsOneWidget);
      await pressGym(tester, find.text('Review shift'));
      expect(find.text(r'R$ 249.75'), findsWidgets);
      await swipe(tester, 295, key);
      expect(find.text(r'R$ 159.75'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'reduced motion switches the chart period and filter sheet returns to the report',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchServer(tester, const ServerTotals());
      final chart = find.byType(ReportChartWidget);
      expect(tester.widget<ReportChartWidget>(chart).values.length, 10);
      await tester.tap(find.text('Week'));
      await tester.pump();
      expect(tester.widget<ReportChartWidget>(chart).values.length, 5);
      expect(tester.widget<ReportChartWidget>(chart).values.last, 1);
      await pressGym(tester, find.text('Net tips'));
      await pressGym(tester, find.text('Locations'));
      await pressGym(tester, find.text('Change filters'));
      await pressGym(tester, find.text('Fortnight'));
      expect(find.text('10 shifts · 60 h'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets('time wheel reopens on the committed time after cancellation', (
    tester,
  ) async {
    await launchServer(tester, const ServerHours());
    await pressGym(tester, find.text('17:00'));
    final wheel = find.byType(CupertinoDatePicker);
    expect(tester.widget<CupertinoDatePicker>(wheel).initialDateTime.hour, 17);
    await tester.dragFrom(
      tester.getCenter(wheel) - const Offset(45, 0),
      const Offset(0, -40),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.byType(TextButton).last);
    await pressGym(tester, find.text('17:00'));
    expect(tester.widget<CupertinoDatePicker>(wheel).initialDateTime.hour, 17);
  }, variant: ios);
}
