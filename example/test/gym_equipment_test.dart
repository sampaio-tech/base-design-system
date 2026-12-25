import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_plan_controls_widget.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/gym_training_widget.dart';
import 'package:base_design_system_example/gym/training_sets_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

Future<void> openEquipment(
  WidgetTester tester, {
  bool compact = false,
  bool portuguese = false,
  Brightness brightness = Brightness.light,
}) async {
  await configurePhone(tester);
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
      gymStart: const GymExperience().position,
      initialBrightness: brightness,
      locale: Locale(portuguese ? 'pt' : 'en'),
    ),
  );
  await tester.pumpAndSettle();
  await pressGym(tester, find.text(portuguese ? 'Continuar' : 'Continue'));
}

Future<void> openDay(WidgetTester tester) async {
  for (final label in [
    'Continue',
    'Generate my plan',
    'Use this plan',
    'Skip',
    'Start workout',
  ]) {
    await pressGym(tester, find.text(label));
  }
}

void main() {
  final back = find.byType(BackButton);
  final cardio = find.byType(Switch);
  final next = find.text('Continue');
  final home = find.text('Home');
  final building = find.text('Building gym');
  final full = find.text('Full gym');
  const sample = 'Sample exercises are not tailored to the location';

  test('equipment and cardio remain independent of other preferences', () {
    const original = GymPreferences();
    expect(original.confirmedEquipment, isNull);
    expect(original.equipmentChoice.location, isA<FullGym>());
    final confirmed = original.confirmEquipment((
      location: const BuildingGym(),
      cardio: false,
    ));
    final revised = confirmed.choose(const GymGoal(), 1);
    expect(revised.selected(const GymEquipment()), {1});
    expect(revised.equipmentChoice.cardio, isFalse);
    expect(revised.goal, 1);
    expect(confirmed.goal, 0);
    expect(original.equipmentChoice.cardio, isTrue);
    expect(original.selected(const GymEquipment()), {0});
  });

  testWidgets('only Continue commits the location and cardio draft', (
    tester,
  ) async {
    await openEquipment(tester);
    expect(tester.getSemantics(full), isSemantics(isSelected: true));
    await pressGym(tester, home);
    await pressGym(tester, cardio);
    await pressGym(tester, back);
    await pressGym(tester, next);
    expect(tester.getSemantics(full), isSemantics(isSelected: true));
    expect(tester.widget<Switch>(cardio).value, isTrue);
    await pressGym(tester, building);
    await pressGym(tester, cardio);
    final advance = tester
        .widget<BaseStepActionsWidget>(find.byType(BaseStepActionsWidget))
        .onPressed!;
    advance();
    advance();
    await tester.pumpAndSettle();
    await pressGym(tester, back);
    expect(tester.getSemantics(building), isSemantics(isSelected: true));
    await pressGym(tester, home);
    await pressGym(tester, cardio);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await pressGym(tester, next);
    expect(tester.getSemantics(building), isSemantics(isSelected: true));
    expect(tester.widget<Switch>(cardio).value, isFalse);
    await pressGym(tester, next);
    await pressGym(tester, find.text('Generate my plan'));
    expect(find.text('Building gym · 45 min per session'), findsOneWidget);
    expect(find.text('Strength and cardio'), findsNothing);
  });

  testWidgets(
    'short and completed back swipes keep and discard the draft',
    (tester) async {
      await openEquipment(tester);
      await pressGym(tester, home);
      for (final distance in [70.0, 295.0]) {
        final drag = await tester.startGesture(const Offset(3, 350));
        await drag.moveBy(const Offset(25, 0));
        await tester.pump();
        await drag.moveBy(Offset(distance, 0));
        await tester.pump(const Duration(milliseconds: 380));
        await drag.up();
        await tester.pumpAndSettle();
        if (distance < 100) {
          expect(tester.getSemantics(home), isSemantics(isSelected: true));
        }
      }
      expect(home, findsNothing);
      await pressGym(tester, next);
      expect(tester.getSemantics(full), isSemantics(isSelected: true));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('manual replacements and completed sets survive a venue edit', (
    tester,
  ) async {
    await openEquipment(tester);
    await pressGym(tester, home);
    await openDay(tester);
    expect(find.text('$sample\nBarbell · Dumbbells'), findsOneWidget);
    await pressGym(tester, find.text('Begin workout'));
    await pressGym(tester, find.text('Finish set'));
    await pressGym(tester, find.text('Resume exercise'));
    await pressGym(tester, back);
    await pressGym(tester, find.text('Replace exercise'));
    final option = find.descendant(
      of: find.byType(BaseAdaptiveSheetWidget),
      matching: find.text('Bent-over row'),
    );
    await pressGym(tester, option);
    await pressGym(tester, find.text('Lat pulldown'));
    expect(find.text('$sample\nBarbell · Cable'), findsOneWidget);
    await pressGym(tester, find.byTooltip('Back'));
    await pressGym(tester, find.byTooltip('Edit plan'));
    await pressGym(tester, back);
    await pressGym(tester, building);
    await openDay(tester);
    expect(find.text('$sample\nBarbell · Cable'), findsOneWidget);
    expect(find.text('Bent-over row'), findsNothing);
    expect(find.text('Lat pulldown'), findsOneWidget);
    final training = tester.widget<GymTrainingWidget>(
      find.byType(GymTrainingWidget),
    );
    expect(training.routines.first, [2, 6, 5]);
    expect(training.preferences.equipmentChoice.location, isA<BuildingGym>());
    await pressGym(tester, find.text('Bench press'));
    final sets = tester.widget<GymSetsWidget>(find.byType(GymSetsWidget)).sets;
    expect(sets.first, (weight: 60, repetitions: 8, done: true));
    expect(sets.where((set) => set.done), hasLength(1));
  });

  for (final portuguese in [true, false]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'compact sample equipment disclosure pt=$portuguese $brightness',
        (tester) async {
          await openEquipment(
            tester,
            compact: true,
            portuguese: portuguese,
            brightness: brightness,
          );
          final disclosure = find.text(
            portuguese
                ? 'O local aparece no resumo e não altera os exercícios do exemplo.'
                : 'Location is shown in the summary and does not change the sample exercises.',
          );
          expect(disclosure, findsOneWidget);
          final location = find.text(portuguese ? 'Em casa' : 'Home');
          await pressGym(tester, location);
          expect(
            tester.getSemantics(location),
            isSemantics(
              isSelected: true,
              isChecked: true,
              isInMutuallyExclusiveGroup: true,
            ),
          );
          await pressGym(
            tester,
            find.text(portuguese ? 'Continuar' : 'Continue'),
          );
          await pressGym(
            tester,
            find.text(portuguese ? 'Gerar meu plano' : 'Generate my plan'),
          );
          expect(
            find.text(
              portuguese
                  ? 'Em casa · 45 min por sessão'
                  : 'Home · 45 min per session',
            ),
            findsOneWidget,
          );
          await pressGym(
            tester,
            find.text(portuguese ? 'Usar este plano' : 'Use this plan'),
          );
          await pressGym(tester, find.text(portuguese ? 'Pular' : 'Skip'));
          await pressGym(
            tester,
            find.text(portuguese ? 'Começar treino' : 'Start workout'),
          );
          final tools = find.text(
            portuguese
                ? 'Exemplo sem adaptação ao local\nBarra · Halteres'
                : '$sample\nBarbell · Dumbbells',
          );
          await tester.ensureVisible(tools);
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(tools).label,
            contains(portuguese ? 'Halteres' : 'Dumbbells'),
          );
          expect(
            find.text(portuguese ? 'Supino reto' : 'Bench press'),
            findsOneWidget,
          );
          expect(
            find.text(portuguese ? 'Remada curvada' : 'Bent-over row'),
            findsOneWidget,
          );
          final button = find.byType(GymStartWidget);
          final before = tester.getRect(button);
          await tester.ensureVisible(
            find.text(portuguese ? 'Trocar exercício' : 'Replace exercise'),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(button), before);
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
