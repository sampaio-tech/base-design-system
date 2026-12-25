import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/hevy/community_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/hevy/member_activity.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:base_design_system_example/gym/training_sets_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'hevy_motion_test.dart' show launchHevy;
import 'journey_motion_test.dart' show swipe;

Routine selectedRoutine(WidgetTester tester) => tester
    .widget<RoutineDetailsWidget>(find.byType(RoutineDetailsWidget))
    .routine;

List<Routine> listedRoutines(WidgetTester tester) =>
    tester.widget<RoutineListWidget>(find.byType(RoutineListWidget)).routines;

Future<void> submitName(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextFormField), name);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  final field = find.byType(TextFormField);
  final back = find.byType(BackButton);
  final cancel = find.textContaining(RegExp(r'^cancel$', caseSensitive: false));

  test(
    'templates cannot be renamed and same-name copies have distinct identities',
    () {
      final template = Routine('A', Movement.upper);
      final original = RoutineLibrary(template);
      expect(original.rename('B'), same(original));
      final first = original.duplicate('One');
      final second = first.select(template).duplicate('One');
      expect(first.items, hasLength(1));
      expect(second.items.first.id, isNot(second.items.last.id));
      final changed = second
          .select(second.items.first)
          .withRest(45)
          .rename('Two');
      expect(changed.items.map((item) => item.id), [1, 2]);
      expect(changed.items.map((item) => item.name), ['Two', 'One']);
      expect(changed.items.map((item) => item.restSeconds), [45, 90]);
      expect(changed.items.first.moves, same(template.moves));
      expect(second.items.first.name, 'One');
      expect(() => changed.items.clear(), throwsUnsupportedError);
      expect(() => changed.items.first.moves.clear(), throwsUnsupportedError);
    },
  );

  testWidgets(
    'a named copy survives reopening and launches nine original sets',
    (tester) async {
      await launchHevy(tester, const HevyTrain());
      await pressGym(tester, find.text('Upper A'));
      expect(selectedRoutine(tester), isA<RoutineTemplate>());
      await pressGym(tester, find.byTooltip('Name a copy'));
      expect(find.textContaining('sample template'), findsOneWidget);
      await tester.enterText(field, '  Monday  ');
      await tester.pumpAndSettle();
      final confirm = find.text('Save copy');
      final stale = tester
          .widget<BasePressButtonWidget>(
            find.widgetWithText(BasePressButtonWidget, 'Save copy'),
          )
          .onPressed!;
      final position = tester.getCenter(confirm);
      await tester.tapAt(position);
      await tester.tapAt(position);
      await tester.pumpAndSettle();
      final saved = selectedRoutine(tester) as LocalRoutine;
      expect(saved.name, 'Monday');
      await pressGym(tester, back);
      expect(listedRoutines(tester).map((item) => item.name), [
        'Upper A',
        'Lower B',
        'Monday',
      ]);
      await pressGym(tester, find.text('Monday'));
      stale();
      await tester.pumpAndSettle();
      expect(selectedRoutine(tester), same(saved));
      await pressGym(tester, find.text('Start routine'));
      final workout = tester
          .widget<WorkoutLedgerWidget>(find.byType(WorkoutLedgerWidget))
          .workout;
      expect(workout.name, 'Monday');
      expect(workout.entries.map((entry) => entry.move.index), [0, 1, 2]);
      expect(workout.completed, isEmpty);
      for (final (index, entry) in workout.entries.indexed) {
        expect(entry.sets, hasLength(3));
        for (final set in entry.sets) {
          expect(set.weight, [60, 40, 20][index]);
          expect(set.repetitions, [8, 10, 10][index]);
          expect(set.done, isFalse);
        }
      }
    },
  );

  testWidgets(
    'stale duplicate actions cannot add another routine across visits',
    (tester) async {
      await launchHevy(tester, const HevyTrain());
      await pressGym(tester, find.text('Upper A'));
      final stale = tester
          .widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget))
          .onSecondary!;
      final duplicate = find.text('Duplicate routine');
      await tester.tap(duplicate);
      await tester.tap(duplicate);
      await tester.pumpAndSettle();
      expect(listedRoutines(tester), hasLength(3));
      await pressGym(tester, find.text('Upper A'));
      stale();
      await tester.pumpAndSettle();
      expect(selectedRoutine(tester), isA<RoutineTemplate>());
      await pressGym(tester, duplicate);
      expect(listedRoutines(tester).map((routine) => routine.name), [
        'Upper A',
        'Lower B',
        'Upper A (copy)',
        'Upper A (copy 2)',
      ]);
    },
  );

  testWidgets(
    'creation needs a movement and rename preserves both routine slots',
    (tester) async {
      final key = await launchHevy(tester, const HevyTrain());
      final create = find.byTooltip('Create new routine');
      await pressGym(tester, create);
      await tester.enterText(field, 'Discard');
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Choose exercise'));
      expect(sheet, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(listedRoutines(tester), hasLength(2));
      for (final (name, movement) in [
        ('A', 'Biceps curl'),
        ('B', 'Bench press'),
      ]) {
        await pressGym(tester, create);
        await submitName(tester, name);
        await pressGym(tester, find.text(movement));
        expect(selectedRoutine(tester).name, name);
        await pressGym(tester, back);
      }
      final before = listedRoutines(tester);
      await pressGym(tester, find.text('A'));
      await pressGym(tester, find.byTooltip('Edit'));
      await tester.enterText(field, 'Discard');
      await tester.pumpAndSettle();
      await pressGym(tester, cancel);
      expect(selectedRoutine(tester), same(before[2]));
      await pressGym(tester, find.byTooltip('Edit'));
      await submitName(tester, 'Renamed');
      await pressGym(tester, find.text('90 s'));
      await submitName(tester, '45');
      await swipe(tester, 70, key);
      expect(find.text('45 s'), findsOneWidget);
      await swipe(tester, 295, key);
      final after = listedRoutines(tester);
      expect(after, hasLength(4));
      expect((after[2] as LocalRoutine).id, (before[2] as LocalRoutine).id);
      expect(after[2].name, 'Renamed');
      expect(after[2].moves.single.index, 2);
      expect(after[3], same(before[3]));
      await pressGym(tester, find.text('B'));
      expect(find.text('90 s'), findsOneWidget);
      expect(selectedRoutine(tester).moves.single.index, 0);
      await pressGym(tester, back);
      await pressGym(tester, find.text('Renamed'));
      expect(find.text('45 s'), findsOneWidget);
      await pressGym(tester, find.text('Start routine'));
      final workout = tester
          .widget<WorkoutLedgerWidget>(find.byType(WorkoutLedgerWidget))
          .workout;
      expect(workout.name, 'Renamed');
      expect(workout.entries.single.move.index, 2);
      expect(workout.entries.single.sets, hasLength(3));
      expect(workout.entries.single.sets.first.weight, 20);
      expect(workout.entries.single.sets.first.repetitions, 10);
    },
    variant: ios,
  );

  testWidgets(
    'Keyboard routine edit restores focus and rejects an old sheet callback',
    (tester) async {
      await launchHevy(tester, const HevyRoutine());
      final pencil = find.byIcon(Icons.edit_outlined);
      final focus = Focus.of(tester.element(pencil));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      final stale = tester
          .widget<BasePressButtonWidget>(
            find.widgetWithText(BasePressButtonWidget, 'Save copy'),
          )
          .onPressed!;
      await tester.enterText(field, 'Draft');
      await tester.pumpAndSettle();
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

      await pull(20);
      expect(sheet, findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      await pull(340);
      expect(sheet, findsNothing);
      expect(selectedRoutine(tester), isA<RoutineTemplate>());
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      stale();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(selectedRoutine(tester), isA<RoutineTemplate>());
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await submitName(tester, 'Monday');
      final saved = selectedRoutine(tester) as LocalRoutine;
      expect(saved.name, 'Monday');
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await submitName(tester, 'Tuesday');
      final renamed = selectedRoutine(tester) as LocalRoutine;
      expect(renamed.id, saved.id);
      expect(renamed.name, 'Tuesday');
      expect(focus.hasFocus, isTrue);
    },
    variant: ios,
  );

  testWidgets(
    'Changing active rest does not replace the confirmed routine rest',
    (tester) async {
      await launchHevy(tester, const HevyRoutine());
      await pressGym(tester, find.byTooltip('Name a copy'));
      await submitName(tester, 'Monday');
      await pressGym(tester, find.text('90 s'));
      await submitName(tester, '45');
      final confirmed = selectedRoutine(tester) as LocalRoutine;
      expect(confirmed.restSeconds, 45);
      await pressGym(tester, find.text('Start routine'));
      await pressGym(tester, find.byType(Checkbox).first);
      expect(
        tester.widget<GymTimerWidget>(find.byType(GymTimerWidget)).seconds,
        45,
      );
      await pressGym(tester, find.byTooltip('Edit'));
      await submitName(tester, '30');
      expect(
        tester.widget<GymTimerWidget>(find.byType(GymTimerWidget)).seconds,
        30,
      );
      await pressGym(tester, find.text('Skip rest'));
      final workout = tester
          .widget<WorkoutLedgerWidget>(find.byType(WorkoutLedgerWidget))
          .workout;
      expect(workout.completed, hasLength(1));
      expect(workout.name, 'Monday');
      await pressGym(tester, back);
      expect(selectedRoutine(tester), same(confirmed));
      expect(find.text('45 s'), findsOneWidget);
    },
    variant: ios,
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'compact $language $brightness template copy and local edit',
        (tester) async {
          configureGym(tester);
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
              hevyStart: const HevyRoutine(),
              locale: Locale(language),
              initialBrightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          final english = language == 'en';
          final copy = find.byTooltip(
            english ? 'Name a copy' : 'Nomear uma cópia',
          );
          await pressGym(tester, copy);
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText))
                .focusNode
                .hasFocus,
            isTrue,
          );
          tester.view.viewInsets = const FakeViewPadding(bottom: 208);
          await tester.enterText(field, '   ');
          await tester.pumpAndSettle();
          final save = find.widgetWithText(
            BasePressButtonWidget,
            english ? 'Save copy' : 'Salvar cópia',
          );
          expect(tester.widget<BasePressButtonWidget>(save).onPressed, isNull);
          await tester.binding.handlePopRoute();
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(selectedRoutine(tester), isA<RoutineTemplate>());
          await pressGym(tester, copy);
          tester.view.viewInsets = const FakeViewPadding(bottom: 208);
          await submitName(tester, 'Nova');
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          final saved = selectedRoutine(tester) as LocalRoutine;
          expect(saved.name, 'Nova');
          await pressGym(tester, find.byTooltip(english ? 'Edit' : 'Editar'));
          await submitName(tester, 'Final');
          expect((selectedRoutine(tester) as LocalRoutine).id, saved.id);
          expect(selectedRoutine(tester).name, 'Final');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
