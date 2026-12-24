import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:base_design_system_example/server_life/server_flow_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launch(WidgetTester tester, ServerStage stage) async {
  configureGym(tester);
  await tester.pumpWidget(ExampleApplicationWidget(serverStart: stage));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every ServerLife stage opens through the index and resets', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
    await tester.pumpAndSettle();
    await pressGym(
      tester,
      find.descendant(
        of: find.byKey(const PageStorageKey('serverLife')),
        matching: find.text('All screens'),
      ),
    );
    for (final (index, stage) in ServerStage.order.indexed) {
      await pressGym(tester, find.byKey(ValueKey('serverLife/screen/$index')));
      expect(
        tester.widget<ServerFlowWidget>(find.byType(ServerFlowWidget)).initial,
        stage,
      );
      if (stage is ServerTips) {
        await pressGym(tester, find.text('5'));
        await pressGym(tester, find.byTooltip('Switch theme'));
        expect(find.text(r'R$ 5.00'), findsWidgets);
        await pressGym(tester, find.byTooltip('Reset entry screen'));
        expect(find.text(r'R$ 120.00'), findsWidgets);
      }
      await pressGym(tester, find.byTooltip('Flows'));
    }
  });
  testWidgets('setup carries job choices and reminder settings into calendar', (
    tester,
  ) async {
    await launch(tester, const ServerWelcome());
    await pressGym(tester, find.text('Get started'));
    await pressGym(tester, find.text('Delivery or transport'));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.byType(Switch).last);
    await pressGym(tester, find.text('Continue'));
    expect(find.text('Courier'), findsOneWidget);
    await pressGym(tester, find.text('Save job'));
    await pressGym(tester, find.text('Continue with Google'));
    expect(find.textContaining('Local example'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, find.text('Enable reminders'));
    expect(find.text('Log shift'), findsOneWidget);
  });
  testWidgets(
    'editing tips updates calendar and reports without duplicate wages',
    (tester) async {
      await launch(tester, const ServerCalendar());
      await pressGym(tester, find.text('Bistrô Central'));
      await pressGym(tester, find.text('Edit shift'));
      await pressGym(tester, find.text('Add tips'));
      for (final digit in ['1', '5', '0', '.', '2', '5']) {
        await pressGym(tester, find.text(digit));
      }
      expect(find.text(r'R$ 150.25'), findsWidgets);
      await pressGym(tester, find.text('Review shift'));
      expect(find.text(r'R$ 290.25'), findsWidgets);
      await pressGym(tester, find.text('Save shift'));
      expect(find.text(r'R$ 2,430.25'), findsOneWidget);
      await pressGym(tester, find.text('Totals'));
      expect(find.text(r'R$ 2,430.25'), findsOneWidget);
      expect(find.text(r'R$ 900'), findsOneWidget);
      await pressGym(tester, find.text('Week'));
      expect(find.text('5 shifts · 30 hours'), findsOneWidget);
    },
  );
  testWidgets(
    'forecast and goal respond to edits, scheduled work is not income',
    (tester) async {
      await launch(tester, const ServerForecast());
      expect(find.text(r'R$ 5,040'), findsOneWidget);
      await pressGym(tester, find.text('Simulate extra shifts'));
      await pressGym(tester, find.text('+'));
      expect(find.text(r'R$ 5,760'), findsOneWidget);
      await pressGym(tester, find.text('Add to calendar'));
      expect(find.text('8'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(r'R$ 2,400'), findsOneWidget);
      await pressGym(tester, find.text('Goals'));
      await pressGym(tester, find.text('Goal'));
      await tester.enterText(find.byType(TextFormField), '4800');
      await tester.pump();
      await pressGym(tester, find.byType(FilledButton).last);
      expect(find.text('50%'), findsOneWidget);
    },
  );
  testWidgets('compare hourly averages, cycle filters and inspect pay', (
    tester,
  ) async {
    await launch(tester, const ServerCompare());
    expect(find.text(r'R$ 44.17/h'), findsOneWidget);
    await pressGym(tester, find.text('Locations'));
    expect(find.text('Bistrô Central'), findsWidgets);
    await pressGym(tester, find.text('Change filters'));
    await pressGym(tester, find.text('Week'));
    expect(find.text('5 shifts · 30 h'), findsOneWidget);
  });
  testWidgets(
    'subscription stays illustrative and selected plan survives back',
    (tester) async {
      await launch(tester, const ServerBenefits());
      await pressGym(tester, find.byTooltip('Compare plans'));
      await pressGym(tester, find.text('Monthly'));
      await pressGym(tester, find.text('Subscribe monthly'));
      expect(find.text('Review monthly plan'), findsOneWidget);
      await pressGym(tester, find.text('Subscribe monthly'));
      expect(find.textContaining('Local example'), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Subscribe monthly'), findsOneWidget);
    },
  );
  test(
    'shift arithmetic uses cents, subtracts breaks and handles midnight',
    () {
      const job = ServiceJob(role: 'Server');
      final book = ShiftBook.sample(job);
      expect(book.income, 240000);
      expect(book.wages, 90000);
      expect(book.minutes, 3600);
      expect(book.hourly, 4000);
      final shift = Shift(
        day: DateTime(2026, 6, 14),
        job: job,
        start: 1320,
        end: 240,
        pause: 30,
      );
      expect(shift.minutes, 330);
      expect(shift.wage, 8250);
      expect(shift.income, 25250);
      expect(book.save(shift, replacing: book.items.first).income, 239250);
    },
  );
  testWidgets('compact Portuguese screens tolerate enlarged text', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final stage in ServerStage.order) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(stage),
          serverStart: stage,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: stage.runtimeType.toString(),
      );
    }
  });
}
