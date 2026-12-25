import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:base_design_system_example/server_life/shift_entry_widget.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:base_design_system_example/server_life/service_setup_widget.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'server_motion_test.dart' show launchServer;

Shift currentShift(WidgetTester tester) =>
    tester.widget<ShiftEntryWidget>(find.byType(ShiftEntryWidget)).shift;

ShiftBook calendarBook(WidgetTester tester) => tester
    .widget<ServiceCalendarWidget>(find.byType(ServiceCalendarWidget))
    .book;

void main() {
  const job = ServiceJob(role: 'Server');
  final day = DateTime(2026, 6, 14);
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test('the minute boundary, overnight break and clock range are explicit', () {
    final shift = Shift.newEntry(day: day, job: job, recordsHours: true);
    expect(shift.wage, 9000);
    final overnight = shift.change(start: 1439, end: 1, pause: 1);
    expect(overnight.minutes, 1);
    expect(overnight.wage, 25);
    expect(overnight.canSave, isTrue);
    for (final invalid in [
      overnight.change(pause: 2),
      overnight.change(pause: 3),
      overnight.change(pause: -1),
      overnight.change(start: -1),
      overnight.change(end: 1440),
      overnight.change(end: 1439),
    ]) {
      expect(invalid.minutes, 0);
      expect(invalid.canSave, isFalse);
    }
  });

  test('untimed tips affect revenue but never hourly rates or comparisons', () {
    final blank = Shift.newEntry(day: day, job: job, recordsHours: false);
    expect(blank.canSave, isFalse);
    final lunch = blank.change(dinner: false, cash: 500, share: 50);
    expect(lunch.canSave, isTrue);
    expect(lunch.change(share: 501).canSave, isFalse);
    expect(lunch.wage, 0);
    expect(lunch.income, 450);
    final dinner = Shift(day: day, job: job);
    final book = ShiftBook([dinner, lunch]);
    expect(book.income, 26450);
    expect(book.wages, 9000);
    expect(book.minutes, 360);
    expect(book.hourly, 4333);
    expect(
      HourlyComparison(book, (item) => item.dinner ? 'D' : 'L').difference,
      isNull,
    );
    final edited = book.save(lunch.change(card: 250), replacing: lunch);
    expect(edited.income, 26700);
    expect(edited.items.length, 2);
    expect(edited.hourly, 4333);
    expect(edited.items, contains(dinner));
  });

  testWidgets('field choices roll back on back and require an income source', (
    tester,
  ) async {
    final key = await launchServer(tester, const ServerMore());
    await pressGym(tester, find.text('Tracking fields'));
    await pressGym(tester, find.text('Work hours'));
    await swipe(tester, 95, key);
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isFalse);
    await swipe(tester, 295, key);
    await pressGym(tester, find.text('Tracking fields'));
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isTrue);
    for (final title in ['Work hours', 'Card tips', 'Cash tips']) {
      await pressGym(tester, find.text(title));
    }
    expect(find.textContaining('Select cash tips'), findsOneWidget);
    final action = find.ancestor(
      of: find.text('Continue'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(action).onPressed, isNull);
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Tracking fields'));
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isTrue);
  }, variant: ios);

  testWidgets('preferences affect new shifts without rewriting older records', (
    tester,
  ) async {
    await launchServer(tester, const ServerMore());
    await pressGym(tester, find.text('Tracking fields'));
    await pressGym(tester, find.text('Work hours'));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Calendar'));
    await pressGym(tester, find.text('Bistrô Central'));
    await pressGym(tester, find.text('Edit shift'));
    expect(find.text('17:00'), findsOneWidget);
    expect(currentShift(tester).wage, 9000);
    await pressGym(tester, find.byType(CloseButton));
    await pressGym(tester, find.text('Log shift'));
    expect(currentShift(tester).recordsHours, isFalse);
    await pressGym(tester, find.byType(CloseButton));
    expect(calendarBook(tester).items.length, 10);
    await pressGym(tester, find.text('More').last);
    await pressGym(tester, find.text('Tracking fields'));
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isFalse);
    await pressGym(tester, find.text('Work hours'));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Calendar'));
    await pressGym(tester, find.text('Log shift'));
    expect(currentShift(tester).recordsHours, isTrue);
    expect(currentShift(tester).minutes, 360);
  }, variant: ios);

  testWidgets(
    'time precision survives review and backing out restores detail',
    (tester) async {
      final key = await launchServer(tester, const ServerCalendar());
      await pressGym(tester, find.text('Bistrô Central'));
      await pressGym(tester, find.text('Edit shift'));
      await pressGym(tester, find.text('17:00'));
      final picker = tester.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      picker.onDateTimeChanged(DateTime(2026, 1, 1, 17, 25));
      await pressGym(
        tester,
        find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(BasePressButtonWidget),
        ),
      );
      await pressGym(tester, find.text('Lunch'));
      expect(currentShift(tester).minutes, 335);
      expect(currentShift(tester).wage, 8375);
      await pressGym(tester, find.text('Add tips'));
      await pressGym(tester, find.text('Review shift'));
      expect(find.text(r'R$ 253.75'), findsWidgets);
      for (var index = 0; index < 3; index++) {
        await swipe(tester, 295, key);
      }
      expect(find.text('Edit shift'), findsOneWidget);
      expect(currentShift(tester).start, 1020);
      await pressGym(tester, find.text('Edit shift'));
      expect(find.text('17:00'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'break editing validates keyboard input and blocks a full break',
    (tester) async {
      await launchServer(tester, const ServerHours());
      await pressGym(tester, find.text('Break'));
      final input = find.byType(TextFormField);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      for (final text in ['-1', '1440', '2.5']) {
        await tester.enterText(input, text);
        await tester.pumpAndSettle();
        final button = find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(BasePressButtonWidget),
        );
        expect(tester.widget<BasePressButtonWidget>(button).onPressed, isNull);
      }
      await tester.enterText(input, '360');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(currentShift(tester).validTime, isFalse);
      final next = find.widgetWithText(BasePressButtonWidget, 'Add tips');
      expect(tester.widget<BasePressButtonWidget>(next).onPressed, isNull);
      await pressGym(tester, find.text('Break'));
      await tester.enterText(input, '25');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(currentShift(tester).minutes, 335);
      expect(tester.widget<BasePressButtonWidget>(next).onPressed, isNotNull);
    },
    variant: ios,
  );

  for (final brightness in Brightness.values) {
    for (final portuguese in [false, true]) {
      testWidgets(
        'tips only preserve previous shifts in $brightness pt=$portuguese',
        (tester) async {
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
              locale: Locale(portuguese ? 'pt' : 'en'),
              initialBrightness: brightness,
              serverStart: const ServerMore(),
            ),
          );
          await tester.pumpAndSettle();
          Future<void> tap(String english, String translated) =>
              pressGym(tester, find.text(portuguese ? translated : english));
          await tap('Tracking fields', 'Campos de registro');
          await tap('Work hours', 'Horas de trabalho');
          await tap('Continue', 'Continuar');
          await tap('Calendar', 'Agenda');
          expect(calendarBook(tester).income, 240000);
          await tap('Log shift', 'Registrar turno');
          expect(find.text('17:00'), findsNothing);
          expect(find.text(portuguese ? 'Intervalo' : 'Break'), findsNothing);
          await tap('Lunch', 'Almoço');
          expect(currentShift(tester).recordsHours, isFalse);
          expect(currentShift(tester).dinner, isFalse);
          await tap('Add tips', 'Adicionar gorjetas');
          expect(
            find.textContaining(
              portuguese ? 'Informe as gorjetas' : 'Enter tips received',
            ),
            findsOneWidget,
          );
          await tap('5', '5');
          await tap('Review shift', 'Revisar turno');
          expect(currentShift(tester).income, 500);
          expect(
            find.textContaining(portuguese ? 'Sem horas' : 'No hours logged'),
            findsOneWidget,
          );
          final save = find.text(portuguese ? 'Salvar turno' : 'Save shift');
          await tester.tap(save);
          await tester.tap(save);
          await tester.pumpAndSettle();
          final book = calendarBook(tester);
          expect(book.items.length, 11);
          expect(book.income, 240500);
          expect(book.minutes, 3600);
          expect(book.wages, 90000);
          expect(book.hourly, 4000);
          expect(
            book.items.singleWhere((item) => !item.recordsHours).card,
            500,
          );
          expect(tester.takeException(), isNull);
        },
        variant: ios,
      );
    }
  }
  testWidgets('Cancelled fields callback must not confirm subsequent draft', (
    tester,
  ) async {
    await configurePhone(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(serverStart: ServerMore()),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Tracking fields'));
    await pressGym(tester, find.text('Work hours'));
    final action = find.ancestor(
      of: find.text('Continue'),
      matching: find.byType(FilledButton),
    );
    final stale = tester.widget<FilledButton>(action).onPressed!;
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Tracking fields'));
    await pressGym(tester, find.text('Work hours'));
    stale();
    await tester.pumpAndSettle();
    expect(find.byType(ServiceSetupWidget), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isFalse);
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Tracking fields'));
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isTrue);
  }, variant: ios);
  testWidgets(
    'Shift time control keyboard focus remains after physical full pull',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(serverStart: ServerHours()),
      );
      await tester.pumpAndSettle();
      final field = find.text('17:00');
      final focus = Focus.of(tester.element(field));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(sheet, findsOneWidget);
      final short = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(190, 7),
      );
      await short.moveBy(const Offset(0, 24));
      await tester.pump();
      await short.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 340));
      await short.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      final draft = currentShift(tester);
      tester.widget<ShiftEntryWidget>(find.byType(ShiftEntryWidget)).edit(2);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      final drag = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(190, 7),
      );
      await drag.moveBy(const Offset(0, 26));
      await tester.pump();
      await drag.moveBy(const Offset(0, 350));
      await tester.pump(const Duration(milliseconds: 340));
      await drag.up();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(currentShift(tester), same(draft));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(currentShift(tester), same(draft));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final picker = tester.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      picker.onDateTimeChanged(DateTime(2026, 1, 1, 17, 25));
      await pressGym(
        tester,
        find.descendant(
          of: sheet,
          matching: find.byType(BasePressButtonWidget),
        ),
      );
      expect(currentShift(tester).start, 1045);
      expect(currentShift(tester).minutes, 335);
      expect(focus.hasFocus, isTrue);
    },
    variant: ios,
  );
  testWidgets('Old save callback cannot commit a second unsaved shift', (
    tester,
  ) async {
    await configurePhone(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(serverStart: ServerMore()),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Tracking fields'));
    await pressGym(tester, find.text('Work hours'));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Calendar'));
    await pressGym(tester, find.text('Log shift'));
    await pressGym(tester, find.text('Add tips'));
    await pressGym(tester, find.text('5'));
    await pressGym(tester, find.text('Review shift'));
    final action = find.ancestor(
      of: find.text('Save shift'),
      matching: find.byType(FilledButton),
    );
    final stale = tester.widget<FilledButton>(action).onPressed!;
    await pressGym(tester, find.text('Save shift'));
    expect(
      tester
          .widget<ServiceCalendarWidget>(find.byType(ServiceCalendarWidget))
          .book
          .items
          .length,
      11,
    );
    await pressGym(tester, find.text('Log shift'));
    await pressGym(tester, find.text('Add tips'));
    await pressGym(tester, find.text('6'));
    await pressGym(tester, find.text('Review shift'));
    stale();
    await tester.pumpAndSettle();
    expect(find.byType(ShiftEntryWidget), findsOneWidget);
    expect(currentShift(tester).income, 600);
    await pressGym(tester, find.text('Save shift'));
    expect(calendarBook(tester).items.length, 12);
    expect(calendarBook(tester).income, 241100);
  }, variant: ios);

  testWidgets('Empty pay period has no known expected amount or difference', (
    tester,
  ) async {
    await configurePhone(tester);
    for (final locale in const [Locale('en'), Locale('pt')]) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(locale),
          serverStart: const ServerPayment(),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(IncomeReportWidget)),
      );
      await pressGym(tester, find.byTooltip(labels.previousPageTooltip));
      final pay = tester.widget<IncomeReportWidget>(
        find.byType(IncomeReportWidget),
      );
      expect(pay.book.items, isEmpty);
      expect(pay.book.minutes, 0);
      expect(find.text('—'), findsNWidgets(2));
      final portuguese = locale.languageCode == 'pt';
      expect(
        find.text(portuguese ? 'Nenhum turno registrado' : 'No shifts logged'),
        findsOneWidget,
      );
      expect(find.text(portuguese ? r'R$ 900,00' : r'R$ 900.00'), findsNothing);
      expect(
        find.text(portuguese ? 'Não informado' : 'Not entered'),
        findsOneWidget,
      );
      expect(find.text(portuguese ? r'R$ 0,00' : r'R$ 0.00'), findsNothing);
      expect(
        find.text(portuguese ? 'Marcar como conferido' : 'Mark as checked'),
        findsOneWidget,
      );
    }
  }, variant: ios);
}
