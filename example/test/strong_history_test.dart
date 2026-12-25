import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/hevy/member_activity.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_reports_widget.dart';
import 'package:base_design_system_example/strong/strong_session_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;
import 'journey_motion_test.dart' show swipe;
import 'strong_motion_test.dart' show launchStrong;
import 'strong_session_test.dart' show changeNumber;

Future<void> openStrong(
  WidgetTester tester,
  StrongStage stage,
  DateTime Function() clock, {
  String language = 'en',
  Brightness brightness = Brightness.light,
  bool compact = false,
}) async {
  configureGym(tester);
  if (compact) {
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    ExampleApplicationWidget(
      strongStart: stage,
      strongClock: clock,
      initialBrightness: brightness,
      locale: Locale(language),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> finishFirstSet(
  WidgetTester tester, {
  bool portuguese = false,
}) async {
  await pressGym(
    tester,
    find.text(portuguese ? 'Iniciar treino' : 'Start workout'),
  );
  await pressGym(tester, find.byType(Checkbox).first);
  await pressGym(
    tester,
    find.text(portuguese ? 'Pular descanso' : 'Skip rest'),
  );
  await pressGym(tester, find.text(portuguese ? 'Finalizar' : 'Finish'));
}

List<StrongCompletion> historyOf(WidgetTester tester) => tester
    .widgetList<StrongSavedWorkoutWidget>(find.byType(StrongSavedWorkoutWidget))
    .map((widget) => widget.record)
    .toList();

void main() {
  final platform = TargetPlatformVariant.only(TargetPlatform.iOS);

  test('Only checked sets are copied and the volume is derived', () {
    final routine = Routine('A', Movement.upper);
    final empty = MemberWorkout.start(routine, 'kg');
    final instant = DateTime(2027, 3, 1);
    expect(
      () => StrongCompletion(empty, Duration.zero, instant),
      throwsStateError,
    );
    final original = empty.update(0, [
      (weight: 80, repetitions: 5, done: true),
      (weight: 55, repetitions: 10, done: false),
      (weight: 65, repetitions: 9, done: true),
    ]);
    final record = StrongCompletion(
      original,
      const Duration(seconds: 125),
      instant,
    );
    expect(record.workout.entries, hasLength(1));
    expect(record.workout.entries.single.sets, hasLength(2));
    expect(record.volume, 985);
    expect(record.duration.inSeconds, 125);
    expect(record.workout.entries.single.sets.clear, throwsUnsupportedError);
    expect(original.entries.first.sets, hasLength(3));
  });

  testWidgets('Gallery examples never become local sessions', (tester) async {
    await openStrong(tester, const StrongFinish(), () => fail('Example clock'));
    await pressGym(tester, find.text('Save workout'));
    expect(find.textContaining('Nothing was saved'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
    expect(find.text('Save workout'), findsOneWidget);
    expect(historyOf(tester), isEmpty);
  });

  testWidgets('An empty local history identifies the June samples', (
    tester,
  ) async {
    await openStrong(
      tester,
      const StrongHistory(),
      () => fail('History clock'),
    );
    expect(historyOf(tester), isEmpty);
    expect(find.text('June · Examples'), findsOneWidget);
    expect(find.text('Upper A · Jun 12'), findsOneWidget);
    await pressGym(tester, find.text('Lower B'));
    expect(find.text('Lower B · Jun 10'), findsOneWidget);
    expect(find.textContaining('5 exercises · 48 min'), findsWidgets);
    expect(
      find.textContaining('Sets and weights are not provided'),
      findsOneWidget,
    );
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, find.byTooltip('Calendar'));
    expect(
      find.textContaining('No workouts saved in this session.'),
      findsOneWidget,
    );
    await pressGym(tester, find.text('OK'));
    expect(historyOf(tester), isEmpty);
  });

  testWidgets(
    'Midnight, equal timestamps and stale save callbacks preserve identity',
    (tester) async {
      var now = DateTime(2026, 12, 31, 23, 59);
      var reads = 0;
      await openStrong(tester, const StrongRoutine(), () {
        reads++;
        return now;
      });
      await finishFirstSet(tester);
      final action = find.byType(StrongSessionActionWidget);
      final firstSave = tester
          .widget<StrongSessionActionWidget>(action)
          .onPressed;
      expect(reads, 1);
      now = DateTime(2027, 1, 1, 0, 1);
      await tester.tap(find.text('Save workout'));
      await tester.tap(find.text('Save workout'));
      await tester.pumpAndSettle();
      final first = historyOf(tester).single;
      expect(first.finishedAt, DateTime(2026, 12, 31, 23, 59));
      expect(first.volume, 480);
      expect(find.text('12/31/2026 · 23:59'), findsOneWidget);
      for (final name in ['Lower B', 'Upper A']) {
        await pressGym(tester, find.text('Train'));
        await pressGym(tester, find.text(name));
        await finishFirstSet(tester);
        firstSave();
        await tester.pump();
        expect(find.text('Save workout'), findsOneWidget);
        await pressGym(tester, find.text('Save workout'));
      }
      final records = historyOf(tester);
      expect(reads, 3);
      expect(records.map((entry) => entry.volume), [480, 400, 480]);
      expect(records.last, same(first));
      expect(records.first, isNot(same(first)));
      expect(records[0].finishedAt, now);
      expect(records[1].finishedAt, now);
      for (final record in records.reversed) {
        final row = find.byKey(ObjectKey(record));
        final heading = find.descendant(
          of: row,
          matching: find.text(record.workout.name),
        );
        await pressGym(tester, heading);
        final detail = find.descendant(
          of: row,
          matching: find.text(
            record == records[1] ? '10 × 40 kg' : '8 × 60 kg',
          ),
        );
        expect(detail, findsOneWidget);
        await pressGym(tester, heading);
        expect(detail, findsNothing);
      }
      await pressGym(tester, find.byTooltip('Calendar'));
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final content = tester.widget<AlertDialog>(dialog).content! as Text;
      final lines = content.data!.split('\n');
      expect(lines.where((line) => line == '01/01/2027 · 00:01'), hasLength(2));
      expect(
        lines,
        containsAllInOrder([
          '01/01/2027 · 00:01',
          'Upper A · 480 kg',
          '01/01/2027 · 00:01',
          'Lower B · 400 kg',
          '12/31/2026 · 23:59',
          'Upper A · 480 kg',
        ]),
      );
      await pressGym(tester, find.text('OK'));
      expect(historyOf(tester), records);
    },
  );

  testWidgets(
    'A cancelled swipe keeps review and a full swipe permits edits before saving',
    (tester) async {
      final key = await launchStrong(tester, const StrongRoutine());
      await finishFirstSet(tester);
      final stale = tester
          .widget<StrongSessionActionWidget>(
            find.byType(StrongSessionActionWidget),
          )
          .onPressed;
      await swipe(tester, 40, key);
      expect(find.text('Save workout'), findsOneWidget);
      await swipe(tester, 295, key);
      expect(historyOf(tester), isEmpty);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isTrue,
      );
      await changeNumber(tester, find.text('60').first, '70');
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isFalse,
      );
      await pressGym(tester, find.byType(Checkbox).first);
      await pressGym(tester, find.text('Skip rest'));
      await pressGym(tester, find.text('Finish'));
      stale();
      await tester.pump();
      expect(find.text('560 kg'), findsOneWidget);
      await pressGym(tester, find.text('Save workout'));
      expect(historyOf(tester).single.volume, 560);
    },
    variant: platform,
  );

  testWidgets(
    'Leaving a numeric edit and abandoning review never save a session',
    (tester) async {
      await openStrong(tester, const StrongTrain(), () => DateTime(2028, 5, 3));
      await pressGym(tester, find.text('Upper A'));
      await finishFirstSet(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('60').first);
      final editor = find.byType(TextFormField);
      await tester.enterText(editor, '77');
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(editor, findsNothing);
      expect(find.text('77'), findsNothing);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isTrue,
      );
      for (var index = 0; index < 2; index++) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await pressGym(tester, find.text('History'));
      expect(historyOf(tester), isEmpty);
      expect(find.text('June · Examples'), findsOneWidget);
    },
  );

  testWidgets(
    'Starting from the prefilled ledger does not promote sample sets',
    (tester) async {
      await openStrong(
        tester,
        const StrongWorkout(),
        () => fail('Sample clock'),
      );
      await pressGym(tester, find.text('Finish'));
      await pressGym(tester, find.text('Save workout'));
      expect(find.textContaining('Nothing was saved'), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      expect(historyOf(tester), isEmpty);
    },
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact history in $language and $brightness', (
        tester,
      ) async {
        final portuguese = language == 'pt';
        await openStrong(
          tester,
          const StrongRoutine(),
          () => DateTime(2028, 2, 29, 6, 5),
          language: language,
          brightness: brightness,
          compact: true,
        );
        await finishFirstSet(tester, portuguese: portuguese);
        await pressGym(
          tester,
          find.text(portuguese ? 'Salvar treino' : 'Save workout'),
        );
        final header = find.byType(BaseActionBarWidget);
        final top = tester.getRect(header);
        final stamp = find.text(
          portuguese ? '29/02/2028 · 06:05' : '02/29/2028 · 06:05',
        );
        await pressGym(tester, stamp);
        final row = find.byType(StrongSavedWorkoutWidget);
        expect(
          find.descendant(of: row, matching: find.text('8 × 60 kg')),
          findsOneWidget,
        );
        final end = find.text(portuguese ? '8 jun' : 'Jun 8');
        await tester.ensureVisible(end);
        await tester.pumpAndSettle();
        expect(tester.getRect(header), top);
        expect(historyOf(tester).single.volume, 480);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
