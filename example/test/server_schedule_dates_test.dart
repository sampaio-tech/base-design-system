import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:base_design_system_example/server_life/server_copy.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:base_design_system_example/server_life/shift_entry_widget.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;
import 'server_motion_test.dart' show launchServer;
import 'server_payment_test.dart' show paymentReport;

ShiftBook schedule(WidgetTester tester) =>
    tester.widget<OrganizationWidget>(find.byType(OrganizationWidget)).items;

void selectDay(WidgetTester tester, DateTime day) {
  tester
      .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
      .onDateTimeChanged(day);
}

Finder action(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is IconButton && widget.tooltip == tooltip,
);

Rect checkLabel(WidgetTester tester, String label) {
  final target = find.text(label);
  final paragraph = tester.renderObject<RenderParagraph>(target);
  expect(paragraph.didExceedMaxLines, isFalse);
  for (final word in RegExp(r'\S+').allMatches(label)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .01));
      expect(box.right, lessThanOrEqualTo(paragraph.size.width + .1));
      expect(box.bottom, lessThanOrEqualTo(paragraph.size.height + .1));
    }
  }
  return tester.getRect(target);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const english = EnglishServerCopy();
  const portuguese = PortugueseServerCopy();

  test('Schedule endpoints distinguish years before comparing months', () {
    final first = DateTime(2025, 12, 31), last = DateTime(2026);
    expect(
      english.scheduleRange(first, last),
      'December 31, 2025 – January 1, 2026',
    );
    expect(
      portuguese.scheduleRange(first, last),
      '31 de dezembro de 2025 a 1 de janeiro de 2026',
    );
    final leap = DateTime(2024, 2, 29), march = DateTime(2024, 3);
    expect(english.scheduleRange(leap, march), 'February 29 – March 1');
    expect(
      portuguese.scheduleRange(leap, march),
      '29 de fevereiro – 1 de março',
    );
    expect(ShiftBook([]).spansYears, isFalse);
    final window = PayReviews.period(DateTime(2024, 3, 1, 23), 0);
    expect(window.start, DateTime(2024, 2, 24));
    expect(window.end, march);
    const job = ServiceJob(role: 'Server');
    final partial = ShiftBook([
      Shift(day: leap, job: job, recordsHours: false),
      Shift(day: march, job: job),
    ]);
    expect(partial.spansYears, isFalse);
    expect(partial.period(march, 0).hasCompleteHours, isFalse);
    expect(partial.period(DateTime(2025), 0).items, isEmpty);
  });

  testWidgets(
    'Payment arrows keep checked receipts independent of the year boundary',
    (tester) async {
      await launchServer(tester, const ServerPayment());
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(IncomeReportWidget)),
      );
      final previous = action(labels.previousPageTooltip);
      final next = action(labels.nextPageTooltip);
      await pressGym(tester, find.text('Mark as checked'));
      for (final button in [previous, next]) {
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
      }
      for (int index = 0; index < 15; index++) {
        await pressGym(tester, next);
      }
      expect(paymentReport(tester).date, DateTime(2027, 1, 10));
      expect(paymentReport(tester).book.items, isEmpty);
      expect(paymentReport(tester).slip, isNull);
      expect(find.text('December 28 2026 – January 10 2027'), findsOneWidget);
      for (int index = 0; index < 15; index++) {
        await pressGym(tester, previous);
      }
      expect(paymentReport(tester).date, DateTime(2026, 6, 14));
      expect(paymentReport(tester).slip, 90000);
      expect(find.text('Checked'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'Schedule keyboard controls recover focus after a dismissed date picker',
    (tester) async {
      await launchServer(tester, const ServerSchedule());
      final header = action('Add shift');
      final footer = find.text('Add shift');
      final headerFocus = Focus.of(
        tester.element(
          find.descendant(of: header, matching: find.byIcon(Icons.add)),
        ),
      );
      final footerFocus = Focus.of(tester.element(footer));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final original = schedule(tester);
      Future<void> enter(FocusNode focus) async {
        focus.requestFocus();
        await tester.pumpAndSettle();
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
      }

      final duplicate = tester.widget<IconButton>(header).onPressed!;
      await enter(headerFocus);
      duplicate();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(headerFocus.hasFocus, isTrue);

      await enter(footerFocus);
      Future<void> pull(double distance) async {
        final drag = await tester.startGesture(
          tester.getTopLeft(sheet) + const Offset(195, 7),
        );
        await drag.moveBy(const Offset(0, 24));
        await tester.pump();
        await drag.moveBy(Offset(0, distance));
        await tester.pump(const Duration(milliseconds: 350));
        await drag.up();
        await tester.pumpAndSettle();
      }

      await pull(30);
      expect(sheet, findsOneWidget);
      await pull(600);
      expect(sheet, findsNothing);
      expect(footerFocus.hasFocus, isTrue);
      expect(schedule(tester), same(original));

      await enter(footerFocus);
      selectDay(tester, DateTime(2027, 1, 1));
      final save = find.descendant(
        of: sheet,
        matching: find.byType(BasePressButtonWidget),
      );
      final obsolete = tester.widget<BasePressButtonWidget>(save).onPressed!;
      await pressGym(tester, save);
      obsolete();
      await tester.pumpAndSettle();
      expect(schedule(tester).items.length, 6);
      expect(schedule(tester).items.first.day, DateTime(2027, 1, 1));
      expect(footerFocus.hasFocus, isTrue);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );

  for (final language in ['en', 'pt']) {
    final pt = language == 'pt';
    final add = pt ? 'Adicionar turno' : 'Add shift';
    final initial = pt ? '16 a 21 de junho' : 'June 16–21';
    final heading = pt
        ? '16 de junho de 2026 a 16 de junho de 2027'
        : 'June 16, 2026 – June 16, 2027';
    final early = pt ? 'Terça, 16 de junho de 2026' : 'Tuesday, June 16, 2026';
    final late = pt
        ? 'Quarta, 16 de junho de 2027'
        : 'Wednesday, June 16, 2027';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets('Schedule dates $language $brightness $scale', (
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
              serverStart: const ServerSchedule(),
              locale: Locale(language),
              initialBrightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(initial), findsOneWidget);
          final before = schedule(tester);
          expect(before.minutes, 1800);
          expect(before.items.length, 5);
          expect(
            tester.getSize(action(add)).shortestSide,
            greaterThanOrEqualTo(48),
          );
          await pressGym(tester, action(add));
          selectDay(tester, DateTime(2028, 2, 29));
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(schedule(tester), same(before));
          await pressGym(tester, find.text(add));
          selectDay(tester, DateTime(2027, 6, 16, 18, 30));
          await pressGym(
            tester,
            find.descendant(
              of: find.byType(BaseAdaptiveSheetWidget),
              matching: find.byType(BasePressButtonWidget),
            ),
          );
          final updated = schedule(tester);
          expect(updated.items.first.day, DateTime(2027, 6, 16));
          expect(updated.items.skip(1), orderedEquals(before.items));
          expect(updated.minutes, 2160);
          expect(
            checkLabel(tester, heading).bottom,
            lessThanOrEqualTo(checkLabel(tester, early).top),
          );
          await tester.ensureVisible(find.text(late));
          await tester.pumpAndSettle();
          checkLabel(tester, late);
          final row = find
              .ancestor(of: find.text(late), matching: find.byType(InkWell))
              .first;
          expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
          expect(
            find.bySemanticsLabel(RegExp(RegExp.escape(late))),
            findsOneWidget,
          );
          await pressGym(tester, find.text(late));
          expect(
            tester
                .widget<ShiftEntryWidget>(find.byType(ShiftEntryWidget))
                .shift,
            same(updated.items.first),
          );
          expect(
            find.text(pt ? '16 de junho de 2027' : 'June 16, 2027'),
            findsWidgets,
          );
          await pressGym(tester, find.byType(BackButton));
          await tester.ensureVisible(find.text(early));
          await tester.pumpAndSettle();
          final focus = Focus.of(tester.element(find.text(early)));
          focus.requestFocus();
          await tester.pumpAndSettle();
          expect(focus.hasFocus, isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<ShiftEntryWidget>(find.byType(ShiftEntryWidget))
                .shift,
            same(before.items.last),
          );
          await pressGym(tester, find.byType(BackButton));
          expect(schedule(tester), same(updated));
          expect(tester.takeException(), isNull);
        }, variant: ios);
      }
    }
  }
}
