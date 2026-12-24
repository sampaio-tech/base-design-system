import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

void main() {
  testWidgets("edit load with validation and change the rest period", (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(
      ExampleApplicationWidget(gymStart: const GymExercise().position),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text("20").last);
    final save = find.descendant(
      of: find.byType(BaseAdaptiveSheetWidget),
      matching: find.byType(FilledButton),
    );
    await tester.enterText(find.byType(TextFormField), "1000");
    await tester.pump();
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byType(TextFormField), "35");
    await tester.pump();
    await pressGym(tester, save);
    expect(find.text("35"), findsOneWidget);
    await pressGym(tester, find.text("90 s"));
    await pressGym(tester, find.text("60 s"));
    expect(find.text("60 s"), findsOneWidget);
  });
  testWidgets(
    'complete a set, pause, adjust, resume and return to the same workout',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymHome().position),
      );
      await tester.pumpAndSettle();
      for (final label in [
        'Start workout',
        'Begin workout',
        'Finish set',
        'Pause',
      ]) {
        await pressGym(tester, find.text(label));
      }
      final clock = find.textContaining(RegExp(r'^\d\d:\d\d$'));
      final paused = tester.widget<Text>(clock).data;
      await tester.pump(const Duration(seconds: 3));
      expect(tester.widget<Text>(clock).data, paused);
      await pressGym(tester, find.text('+15 s'));
      expect(tester.widget<Text>(clock).data, isNot(paused));
      await pressGym(tester, find.text('−15 s'));
      expect(tester.widget<Text>(clock).data, paused);
      await pressGym(tester, find.text('Resume'));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.widget<Text>(clock).data, isNot(paused));
      await pressGym(tester, find.text('Resume exercise'));
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isTrue,
      );
      await pressGym(tester, find.textContaining('Add set'));
      expect(find.byType(Checkbox), findsNWidgets(4));
    },
  );
  testWidgets('filter programs and search the exercise catalog', (
    tester,
  ) async {
    configureGym(tester);
    await tester.pumpWidget(
      ExampleApplicationWidget(gymStart: const GymPrograms().position),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Cardio'));
    expect(find.text('Barbell strength'), findsNothing);
    expect(find.text('Running and endurance'), findsOneWidget);
    await pressGym(tester, find.text('Exercises'));
    await tester.enterText(find.byType(TextField), 'curl');
    await tester.pumpAndSettle();
    expect(find.text('Squat'), findsNothing);
    await pressGym(tester, find.text('Biceps curl'));
    expect(find.text('Working sets'), findsOneWidget);
  });
  testWidgets('all training pages at enlarged text on a compact display', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final stage in GymStage.order.whereType<GymTraining>()) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(stage),
          gymStart: stage.position,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: stage.toString());
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
