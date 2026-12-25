import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'server_motion_test.dart' show launchServer;

BaseStepActionsWidget paymentAction(WidgetTester tester) =>
    tester.widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget));

IncomeReportWidget paymentReport(WidgetTester tester) =>
    tester.widget<IncomeReportWidget>(find.byType(IncomeReportWidget));

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const job = ServiceJob(role: 'Server');
  final sample = ShiftBook.sample(job);
  final june = PayReviews.period(DateTime(2026, 6, 14), 1);
  final later = PayReviews.period(DateTime(2026, 6, 28), 1);

  test('Only the sample fortnight has a supplied amount', () {
    final reviews = PayReviews.sample();
    expect(june.start, DateTime(2026, 6, 1));
    expect(june.end, DateTime(2026, 6, 14));
    expect(reviews[june], (cents: 90000, checked: false));
    expect(
      reviews[PayReviews.period(DateTime(2026, 6, 14, 18), 1)],
      reviews[june],
    );
    for (final key in [
      later,
      PayReviews.period(DateTime(2026, 6, 14), 0),
      PayReviews.period(DateTime(2026, 6, 14), 2),
      PayReviews.period(DateTime(2027, 6, 14), 1),
    ]) {
      expect(reviews[key], isNull);
    }
    final crossing = PayReviews.period(DateTime(2027, 1, 2), 0);
    expect(crossing.start, DateTime(2026, 12, 27));
    expect(crossing.end, DateTime(2027, 1, 2));
    expect(reviews.enter(crossing, 0)[crossing]?.cents, 0);
    expect(reviews[crossing], isNull);
  });

  test('Empty, missing and incomplete records cannot be confirmed', () {
    final reviews = PayReviews.sample().enter(later, 0);
    final first = Shift(day: later.start, job: job);
    final last = Shift(day: later.end, job: job, recordsHours: false);
    final week = PayReviews.period(later.end, 0);
    expect(reviews.confirm(later, sample), same(reviews));
    final partial = ShiftBook([first, last]);
    expect(reviews.confirm(later, partial), same(reviews));
    final complete = ShiftBook([first, Shift(day: later.end, job: job)]);
    expect(reviews.confirm(week, complete), same(reviews));
    final confirmed = reviews.confirm(later, complete);
    expect(confirmed[later], (cents: 0, checked: true));
    expect(confirmed.confirm(later, complete), same(confirmed));
    expect(confirmed.enter(later, 0), same(confirmed));
    expect(confirmed.enter(later, 1)[later], (cents: 1, checked: false));
  });

  test('Only impacted reviews reopen when payroll shifts change or move', () {
    final last = Shift(day: later.end, job: job);
    final book = sample.save(last);
    final week = PayReviews.period(later.end, 0);
    final reviews = PayReviews.sample()
        .enter(later, 9000)
        .enter(week, 9000)
        .confirm(june, book)
        .confirm(later, book)
        .confirm(week, book);
    expect(reviews[week]?.checked, isTrue);
    expect(
      reviews.revise(last, last.change(note: 'Note', cash: 500)),
      same(reviews),
    );
    final changed = reviews.revise(last, last.change(pause: 30));
    expect(changed[later], (cents: 9000, checked: false));
    expect(changed[week]?.checked, isFalse);
    expect(changed[june], (cents: 90000, checked: true));
    final moved = reviews.revise(last, last.change(day: june.start));
    expect(moved[june]?.checked, isFalse);
    expect(moved[later]?.checked, isFalse);
    expect(reviews.revise(null, last)[later]?.checked, isFalse);
    expect(reviews[june]?.checked, isTrue);
  });

  testWidgets('A partial book never presents the subtotal as full pay', (
    tester,
  ) async {
    await configurePhone(tester);
    final partial = sample.save(
      Shift(day: june.start, job: job, recordsHours: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: IncomeReportWidget(
              stage: const ServerPayment(),
              book: partial,
              date: june.end,
              period: 1,
              filter: 0,
              changePeriod: (_) {},
              changeFilter: (_) {},
              open: (_) {},
              select: (_) {},
              navigate: (_) {},
              slip: 91000,
              editSlip: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text(r'R$ 910.00'), findsOneWidget);
    expect(find.text(r'R$ 900.00'), findsNothing);
    expect(find.text(r'R$ 10.00'), findsNothing);
    expect(find.textContaining('Some shifts have no hours'), findsOneWidget);
  });

  testWidgets('Month navigation restores the original month to date', (
    tester,
  ) async {
    await launchServer(tester, const ServerTotals());
    await pressGym(tester, find.text('Month'));
    await pressGym(tester, find.text('Check pay'));
    final labels = MaterialLocalizations.of(
      tester.element(find.byType(IncomeReportWidget)),
    );
    expect(paymentReport(tester).date, june.end);
    expect(paymentReport(tester).slip, isNull);
    expect(paymentAction(tester).onPressed, isNull);
    await pressGym(tester, find.byTooltip(labels.previousPageTooltip));
    expect(paymentReport(tester).date, DateTime(2026, 5, 31));
    await pressGym(tester, find.byTooltip(labels.nextPageTooltip));
    expect(paymentReport(tester).date, june.end);
    expect(paymentReport(tester).book.wages, 90000);
    expect(paymentReport(tester).slip, isNull);
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Week'));
    await pressGym(tester, find.text('Check pay'));
    expect(paymentReport(tester).book.wages, 45000);
    await pressGym(tester, find.text('Pay slip amount'));
    await tester.enterText(find.byType(TextFormField), '456.78');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(r'R$ 6.78'), findsOneWidget);
    final obsolete = paymentAction(tester).onPressed!;
    await pressGym(tester, find.byTooltip(labels.previousPageTooltip));
    await pressGym(tester, find.byTooltip(labels.nextPageTooltip));
    obsolete();
    await tester.pumpAndSettle();
    expect(paymentAction(tester).onPressed, isNotNull);
    await pressGym(tester, find.text('Mark as checked'));
    await pressGym(tester, find.byTooltip(labels.previousPageTooltip));
    expect(paymentReport(tester).date, DateTime(2026, 6, 7));
    expect(paymentReport(tester).slip, isNull);
    await pressGym(tester, find.byTooltip(labels.nextPageTooltip));
    expect(paymentReport(tester).slip, 45678);
    expect(find.text('Checked'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'Keyboard editing, cancellation and route gestures preserve receipts',
    (tester) async {
      final key = await launchServer(tester, const ServerMore());
      await pressGym(tester, find.text('Payments'));
      final row = find.text('Pay slip amount');
      final focus = Focus.of(tester.element(row));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '18.24');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(paymentReport(tester).slip, 90000);
      expect(focus.hasFocus, isTrue);
      await pressGym(tester, find.text('Mark as checked'));
      await swipe(tester, 95, key);
      expect(paymentReport(tester).slip, 90000);
      await swipe(tester, 295, key);
      expect(find.text('Checked'), findsOneWidget);
      await pressGym(tester, find.text('Payments'));
      expect(paymentAction(tester).onPressed, isNull);
      await pressGym(tester, row);
      await tester.enterText(find.byType(TextFormField), '895.01');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(r'− R$ 4.99'), findsOneWidget);
      expect(paymentAction(tester).onPressed, isNotNull);
    },
    variant: ios,
  );

  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final title = portuguese ? 'Valor no holerite' : 'Pay slip amount';
    final check = portuguese ? 'Marcar como conferido' : 'Mark as checked';
    final checked = portuguese ? 'Conferido' : 'Checked';
    final missing = portuguese ? 'Não informado' : 'Not entered';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets('Separate payment windows $language $brightness $scale', (
          tester,
        ) async {
          await configurePhone(tester);
          final compact = scale > 1;
          tester.view.physicalSize = compact
              ? const Size(320, 568)
              : const Size(390, 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: compact);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              serverStart: const ServerPayment(),
              initialBrightness: brightness,
              locale: Locale(language),
            ),
          );
          await tester.pumpAndSettle();
          final labels = MaterialLocalizations.of(
            tester.element(find.byType(IncomeReportWidget)),
          );
          final previous = find.byTooltip(labels.previousPageTooltip);
          final next = find.byTooltip(labels.nextPageTooltip);
          for (final target in [
            for (final tooltip in [
              labels.previousPageTooltip,
              labels.nextPageTooltip,
            ])
              find.byWidgetPredicate(
                (widget) => widget is IconButton && widget.tooltip == tooltip,
              ),
            find.byType(FilledButton),
          ]) {
            expect(
              tester.getSize(target).shortestSide,
              greaterThanOrEqualTo(48),
            );
          }
          expect(paymentReport(tester).book.minutes, 3600);
          expect(paymentReport(tester).slip, 90000);
          final stale = paymentAction(tester).onPressed!;
          await tester.tap(find.text(check));
          await tester.tap(find.text(check));
          await tester.pumpAndSettle();
          expect(find.text(checked), findsOneWidget);
          await pressGym(tester, next);
          stale();
          await tester.pumpAndSettle();
          expect(paymentReport(tester).date, later.end);
          expect(paymentReport(tester).book.items, isEmpty);
          expect(paymentReport(tester).slip, isNull);
          expect(find.text(missing), findsOneWidget);
          expect(paymentAction(tester).onPressed, isNull);
          await pressGym(tester, find.text(title));
          final field = find.byType(TextFormField);
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText))
                .controller
                .text,
            isEmpty,
          );
          await tester.enterText(field, '21');
          await pressGym(tester, find.text(labels.cancelButtonLabel));
          expect(paymentReport(tester).slip, isNull);
          await pressGym(tester, find.text(title));
          await tester.enterText(field, portuguese ? '0,00' : '0.00');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(paymentReport(tester).slip, 0);
          expect(paymentAction(tester).onPressed, isNull);
          await pressGym(tester, previous);
          expect(paymentReport(tester).slip, 90000);
          expect(find.text(checked), findsOneWidget);
          await pressGym(tester, next);
          expect(paymentReport(tester).slip, 0);
          expect(tester.takeException(), isNull);
        }, variant: ios);
      }
    }
  }
}
