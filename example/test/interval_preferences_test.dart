import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_history_widget.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:base_design_system_example/interval/interval_setup_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'interval_motion_test.dart' show launchInterval;
import 'journey_motion_test.dart' show configurePhone, swipe;

IntervalSetupWidget setup(WidgetTester tester) =>
    tester.widget<IntervalSetupWidget>(find.byType(IntervalSetupWidget));

BaseStepActionsWidget footer(WidgetTester tester) =>
    tester.widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget));

List<String> routineOrder(WidgetTester tester) => tester
    .widgetList<IntervalRowWidget>(find.byType(IntervalRowWidget))
    .map((row) => row.title)
    .toList();

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const defaults = ['Tabata', 'Running', 'Circuit', 'Swimming', 'Boxing'];

  test('Preference edits do not mutate an earlier selection', () {
    const original = IntervalPreferences();
    final saved = original.toggleSport(0).toggleSwitch(1).selectSound(1);
    expect(saved.sports, {1});
    expect(saved.switches, {0, 4});
    expect(saved.sound, 1);
    expect(() => saved.sports.clear(), throwsUnsupportedError);
    expect(() => saved.switches.clear(), throwsUnsupportedError);
    expect(original.sports, {0, 1});
    expect(original.switches, {0, 1, 4});
    expect(original.sound, 0);
  });

  testWidgets('Empty sports disable Continue but Skip keeps original choices', (
    tester,
  ) async {
    await launchInterval(tester, const TimerSports());
    final oldContinue = footer(tester).onPressed!;
    await pressGym(tester, find.text('Running'));
    await pressGym(tester, find.text('Tabata'));
    expect(footer(tester).onPressed, isNull);
    oldContinue();
    await tester.pumpAndSettle();
    expect(setup(tester).stage, isA<TimerSports>());
    await pressGym(tester, find.text('Skip'));
    expect(setup(tester).stage, isA<TimerAlerts>());
    await pressGym(tester, find.text('Skip'));
    expect(routineOrder(tester), defaults);
    await pressGym(tester, find.text('Settings'));
    expect(setup(tester).switches, {0, 1, 4});
    expect(find.text('Short beep'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'Back and Skip retain the previously confirmed sports on reentry',
    (tester) async {
      final key = await launchInterval(tester, const TimerWelcome());
      await pressGym(tester, find.text('Set up workout'));
      await pressGym(tester, find.text('Running'));
      await pressGym(tester, find.text('Tabata'));
      await pressGym(tester, find.text('Boxing'));
      await pressGym(tester, find.text('Continue'));
      final obsolete = setup(tester);
      final oldFinish = footer(tester).onPressed!;
      await pressGym(tester, find.text('Bell'));
      await pressGym(tester, find.text('Spoken countdown'));
      await swipe(tester, 95, key);
      expect(setup(tester).sound, 1);
      expect(setup(tester).switches, {0, 1, 2, 4});
      await swipe(tester, 295, key);
      expect(setup(tester).sports, {4});
      await pressGym(tester, find.text('Tabata'));
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Set up workout'));
      expect(setup(tester).sports, {4});
      await pressGym(tester, find.text('Running'));
      final oldSkip = tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Skip'))
          .onPressed!;
      await tester.tap(find.text('Skip'));
      oldSkip();
      await tester.pumpAndSettle();
      obsolete.toggle(0);
      obsolete.setSound(1);
      oldFinish();
      await tester.pumpAndSettle();
      expect(setup(tester).stage, isA<TimerAlerts>());
      expect(setup(tester).sound, 0);
      expect(setup(tester).switches, {0, 1, 4});
      await pressGym(tester, find.text('Finish'));
      expect(routineOrder(tester), [
        'Boxing',
        'Tabata',
        'Running',
        'Circuit',
        'Swimming',
      ]);
      await pressGym(tester, find.text('Boxing'));
      expect(find.text('15:00'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'Direct alerts can be confirmed by keyboard and settings remain editable',
    (tester) async {
      await launchInterval(tester, const TimerAlerts());
      await pressGym(tester, find.text('Bell'));
      await pressGym(tester, find.text('Vibration'));
      final focus = Focus.of(tester.element(find.text('Finish')));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(routineOrder(tester), defaults);
      await pressGym(tester, find.text('Settings'));
      expect(find.text('Bell'), findsOneWidget);
      expect(setup(tester).switches, {0, 4});
      await pressGym(tester, find.text('Rest pause'));
      expect(setup(tester).switches, {0, 3, 4});
      await pressGym(tester, find.text('Workouts'));
      await pressGym(tester, find.text('Settings'));
      expect(setup(tester).switches, {0, 3, 4});
    },
    variant: ios,
  );

  testWidgets('System back discards only the unfinished alert choices', (
    tester,
  ) async {
    await launchInterval(tester, const TimerSports());
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Bell'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(setup(tester).sports, {0, 1});
    await pressGym(tester, find.text('Continue'));
    expect(setup(tester).sound, 0);
    await pressGym(tester, find.text('Finish'));
    expect(routineOrder(tester), defaults);
  }, variant: ios);

  for (final language in ['pt', 'en']) {
    final pt = language == 'pt';
    final skip = pt ? 'Pular' : 'Skip';
    final boxing = pt ? 'Boxe' : 'Boxing';
    final running = pt ? 'Corrida' : 'Running';
    final bell = pt ? 'Sino' : 'Bell';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Independent preference decisions $language $brightness $scale',
          (tester) async {
            await configurePhone(tester);
            final compact = scale > 1;
            tester.view.physicalSize = compact
                ? const Size(320, 568)
                : const Size(390, 844);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                FakeAccessibilityFeatures(disableAnimations: compact);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            final confirmSport = brightness == Brightness.light;
            await tester.pumpWidget(
              ExampleApplicationWidget(
                intervalStart: const TimerSports(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final header = tester.getRect(find.text(skip));
            final primary = tester.getRect(find.byType(BaseStepActionsWidget));
            for (final label in ['Tabata', running, boxing]) {
              await pressGym(tester, find.text(label));
            }
            expect(setup(tester).sports, {4});
            expect(tester.getRect(find.text(skip)), header);
            expect(tester.getRect(find.byType(BaseStepActionsWidget)), primary);
            expect(
              tester.getSemantics(find.text(skip)),
              isSemantics(hasTapAction: true),
            );
            await pressGym(
              tester,
              find.text(confirmSport ? (pt ? 'Continuar' : 'Continue') : skip),
            );
            expect(setup(tester).stage, isA<TimerAlerts>());
            await pressGym(tester, find.text(pt ? 'Vibração' : 'Vibration'));
            await pressGym(tester, find.text(bell));
            expect(setup(tester).switches, {0, 4});
            expect(setup(tester).sound, 1);
            final stale = footer(tester).onPressed!;
            await pressGym(
              tester,
              find.text(confirmSport ? skip : (pt ? 'Concluir' : 'Finish')),
            );
            stale();
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<IntervalHistoryWidget>(
                    find.byType(IntervalHistoryWidget),
                  )
                  .preferred,
              confirmSport ? {4} : {0, 1},
            );
            expect(
              routineOrder(tester).first,
              confirmSport ? boxing : 'Tabata',
            );
            await pressGym(tester, find.text(pt ? 'Ajustes' : 'Settings'));
            expect(setup(tester).switches, confirmSport ? {0, 1, 4} : {0, 4});
            expect(
              find.text(
                confirmSport ? (pt ? 'Bipe curto' : 'Short beep') : bell,
              ),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }
}
