import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:base_design_system_example/strong/strong_flow_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launch(WidgetTester tester, StrongStage stage) async {
  configureGym(tester);
  await tester.pumpWidget(ExampleApplicationWidget(strongStart: stage));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('gallery reaches every Strong stage and resets changes', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
    await tester.pumpAndSettle();
    await pressGym(
      tester,
      find.descendant(
        of: find.byKey(const PageStorageKey('strong')),
        matching: find.text('All screens'),
      ),
    );
    for (final (index, stage) in StrongStage.order.indexed) {
      await pressGym(tester, find.byKey(ValueKey('strong/screen/$index')));
      expect(
        tester.widget<StrongFlowWidget>(find.byType(StrongFlowWidget)).initial,
        stage,
      );
      if (stage is StrongPicker) {
        await pressGym(tester, find.text('Bench press'));
        await pressGym(tester, find.byTooltip('Switch theme'));
        expect(find.text('2 items'), findsOneWidget);
        await pressGym(tester, find.byTooltip('Reset entry screen'));
        expect(find.text('3 items'), findsOneWidget);
      }
      await pressGym(tester, find.byTooltip('Flows'));
    }
  });
  testWidgets('access and permission choices remain local', (tester) async {
    await launch(tester, const StrongWelcome());
    await pressGym(tester, find.text('Get started'));
    await pressGym(tester, find.text('Continue with Google'));
    expect(find.textContaining('Local demo'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
    await pressGym(tester, find.byType(Switch).first);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await pressGym(tester, find.byType(Switch).last);
    await pressGym(tester, find.text('Connect'));
    expect(find.text('Start empty workout'), findsOneWidget);
  });
  testWidgets('tutorial to history uses actual choices and completed sets', (
    tester,
  ) async {
    await launch(tester, const StrongTrain());
    await pressGym(tester, find.text('Start empty workout'));
    await pressGym(tester, find.text('Choose exercises'));
    await pressGym(tester, find.text('Biceps curl'));
    await pressGym(tester, find.text('Add 2 exercises'));
    expect(find.text('2 exercises · 6 sets'), findsOneWidget);
    await pressGym(tester, find.text('Start workout'));
    await pressGym(tester, find.byType(Checkbox).first);
    await pressGym(tester, find.text('Pause'));
    await pressGym(tester, find.text('Skip rest'));
    expect(find.text('1 sets · 480 kg'), findsOneWidget);
    await pressGym(tester, find.text('Finish'));
    await pressGym(tester, find.text('Save workout'));
    expect(find.text('480 kg'), findsOneWidget);
    expect(find.text('June · Examples'), findsOneWidget);
  });
  testWidgets('search, filter and exercise charts link to history', (
    tester,
  ) async {
    await launch(tester, const StrongLibrary());
    await pressGym(tester, find.text('Muscle'));
    await pressGym(tester, find.text('Back').last);
    await tester.enterText(find.byType(TextField), 'row');
    await tester.pumpAndSettle();
    expect(find.text('Pull-up'), findsNothing);
    await pressGym(tester, find.text('Bent-over row'));
    await pressGym(tester, find.text('Charts'));
    await pressGym(tester, find.text('View history'));
    expect(find.text('June · Examples'), findsOneWidget);
  });
  testWidgets('monthly review never initiates a purchase', (tester) async {
    await launch(tester, const StrongBenefits());
    await pressGym(tester, find.byTooltip('Compare plans'));
    await pressGym(tester, find.text('Monthly'));
    await pressGym(tester, find.text('Subscribe monthly'));
    expect(find.text('Review monthly plan'), findsOneWidget);
    await pressGym(tester, find.text('Subscribe monthly'));
    expect(find.textContaining('Local demo'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
  });
  testWidgets('plates change work sets and warm-ups remain separate', (
    tester,
  ) async {
    await launch(tester, const StrongPlates());
    await pressGym(tester, find.text('60 kg'));
    await tester.enterText(find.byType(TextFormField), '70');
    await tester.pumpAndSettle();
    await pressGym(tester, find.byType(FilledButton).last);
    await pressGym(tester, find.text('Use 70 kg'));
    expect(find.text('70'), findsNWidgets(3));
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        key: ValueKey('warm'),
        strongStart: StrongWarmup(),
      ),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Add warm-up'));
    expect(find.text('0 sets · 0 kg'), findsOneWidget);
  });
  test('plate pairs total the target for every supported load', () {
    for (int weight = 20; weight <= 300; weight += 2) {
      final target = StrengthTarget(weight: weight);
      expect(
        target.plates.fold<int>(
          20,
          (sum, plate) => sum + 2 * plate.count * plate.mass,
        ),
        weight,
      );
    }
    expect(const StrengthTarget().maximum, 76);
  });
  testWidgets('compact viewport and large text support all entries', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final stage in StrongStage.order) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(stage),
          strongStart: stage,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: stage.runtimeType.toString(),
      );
    }
  });
}
