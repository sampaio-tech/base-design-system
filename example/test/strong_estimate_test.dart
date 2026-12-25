import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_reports_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:base_design_system_example/strong/strong_tools_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'strong_history_test.dart' show historyOf;
import 'strong_motion_test.dart' show launchStrong;
import 'strong_session_test.dart' show changeNumber;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final language in ['en', 'pt']) {
    final portuguese = language == 'pt';
    final chart = portuguese ? 'Gráficos' : 'Charts';
    final record = portuguese ? '1RM estimada' : 'Estimated 1RM';
    final change = portuguese ? 'Alterar valores' : 'Change values';
    final repetitions = portuguese ? 'Repetições' : 'Repetitions';
    final curl = portuguese ? 'Rosca direta' : 'Biceps curl';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Curl chart keeps its source after preview edits in $language ${brightness.name} $scale',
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
            await tester.pumpWidget(
              ExampleApplicationWidget(
                strongStart: const StrongExercise(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            await pressGym(tester, find.text(chart));
            expect(find.text('20 kg × 10'), findsOneWidget);
            expect(find.text('27 kg'), findsOneWidget);
            final action = find.text(record);
            await tester.ensureVisible(action);
            await tester.pumpAndSettle();
            final row = find
                .ancestor(of: action, matching: find.byType(InkWell))
                .first;
            expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
            expect(
              tester.getSemantics(action),
              isSemantics(hasTapAction: true),
            );
            await tester.tap(action);
            await tester.tap(action);
            await tester.pumpAndSettle();
            expect(find.text(curl), findsOneWidget);
            expect(
              find.text(portuguese ? 'Bíceps · Barra' : 'Biceps · Barbell'),
              findsOneWidget,
            );
            expect(find.text('27 kg'), findsOneWidget);
            expect(find.text('20 kg'), findsOneWidget);
            expect(find.text('10'), findsOneWidget);
            expect(
              find.text(portuguese ? '24,3 kg' : '24.3 kg'),
              findsOneWidget,
            );
            expect(find.text('76 kg'), findsNothing);
            final button = find.text(change);
            final fixed = tester.getRect(button);
            final stale = tester
                .widget<StrongToolsWidget>(find.byType(StrongToolsWidget))
                .editWeight;
            await pressGym(tester, button);
            final field = find.byType(TextFormField);
            expect(
              tester
                  .widget<EditableText>(find.byType(EditableText))
                  .focusNode
                  .hasFocus,
              isTrue,
            );
            await tester.enterText(field, '39');
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(find.text('20 kg'), findsOneWidget);
            await changeNumber(tester, find.text(repetitions), '6');
            expect(find.text('24 kg'), findsOneWidget);
            expect(tester.getRect(button), fixed);
            await changeNumber(tester, button, '15');
            expect(find.text('18 kg'), findsOneWidget);
            await pressGym(tester, find.text(curl));
            expect(find.text('20 kg × 10'), findsOneWidget);
            await pressGym(tester, action);
            stale();
            await tester.pumpAndSettle();
            expect(field, findsNothing);
            expect(find.text('27 kg'), findsOneWidget);
            await pressGym(tester, find.byType(BackButton));
            expect(find.text(chart), findsOneWidget);
            expect(find.text('20 kg × 10'), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }

  testWidgets('The direct progress example still opens the bench calculation', (
    tester,
  ) async {
    await launchStrong(tester, const StrongChart());
    await pressGym(tester, find.text('Estimated 1RM'));
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('76 kg'), findsOneWidget);
    await changeNumber(tester, find.text('Repetitions'), '10');
    expect(find.text('80 kg'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('60 kg × 8'), findsOneWidget);
    expect(find.text('76 kg'), findsOneWidget);
  }, variant: ios);

  testWidgets('The standalone sample and bar load stay independent', (
    tester,
  ) async {
    await launchStrong(tester, const StrongTrain());
    await pressGym(tester, find.byTooltip('Tools'));
    await pressGym(tester, find.text('Estimated max'));
    for (final label in [
      'Bench press',
      '60 kg',
      '8',
      '76 kg',
      '68.4 kg',
      '60.8 kg',
      '53.2 kg',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await changeNumber(tester, find.text('Change values'), '70');
    expect(find.text('89 kg'), findsOneWidget);
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.byTooltip('Tools'));
    await pressGym(tester, find.text('Calculate plates'));
    expect(find.text('Use 60 kg'), findsOneWidget);
  }, variant: ios);

  testWidgets('A bodyweight example has no invented external load', (
    tester,
  ) async {
    await launchStrong(tester, const StrongLibrary());
    await pressGym(tester, find.text('Pull-up'));
    await pressGym(tester, find.text('Charts'));
    expect(
      find.text('Estimate unavailable without a load in kg and repetitions.'),
      findsOneWidget,
    );
    expect(find.text('0 kg'), findsNothing);
    expect(find.text('Estimated 1RM'), findsNothing);
    expect(find.byType(StrongToolsWidget), findsNothing);
  }, variant: ios);

  testWidgets('Cable exercise survives sheet dismissal and interactive back', (
    tester,
  ) async {
    final key = await launchStrong(tester, const StrongLibrary());
    await pressGym(tester, find.text('Lat pulldown'));
    await pressGym(tester, find.text('Charts'));
    await pressGym(tester, find.text('Estimated 1RM'));
    expect(find.text('Back · Cable'), findsOneWidget);
    expect(find.text('53 kg'), findsOneWidget);
    await pressGym(tester, find.text('Weight'));
    await tester.enterText(find.byType(TextFormField), '70');
    final sheet = find.byType(BaseAdaptiveSheetWidget);
    await tester.dragFrom(
      tester.getTopLeft(sheet) + const Offset(200, 7),
      const Offset(0, 290),
    );
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text('40 kg'), findsOneWidget);
    await swipe(tester, 95, key);
    expect(find.text('53 kg'), findsOneWidget);
    await swipe(tester, 295, key);
    expect(find.text('40 kg × 10'), findsOneWidget);
    expect(find.text('Lat pulldown'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'Each completed set uses its own load without changing the review or saved session',
    (tester) async {
      await launchStrong(tester, const StrongRoutine());
      await pressGym(tester, find.text('Start workout'));
      await changeNumber(tester, find.text('60').first, '65');
      await changeNumber(tester, find.text('8').first, '6');
      for (final index in [0, 1]) {
        await pressGym(tester, find.byType(Checkbox).at(index));
        await pressGym(tester, find.text('Skip rest'));
      }
      await pressGym(tester, find.text('Finish'));
      final report = find.byType(StrongReportWidget);
      final snapshot = tester.widget<StrongReportWidget>(report).result;
      expect(snapshot.volume, 870);
      await pressGym(tester, find.text('Bench press'));
      await pressGym(tester, find.text('Charts'));
      expect(find.byType(StrongSetEstimateWidget), findsNWidgets(2));
      await pressGym(tester, find.text('Logged set 1 · 65 kg × 6'));
      expect(find.text('78 kg'), findsOneWidget);
      await changeNumber(tester, find.text('Weight'), '50');
      expect(find.text('60 kg'), findsOneWidget);
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Logged set 2 · 60 kg × 8'));
      expect(find.text('76 kg'), findsOneWidget);
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.byType(BackButton));
      expect(tester.widget<StrongReportWidget>(report).result, same(snapshot));
      await pressGym(tester, find.text('Save workout'));
      final saved = historyOf(tester).single;
      expect(saved.volume, 870);
      expect(saved.duration, snapshot.duration);
      expect(
        saved.workout.completed.map((set) => (set.weight, set.repetitions)),
        [(65, 6), (60, 8)],
      );
    },
    variant: ios,
  );
}
