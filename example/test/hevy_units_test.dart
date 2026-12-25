import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/hevy/community_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/hevy/hevy_units.dart';
import 'package:base_design_system_example/hevy/hevy_workout_log.dart';
import 'package:base_design_system_example/hevy/member_activity.dart';
import 'package:base_design_system_example/hevy/member_preferences_widget.dart';
import 'package:base_design_system_example/hevy/member_report_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'hevy_motion_test.dart' show launchHevy;
import 'journey_motion_test.dart' show configurePhone;

void main() {
  final back = find.byType(BackButton);
  final preferences = find.byTooltip('Preferences');
  final editor = find.byType(MemberPreferencesWidget);
  final save = find.descendant(
    of: editor,
    matching: find.byType(BasePressButtonWidget),
  );
  final field = find.byType(TextFormField);
  final cancel = find.textContaining(RegExp(r'^cancel$', caseSensitive: false));

  test(
    'rounded displays never replace canonical loads or completed history',
    () {
      const metric = TrainingIntroduction();
      final pounds = metric.change(pounds: true);
      expect(pounds.sets.first.weight, 132);
      final changed = pounds.change(
        sets: [
          (weight: 133, repetitions: 8, done: true),
          ...pounds.sets.skip(1),
        ],
      );
      var session = changed;
      for (var index = 0; index < 10; index++) {
        session = session.change(pounds: false);
        expect(session.sets.first.weight, 60);
        session = session.change(pounds: true);
        expect(session.sets.first.weight, 133);
      }
      final original = HevyWorkoutLog.start(
        Routine('Bench', [Movement.bench]),
        completed: 1,
      );
      expect(original.volume(HevyUnit.pounds), 1058);
      final edited = original.update(0, changed.sets, HevyUnit.pounds);
      expect(original.volume(HevyUnit.kilograms), 480);
      expect(edited.volume(HevyUnit.kilograms), 963);
      final repeated = edited.update(0, [
        (weight: 60, repetitions: 9, done: true),
        ...edited.display(HevyUnit.kilograms).entries.single.sets.skip(1),
      ], HevyUnit.kilograms);
      final first = repeated.display(HevyUnit.pounds).completed.first;
      expect(first, (weight: 133, repetitions: 9, done: true));
      expect(edited.display(HevyUnit.pounds).completed.first.repetitions, 8);
    },
  );

  testWidgets('onboarding preferences reach measurements and a real routine', (
    tester,
  ) async {
    await launchHevy(tester, const HevyUnits());
    await pressGym(tester, find.text('lb'));
    await pressGym(tester, find.text('in'));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Skip').first);
    expect(find.text('132'), findsNWidgets(3));
    await pressGym(tester, find.text('Continue'));
    await pressGym(tester, find.text('Start training'));
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, find.text('Profile'));
    await pressGym(tester, find.text('Measurements'));
    expect(find.text('159.6 lb'), findsOneWidget);
    expect(find.text('13.0 in'), findsOneWidget);
    expect(find.text('32.3 in'), findsOneWidget);
    await pressGym(tester, back);
    await pressGym(tester, find.text('Train'));
    await pressGym(tester, find.text('Upper A'));
    await pressGym(tester, find.text('Start routine'));
    final ledger = tester.widget<WorkoutLedgerWidget>(
      find.byType(WorkoutLedgerWidget),
    );
    expect(ledger.unit, 'lb');
    expect(ledger.workout.entries.first.sets.first.weight, 132);
    await pressGym(tester, find.byType(Checkbox).first);
    await pressGym(tester, find.text('Skip rest'));
    expect(find.text('1 sets · 1,058 lb'), findsOneWidget);
    await pressGym(tester, find.text('Finish'));
    expect(find.text('1,058 lb'), findsOneWidget);
  });

  testWidgets(
    'active sets survive a switch and reject stale weight callbacks',
    (tester) async {
      await launchHevy(tester, const HevyProfile());
      await pressGym(tester, find.text('Train'));
      await pressGym(tester, find.text('Upper A'));
      await pressGym(tester, find.text('Start routine'));
      await pressGym(tester, find.byType(Checkbox).first);
      await pressGym(tester, find.text('Skip rest'));
      final ledger = find.byType(WorkoutLedgerWidget);
      final old = tester.widget<WorkoutLedgerWidget>(ledger);
      await pressGym(tester, back);
      await pressGym(tester, back);
      await pressGym(tester, find.text('Profile'));
      await pressGym(tester, preferences);
      await pressGym(tester, find.text('lb'));
      await pressGym(tester, save);
      await pressGym(tester, find.text('Train'));
      await pressGym(tester, find.text('Resume workout'));
      old.onChange(0, old.workout.entries.first.sets);
      await tester.pump();
      final resumed = tester.widget<WorkoutLedgerWidget>(ledger);
      expect(resumed.workout.completed.single, (
        weight: 132,
        repetitions: 8,
        done: true,
      ));
      expect(resumed.volume, 1058);
      expect(old.workout.completed.single.weight, 60);
    },
  );

  testWidgets('profile edits are transactional and Pro remains reachable', (
    tester,
  ) async {
    await launchHevy(tester, const HevyProfile());
    await pressGym(tester, preferences);
    await pressGym(tester, find.text('lb'));
    final stale = tester.widget<BasePressButtonWidget>(save).onPressed!;
    await pressGym(tester, cancel);
    await pressGym(tester, preferences);
    stale();
    await tester.pumpAndSettle();
    expect(editor, findsOneWidget);
    await pressGym(tester, find.text('in'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Measurements'));
    expect(find.text('72.4 kg'), findsOneWidget);
    expect(find.text('33 cm'), findsOneWidget);
    await pressGym(tester, back);
    await pressGym(tester, preferences);
    await pressGym(tester, find.text('mi'));
    await pressGym(tester, find.text('lb'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    final duplicate = tester.widget<BasePressButtonWidget>(save).onPressed!;
    await tester.tap(save);
    duplicate();
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Lucas Costa'));
    expect(find.text('View plans'), findsOneWidget);
    await pressGym(tester, find.byType(CloseButton));
    await pressGym(tester, preferences);
    expect(
      tester.widget<MemberPreferencesWidget>(editor).initial.miles,
      isTrue,
    );
    await pressGym(tester, cancel);
    await pressGym(tester, find.text('Measurements'));
    expect(find.text('159.6 lb'), findsOneWidget);
    expect(find.text('33 cm'), findsOneWidget);
    await pressGym(tester, find.text('New measurement'));
    await tester.enterText(field, '158');
    await tester.pump();
    await pressGym(tester, cancel);
    expect(find.text('159.6 lb'), findsOneWidget);
  });

  testWidgets(
    'keyboard preferences and a pull dismissal discard a draft',
    (tester) async {
      await launchHevy(tester, const HevyProfile());
      final button = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (item) => item is IconButton && item.tooltip == 'Preferences',
        ),
      );
      button.focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('lb'));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final short = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(180, 7),
      );
      await short.moveBy(const Offset(0, 24));
      await tester.pump();
      await short.moveBy(const Offset(0, 32));
      await tester.pump(const Duration(milliseconds: 340));
      await short.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(find.text('lb'), findsOneWidget);
      final gesture = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(180, 7),
      );
      await gesture.moveBy(const Offset(0, 24));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 610));
      await tester.pump(const Duration(milliseconds: 340));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(button.focusNode!.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('lb'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(button.focusNode!.hasFocus, isTrue);
      await pressGym(tester, find.text('Measurements'));
      expect(find.text('72.4 kg'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('compact $language $brightness stores metric values once', (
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
        final portuguese = language == 'pt';
        final settings = find.byTooltip(
          portuguese ? 'Preferências' : 'Preferences',
        );
        final measures = find.text(portuguese ? 'Medidas' : 'Measurements');
        await tester.pumpWidget(
          ExampleApplicationWidget(
            hevyStart: const HevyProfile(),
            locale: Locale(language),
            initialBrightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        await pressGym(tester, settings);
        await pressGym(tester, find.text('lb'));
        await pressGym(tester, find.text(portuguese ? 'pol' : 'in'));
        await pressGym(tester, save);
        await pressGym(tester, measures);
        expect(find.text(portuguese ? '159,6 lb' : '159.6 lb'), findsOneWidget);
        await pressGym(
          tester,
          find.text(portuguese ? 'Braço direito' : 'Right arm'),
        );
        expect(find.text(portuguese ? '13,0' : '13.0'), findsOneWidget);
        await tester.enterText(field, portuguese ? '13,5' : '13.5');
        tester.view.viewInsets = const FakeViewPadding(bottom: 180);
        await tester.pumpAndSettle();
        await tester.testTextInput.receiveAction(TextInputAction.done);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.text(portuguese ? '13,5 pol' : '13.5 in'), findsOneWidget);
        await pressGym(
          tester,
          find.text(portuguese ? 'Nova medida' : 'New measurement'),
        );
        await tester.enterText(field, 'NaN');
        await tester.pump();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
          isNull,
        );
        await tester.enterText(field, portuguese ? '160,5' : '160.5');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        await pressGym(tester, back);
        await pressGym(tester, settings);
        await pressGym(tester, find.text('kg'));
        await pressGym(tester, find.text('cm'));
        await pressGym(tester, save);
        await pressGym(tester, measures);
        expect(find.text(portuguese ? '72,8 kg' : '72.8 kg'), findsOneWidget);
        expect(find.text(portuguese ? '34,3 cm' : '34.3 cm'), findsOneWidget);
        expect(find.text('82 cm'), findsOneWidget);
        final trend = tester.widget<MemberTrendWidget>(
          find.byType(MemberTrendWidget),
        );
        expect(trend.weights, hasLength(6));
        expect(trend.weights.first, 69);
        expect(trend.weights.last, closeTo(72.801575385, 1e-8));
        expect(trend.lengths.first, closeTo(34.29, 1e-9));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
