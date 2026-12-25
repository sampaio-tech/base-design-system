import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;
import 'server_motion_test.dart' show launchServer;

void main() {
  const job = ServiceJob(role: 'Server');
  final sample = ShiftBook.sample(job);
  final day = DateTime(2026, 6, 14);
  String location(Shift shift) => shift.job.location;
  String service(Shift shift) => shift.dinner ? 'Dinner' : 'Lunch';

  test('a period needs distinct named groups with positive time', () {
    final empty = sample.period(DateTime(2026, 5, 31), 1);
    expect(HourlyComparison(empty, location).difference, isNull);
    final item = sample.items.first;
    final comparison = HourlyComparison(
      ShiftBook([
        ...sample.items,
        item.change(job: job.change(location: '  Bistrô Central ')),
        item.change(job: job.change(location: ' ')),
        item.change(job: job.change(location: 'Other'), pause: 360),
      ]),
      location,
    );
    expect(comparison.groups.single.$1, 'Bistrô Central');
    expect(comparison.groups.single.$2.minutes, 3960);
    expect(comparison.difference, isNull);
    expect(comparison.tied, isFalse);
    expect(() => comparison.groups.clear(), throwsUnsupportedError);
  });

  test('weighted hourly cents survive replacements and period changes', () {
    final comparison = HourlyComparison(sample, service);
    expect(comparison.groups.first.$1, 'Dinner');
    expect(comparison.groups.first.$2.hourly, 4417);
    expect(comparison.groups.last.$2.hourly, 3375);
    expect(comparison.difference, 1042);
    expect(comparison.tied, isFalse);
    final week = sample.period(day, 0);
    expect(HourlyComparison(week, service).difference, 1167);
    final lunch = sample.items.firstWhere((item) => !item.dinner);
    final changed = sample.save(lunch.change(pause: 60), replacing: lunch);
    expect(HourlyComparison(changed, service).groups.last.$2.hourly, 3457);
    expect(HourlyComparison(sample, service).difference, 1042);
  });

  test('logged zero income is valid, missing hours are not a zero rate', () {
    final zero = sample.items.first.change(
      job: job.change(rate: 0),
      cash: 0,
      card: 0,
      share: 0,
    );
    final lunch = zero.change(dinner: false);
    final tie = HourlyComparison(ShiftBook([zero, lunch]), service);
    expect(tie.tied, isTrue);
    expect(tie.difference, 0);
    final missing = ShiftBook([zero, lunch.change(end: lunch.start)]);
    expect(HourlyComparison(missing, service).difference, isNull);
    final different = ShiftBook([zero, lunch.change(cash: 600)]);
    expect(HourlyComparison(different, service).difference, 100);
  });

  testWidgets('equal hourly averages have no winner or claimed advantage', (
    tester,
  ) async {
    final dinner = sample.items.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: IncomeReportWidget(
              stage: const ServerCompare(),
              book: ShiftBook([dinner, dinner.change(dinner: false)]),
              date: day,
              period: 1,
              filter: 0,
              changePeriod: (_) {},
              changeFilter: (_) {},
              open: (_) {},
              select: (_) {},
              navigate: (_) {},
              slip: 0,
              editSlip: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tie for highest hourly average'), findsOneWidget);
    expect(find.text(r'R$ 43.33/h'), findsNWidgets(2));
    expect(find.text('1 shift · 6 h'), findsNWidgets(2));
    expect(find.textContaining('more per hour'), findsNothing);
    expect(find.textContaining('unavailable'), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'filter dismissal, empty fortnight and return preserve selection',
    (tester) async {
      await launchServer(tester, const ServerTotals());
      await pressGym(tester, find.text('Net tips'));
      expect(find.text(r'R$ 10.42 more per hour'), findsOneWidget);
      await pressGym(tester, find.text('Locations'));
      final action = find.text('Change filters');
      final focus = Focus.of(tester.element(action));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(BaseAdaptiveSheetWidget), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('10 shifts · 60 h'), findsOneWidget);
      final labels = MaterialLocalizations.of(tester.element(action));
      await pressGym(tester, find.byTooltip(labels.previousPageTooltip));
      expect(find.text('No shifts logged'), findsOneWidget);
      expect(find.textContaining('Comparison unavailable'), findsOneWidget);
      expect(find.textContaining('/h'), findsNothing);
      await pressGym(tester, find.byTooltip(labels.nextPageTooltip));
      expect(find.text(r'R$ 40.00/h'), findsOneWidget);
      await pressGym(tester, action);
      await pressGym(tester, find.text('Week'));
      expect(find.text(r'R$ 42.00/h'), findsOneWidget);
      await pressGym(tester, find.byType(BackButton));
      expect(find.text('5 shifts · 30 hours'), findsOneWidget);
      await pressGym(tester, find.text('Net tips'));
      expect(find.text('5 shifts · 30 h'), findsOneWidget);
      await pressGym(tester, find.text('Shifts'));
      expect(find.text(r'R$ 11.67 more per hour'), findsOneWidget);
    },
  );

  testWidgets('editing a logged shift updates comparison without a duplicate', (
    tester,
  ) async {
    await launchServer(tester, const ServerCalendar());
    for (final label in [
      'Bistrô Central',
      'Edit shift',
      'Add tips',
      '1',
      '5',
      '0',
      '.',
      '2',
      '5',
      'Review shift',
      'Save shift',
      'Totals',
      'Net tips',
    ]) {
      await pressGym(tester, find.text(label));
    }
    expect(find.text(r'R$ 45.01/h'), findsOneWidget);
    expect(find.text(r'R$ 11.26 more per hour'), findsOneWidget);
    expect(find.text('6 shifts · 36 h'), findsOneWidget);
    await pressGym(tester, find.text('Roles'));
    expect(find.text(r'R$ 40.50/h'), findsOneWidget);
    expect(find.text('10 shifts · 60 h'), findsOneWidget);
    expect(find.textContaining('more per hour'), findsNothing);
  });

  testWidgets(
    'Comparison filter restores the invoking control after pull, back and selection',
    (tester) async {
      await launchServer(tester, const ServerTotals());
      await pressGym(tester, find.text('Net tips'));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final footer = find.text('Change filters');
      final header = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Change filters',
      );
      final footerFocus = Focus.of(tester.element(footer));
      final headerFocus = tester.widget<IconButton>(header).focusNode!;
      final stale = tester.widget<IconButton>(header).onPressed!;
      Future<void> pull(double distance) async {
        final drag = await tester.startGesture(
          tester.getTopLeft(sheet) + const Offset(196, 7),
        );
        await drag.moveBy(const Offset(0, 24));
        await tester.pump();
        await drag.moveBy(Offset(0, distance));
        await tester.pump(const Duration(milliseconds: 340));
        await drag.up();
        await tester.pumpAndSettle();
      }

      for (final (index, focus) in [footerFocus, headerFocus].indexed) {
        focus.requestFocus();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await pull(20);
        expect(sheet, findsOneWidget);
        await pull(340);
        expect(sheet, findsNothing);
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(focus.hasFocus, isTrue);
        final action = index == 0
            ? tester
                  .widget<BaseStepActionsWidget>(
                    find.byType(BaseStepActionsWidget),
                  )
                  .onPressed!
            : tester.widget<IconButton>(header).onPressed!;
        action();
        action();
        await tester.pumpAndSettle();
        expect(sheet, findsOneWidget);
        await pressGym(tester, find.text(index == 0 ? 'Week' : 'Fortnight'));
        expect(sheet, findsNothing);
        expect(focus.hasFocus, isTrue);
        expect(
          find.text(
            index == 0 ? r'R$ 11.67 more per hour' : r'R$ 10.42 more per hour',
          ),
          findsOneWidget,
        );
      }
      await pressGym(tester, find.byType(BackButton));
      stale();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('10 shifts · 60 hours'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$language $brightness compact comparison with reduced motion',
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
              locale: Locale(language),
              initialBrightness: brightness,
              serverStart: const ServerCompare(),
            ),
          );
          await tester.pumpAndSettle();
          final english = language == 'en';
          final action = find.text(
            english ? 'Change filters' : 'Alterar filtros',
          );
          final footer = tester.getRect(action);
          final header = tester.getRect(find.byType(BackButton));
          final bars = find.byType(LinearProgressIndicator);
          expect(bars, findsNWidgets(2));
          expect(tester.widget<LinearProgressIndicator>(bars.first).value, 1);
          expect(
            tester.widget<LinearProgressIndicator>(bars.last).value,
            closeTo(3375 / 4417, 0.00001),
          );
          for (final filter
              in english ? ['Locations', 'Roles'] : ['Locais', 'Funções']) {
            await pressGym(tester, find.text(filter));
            expect(
              find.textContaining(
                english ? 'Comparison unavailable' : 'Comparação indisponível',
              ),
              findsOneWidget,
            );
            expect(
              find.textContaining(
                english ? 'more per hour' : 'a mais por hora',
              ),
              findsNothing,
            );
            expect(bars, findsNothing);
            final rate = find.text(english ? r'R$ 40.00/h' : r'R$ 40,00/h');
            await tester.ensureVisible(rate);
            await tester.pumpAndSettle();
            expect(rate.hitTestable(), findsOneWidget);
            expect(tester.getRect(action), footer);
            expect(tester.getRect(find.byType(BackButton)), header);
          }
          await pressGym(tester, find.text(english ? 'Shifts' : 'Turnos'));
          expect(
            find.text(
              english ? r'R$ 10.42 more per hour' : r'R$ 10,42 a mais por hora',
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
