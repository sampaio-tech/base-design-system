import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_history_widget.dart';
import 'package:base_design_system_example/interval/interval_session_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'interval_flow_test.dart' show launchTimer;
import 'interval_session_test.dart' show currentHistory;

Future<void> finishTimer(WidgetTester tester, int seconds) async {
  await pressGym(tester, find.text('Start workout'));
  await tester.pump(Duration(seconds: seconds));
  await tester.pumpAndSettle();
  expect(find.text('Workout complete'), findsOneWidget);
}

void main() {
  test('Civil weeks filter months, years and sample records independently', () {
    const routine = Routine('Custom');
    final first = LocalWorkout(DateTime(2026, 12, 28, 23, 59), routine);
    final second = LocalWorkout(
      DateTime(2027, 1, 3, 0, 1),
      const Routine('Intervals', sport: 2, work: 30),
    );
    final following = LocalWorkout(DateTime(2027, 1, 4), routine);
    final entries = [
      following,
      second,
      first,
      WorkoutSample(7, routine),
      LocalWorkout(DateTime(2025, 12, 28), routine),
    ];
    final week = WeekStats(entries, DateTime(2027, 1, 1), samples: false);
    expect(week.days, [520, 0, 0, 0, 0, 0, 680]);
    expect(week.total, 1200);
    expect(week.sports, 1);
    expect(week.items, [second, first]);
    expect(week.entriesOn(DateTime(2026, 12, 28)), [first]);
    expect(week.entriesOn(DateTime(2027, 1, 4)), [following]);
    expect(week.entriesOn(DateTime(2026, 6, 7)), isEmpty);
    final renamed = second.renamed('Later');
    expect(renamed.date, second.date);
    expect(renamed.routine.sport, 2);
    expect(renamed.routine.total, 680);
    expect(second.routine.name, 'Intervals');
  });

  testWidgets('Completion owns the timestamp even if saved after midnight', (
    tester,
  ) async {
    var now = DateTime(2026, 6, 7, 23, 59);
    var reads = 0;
    await launchTimer(
      tester,
      const TimerHome(),
      clock: () {
        reads++;
        return now;
      },
    );
    await pressGym(tester, find.text('Running'));
    await finishTimer(tester, 420);
    expect(reads, 1);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('BPM not measured'), findsOneWidget);
    expect(find.text('132'), findsNothing);
    now = DateTime(2026, 6, 8, 0, 12);
    await pressGym(tester, find.text('Save to history'));
    final first = currentHistory(tester);
    expect(first.items.single.date, DateTime(2026, 6, 7, 23, 59));
    expect(first.items.single.routine.sport, 1);
    expect(first.total, 420);
    expect(find.text('23:59 · Running'), findsOneWidget);
    expect(find.text('Swimming'), findsNothing);
    await pressGym(tester, find.text('Workouts'));
    await pressGym(tester, find.text('Swimming'));
    await finishTimer(tester, 1200);
    await pressGym(tester, find.text('Save to history'));
    final second = currentHistory(tester);
    expect(reads, 2);
    expect(second.items.single.date, now);
    expect(second.items.single.routine.sport, 3);
    expect(second.total, 1200);
    expect(second.records, hasLength(2));
    await pressGym(tester, find.text('7'));
    expect(currentHistory(tester).total, 420);
    await pressGym(tester, find.text('Samples'));
    expect(currentHistory(tester).total, 3380);
    expect(find.text('Samples · 09:30'), findsOneWidget);
    await pressGym(tester, find.text('This session'));
    await tester.ensureVisible(find.text('Running'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Running'));
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(currentHistory(tester).total, 420);
    await pressGym(tester, find.text('Running'));
    expect(find.text('06/07/2026 · 23:59 · Running'), findsOneWidget);
    expect(find.text('BPM not measured'), findsOneWidget);
    expect(find.text('132'), findsNothing);
    expect(find.text('Edit'), findsOneWidget);
    await pressGym(tester, find.text('Edit'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(currentHistory(tester).items.single.date, first.items.single.date);
  });

  testWidgets(
    'A custom routine keeps its configured duration and no guessed sport',
    (tester) async {
      await launchTimer(
        tester,
        const TimerEditor(),
        clock: () => DateTime(2030, 3, 31, 18, 45),
      );
      await pressGym(tester, find.text('Work'));
      await pressGym(tester, find.text('30 s').first);
      await pressGym(tester, find.text('Apply'));
      await pressGym(tester, find.text('Save routine · 11:20'));
      await finishTimer(tester, 680);
      await pressGym(tester, find.text('Save to history'));
      final stats = currentHistory(tester);
      expect(stats.items.single.routine.work, 30);
      expect(stats.items.single.routine.sport, isNull);
      expect(stats.sports, 0);
      expect(stats.total, 680);
      expect(find.text('18:45 · No sport selected'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Previous month'));
      expect(currentHistory(tester).date, DateTime(2030, 2, 28));
      expect(currentHistory(tester).total, 0);
      expect(find.text('31'), findsNothing);
      await pressGym(tester, find.byTooltip('Next month'));
      await pressGym(tester, find.text('31'));
      expect(currentHistory(tester).total, 680);
    },
  );

  testWidgets('Interrupted and abandoned sessions never append a record', (
    tester,
  ) async {
    var reads = 0;
    await launchTimer(
      tester,
      const TimerHome(),
      clock: () {
        reads++;
        return DateTime(2028, 2, 29, 12, 30);
      },
    );
    await pressGym(tester, find.text('Tabata'));
    await pressGym(tester, find.text('Start workout'));
    await tester.pump(const Duration(seconds: 15));
    await pressGym(tester, find.byTooltip('Preferences'));
    await pressGym(tester, find.text('End'));
    expect(reads, 0);
    await pressGym(tester, find.text('Tabata'));
    await finishTimer(tester, 520);
    await pressGym(tester, find.byType(CloseButton));
    await pressGym(tester, find.text('History'));
    expect(reads, 1);
    expect(currentHistory(tester).samples, isTrue);
    expect(currentHistory(tester).items, hasLength(5));
    expect(find.text('This session'), findsNothing);
  });

  testWidgets('Direct summary is only an example', (tester) async {
    await launchTimer(
      tester,
      const TimerDone(),
      clock: () => fail('Clock read'),
    );
    await pressGym(tester, find.text('Save to history'));
    expect(find.byType(AlertDialog), findsOneWidget);
    await pressGym(tester, find.text('OK'));
    expect(find.byType(IntervalHistoryWidget), findsNothing);
  });

  testWidgets(
    'Saved detail edit cancel restores keyboard focus after a pull',
    (tester) async {
      await launchTimer(
        tester,
        const TimerReady(),
        clock: () => DateTime(2028, 2, 29, 6, 5),
      );
      await finishTimer(tester, 520);
      await pressGym(tester, find.text('Save to history'));
      await pressGym(tester, find.text('06:05 · Tabata'));
      final action = find.text('Edit');
      final focus = Focus.of(tester.element(action));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(BaseAdaptiveSheetWidget), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Discard');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final start = tester.getTopLeft(sheet) + const Offset(190, 8);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 350));
      await gesture.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Discard',
      );
      await tester.dragFrom(start, const Offset(0, 370));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
      final point = tester.getCenter(action);
      await tester.tapAt(point);
      await tester.tapAt(point);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Discard again');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(currentHistory(tester).items.single.routine.name, 'Tabata');
      expect(
        currentHistory(tester).items.single.date,
        DateTime(2028, 2, 29, 6, 5),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact local history in $language and $brightness', (
        tester,
      ) async {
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
            intervalStart: const TimerReady(),
            intervalClock: () => DateTime(2028, 2, 29, 6, 5),
            initialBrightness: brightness,
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        await pressGym(
          tester,
          find.text(portuguese ? 'Iniciar treino' : 'Start workout'),
        );
        await tester.pump(const Duration(seconds: 520));
        await tester.pumpAndSettle();
        final button = find.byType(IntervalActionWidget);
        final callback = tester.widget<IntervalActionWidget>(button).onPressed;
        callback();
        callback();
        await tester.pumpAndSettle();
        expect(currentHistory(tester).items, hasLength(1));
        expect(find.text('29'), findsOneWidget);
        expect(find.text('30'), findsNothing);
        await pressGym(tester, find.text('06:05 · Tabata'));
        final pulseLabel = portuguese ? 'BPM não medido' : 'BPM not measured';
        final pulse = find.text(pulseLabel);
        await tester.ensureVisible(pulse);
        await tester.pumpAndSettle();
        expect(pulse.hitTestable(), findsOneWidget);
        expect(find.text('132'), findsNothing);
        expect(find.text('—'), findsOneWidget);
        expect(tester.getSemantics(pulse).label, contains(pulseLabel));
        await pressGym(tester, find.text(portuguese ? 'Editar' : 'Edit'));
        final field = find.byType(TextFormField);
        await tester.enterText(field, 'Morning');
        tester.view.viewInsets = const FakeViewPadding(bottom: 212);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        if (field.evaluate().isNotEmpty) {
          await tester.binding.handlePopRoute();
        }
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.byType(BaseAdaptiveSheetWidget), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        final saved = currentHistory(tester).items.single;
        expect(saved.routine.name, 'Tabata');
        expect(saved.date, DateTime(2028, 2, 29, 6, 5));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
