import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:base_design_system_example/server_life/service_setup_widget.dart';
import 'package:base_design_system_example/server_life/shift_entry_widget.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'server_motion_test.dart' show launchServer;

ReminderPreference? saved(WidgetTester tester) =>
    tester.widget<OrganizationWidget>(find.byType(OrganizationWidget)).reminder;

ServiceSetupWidget setup(WidgetTester tester) =>
    tester.widget<ServiceSetupWidget>(find.byType(ServiceSetupWidget));

Finder sheetAction() => find.descendant(
  of: find.byType(BaseAdaptiveSheetWidget),
  matching: find.byType(BasePressButtonWidget),
);

void selectTime(WidgetTester tester, int hour, int minute) {
  tester
      .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
      .onDateTimeChanged(DateTime(2026, 1, 1, hour, minute));
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test('a preference accepts only valid minutes and known day groups', () {
    const initial = ReminderPreference.example();
    expect(initial.minute, 1395);
    expect(initial.groups, {0, 1});
    expect(initial.withTime(-1), same(initial));
    expect(initial.withTime(1440), same(initial));
    expect(initial.withTime(0).minute, 0);
    expect(initial.withTime(1439).minute, 1439);
    expect(initial.toggleGroup(3), same(initial));
    final empty = initial.toggleGroup(0).toggleGroup(1);
    expect(empty.canSave, isFalse);
    expect(() => empty.groups.add(0), throwsUnsupportedError);
    final off = empty.withEnabled(false);
    expect(off.canSave, isTrue);
    expect(off.withTime(10), same(off));
    expect(off.toggleGroup(0), same(off));
    expect(initial.groups, {0, 1});
  });

  for (final choice in ['Skip', 'Not now']) {
    testWidgets('$choice discards the suggestion without registering a shift', (
      tester,
    ) async {
      await launchServer(tester, const ServerReminders());
      await pressGym(tester, find.text('Monday and Thursday'));
      await pressGym(tester, find.text(choice));
      final calendar = tester.widget<ServiceCalendarWidget>(
        find.byType(ServiceCalendarWidget),
      );
      expect(calendar.book.items.length, 10);
      expect(calendar.book.income, 240000);
      expect(calendar.book.minutes, 3600);
      await pressGym(tester, find.text('More'));
      expect(saved(tester), isNull);
      expect(find.text('Not set'), findsOneWidget);
      await pressGym(tester, find.text('Reminders'));
      expect(setup(tester).reminder.enabled, isFalse);
      expect(find.text('Enable reminders'), findsNothing);
      await pressGym(tester, find.byType(BackButton));
      expect(saved(tester), isNull);
    }, variant: ios);
  }

  testWidgets(
    'day selection gates activation and reopens from More exactly once',
    (tester) async {
      await launchServer(tester, const ServerReminders());
      await pressGym(tester, find.text('Tuesday and Wednesday'));
      await pressGym(tester, find.text('Friday to Sunday'));
      expect(find.text('Select at least one group of days.'), findsOneWidget);
      final activate = find.widgetWithText(FilledButton, 'Enable reminders');
      expect(tester.widget<FilledButton>(activate).onPressed, isNull);
      await pressGym(tester, find.text('Monday and Thursday'));
      await tester.tap(activate);
      await tester.tap(activate);
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('More'));
      expect(saved(tester)!.groups, {2});
      await pressGym(tester, find.text('Reminders'));
      await pressGym(tester, find.text('Tuesday and Wednesday'));
      await pressGym(tester, find.text('Save preference'));
      expect(saved(tester)!.groups, {0, 2});
      await pressGym(tester, find.text('Calendar'));
      expect(find.text('Log shift'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'cancel and interactive back discard drafts and stale callbacks',
    (tester) async {
      final key = await launchServer(tester, const ServerMore());
      final before = saved(tester);
      await pressGym(tester, find.text('Reminders'));
      final stale = setup(tester);
      final oldSave = tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save preference'),
          )
          .onPressed!;
      await pressGym(tester, find.text('Monday and Thursday'));
      await swipe(tester, 95, key);
      expect(setup(tester).reminder.groups, {0, 1, 2});
      await swipe(tester, 295, key);
      expect(saved(tester), same(before));
      await pressGym(tester, find.text('Reminders'));
      stale.toggle();
      stale.choose(0);
      stale.setTime();
      oldSave();
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoDatePicker), findsNothing);
      expect(setup(tester).reminder, same(before));
      await pressGym(tester, find.byType(Switch));
      await pressGym(tester, find.byType(TextButton).last);
      expect(saved(tester), same(before));
    },
    variant: ios,
  );

  testWidgets(
    'the keyboard picker restores focus and only commits at the footer',
    (tester) async {
      await launchServer(tester, const ServerMore());
      await pressGym(tester, find.text('Reminders'));
      final focus = Focus.of(tester.element(find.text('23:15')));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      selectTime(tester, 3, 40);
      setup(tester).setTime();
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(sheet, findsOneWidget);
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(190, 7),
        const Offset(0, 360),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(setup(tester).reminder.minute, 1395);
      await pressGym(tester, find.text('23:15'));
      selectTime(tester, 0, 0);
      await pressGym(tester, sheetAction());
      expect(find.text('00:00'), findsOneWidget);
      await pressGym(tester, find.byType(BackButton));
      expect(saved(tester)!.minute, 1395);
      await pressGym(tester, find.text('Reminders'));
      await pressGym(tester, find.text('23:15'));
      selectTime(tester, 23, 59);
      final finish = tester
          .widget<BasePressButtonWidget>(sheetAction())
          .onPressed!;
      await tester.tap(sheetAction());
      finish();
      await tester.pumpAndSettle();
      expect(find.text('23:59'), findsOneWidget);
      finish();
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Save preference'));
      expect(saved(tester)!.minute, 1439);
      expect(find.text('23:59'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'turning off is explicit and does not activate the suggested days',
    (tester) async {
      await launchServer(tester, const ServerReminders());
      await pressGym(tester, find.byType(Switch));
      expect(find.text('Enable reminders'), findsNothing);
      expect(setup(tester).reminder.enabled, isFalse);
      await pressGym(tester, find.text('Save preference'));
      await pressGym(tester, find.text('More'));
      expect(saved(tester)!.enabled, isFalse);
      expect(find.text('Off'), findsOneWidget);
      await pressGym(tester, find.text('Reminders'));
      await pressGym(tester, find.byType(Switch));
      await pressGym(tester, find.text('23:15'));
      selectTime(tester, 10, 7);
      await pressGym(
        tester,
        find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(TextButton),
        ),
      );
      expect(setup(tester).reminder.minute, 1395);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(saved(tester)!.enabled, isFalse);
    },
    variant: ios,
  );

  for (final brightness in Brightness.values) {
    for (final portuguese in [false, true]) {
      testWidgets('compact preferences in $brightness Portuguese=$portuguese', (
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
            locale: Locale(portuguese ? 'pt' : 'en'),
            initialBrightness: brightness,
            serverStart: const ServerMore(),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(String english, String translated) =>
            pressGym(tester, find.text(portuguese ? translated : english));
        await tap('Reminders', 'Lembretes');
        expect(
          find.textContaining(
            portuguese ? 'Nenhuma notificação' : 'No notifications',
          ),
          findsOneWidget,
        );
        await tap('Monday and Thursday', 'Segunda e quinta');
        await pressGym(tester, find.byType(Switch));
        expect(find.byType(BaseChoiceTileWidget), findsNWidgets(3));
        for (final tile in tester.widgetList<BaseChoiceTileWidget>(
          find.byType(BaseChoiceTileWidget),
        )) {
          expect(tile.onTap, isNull);
        }
        await tap('Disable reminders', 'Desativar lembretes');
        expect(saved(tester)!.enabled, isFalse);
        expect(saved(tester)!.groups, {0, 1});
        await tap('Reminders', 'Lembretes');
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        await pressGym(tester, find.byType(Switch));
        await tap('23:15', '23:15');
        selectTime(tester, 7, 5);
        await pressGym(tester, sheetAction());
        await tap('Friday to Sunday', 'Sexta a domingo');
        await tap('Save preference', 'Salvar preferência');
        expect(saved(tester)!.enabled, isTrue);
        expect(saved(tester)!.groups, {0});
        expect(find.text('07:05'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }, variant: ios);
    }
  }
}
