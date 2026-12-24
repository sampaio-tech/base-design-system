import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launch(WidgetTester tester, GymReport stage) async {
  configureGym(tester);
  await tester.pumpWidget(ExampleApplicationWidget(gymStart: stage.position));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'finished sets survive reopening and saved volume reflects edited load',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(gymStart: const GymDay().position),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Bench press'));
      await pressGym(tester, find.text('60').first);
      await tester.enterText(find.byType(TextFormField), '65');
      await tester.pump();
      await pressGym(
        tester,
        find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(FilledButton),
        ),
      );
      await pressGym(tester, find.byType(Checkbox).first);
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Bench press'));
      expect(find.text('65'), findsOneWidget);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isTrue,
      );
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Review workout'));
      expect(find.text('520 kg'), findsOneWidget);
      await pressGym(tester, find.text('Save workout'));
      await pressGym(tester, find.text('OK'));
      expect(find.text('16 workouts'), findsOneWidget);
    },
  );
  testWidgets('fatigue links to muscle detail and local measurement history', (
    tester,
  ) async {
    await launch(tester, const GymFatigue());
    for (final label in [
      'Chest and biceps',
      'View history',
      'Body measurements',
      'Add measurement',
    ]) {
      await pressGym(tester, find.text(label));
    }
    final save = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    );
    await tester.enterText(find.byType(TextField), '-5');
    await tester.pump();
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '74,3');
    await tester.pump();
    await pressGym(tester, save);
    expect(find.text('74.3 kg'), findsNWidgets(2));
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Body measurements'));
    expect(find.text('74.3 kg'), findsNWidgets(2));
  });
  testWidgets(
    'profile changes and monthly selection persist across comparison and offer',
    (tester) async {
      await launch(tester, const GymAccount());
      for (final label in [
        'Workout duration',
        '60 min',
        'Gym WP Pro',
        'Monthly',
      ]) {
        await pressGym(tester, find.text(label));
      }
      await pressGym(tester, find.byTooltip('Compare plans'));
      await pressGym(tester, find.text('Subscribe monthly'));
      expect(find.textContaining('No payment is made'), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      await pressGym(tester, find.byType(CloseButton));
      expect(find.text('Illustrative offer'), findsOneWidget);
      await pressGym(tester, find.text('Continue free'));
      expect(find.text('60 min'), findsOneWidget);
    },
  );
}
