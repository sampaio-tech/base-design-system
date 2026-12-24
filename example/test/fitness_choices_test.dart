import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/fitness_choices_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;

Future<void> launchFitness(
  WidgetTester tester,
  JourneyStep step, {
  Brightness brightness = Brightness.light,
  bool compact = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = compact
      ? const Size(320, 568)
      : const Size(390, 844);
  addTearDown(tester.view.reset);
  if (compact) {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.runAsync(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
  await tester.pumpWidget(
    ExampleApplicationWidget(
      initialBrightness: brightness,
      concept: const Fitness(),
      journey: step,
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
}

void expectChoices(WidgetTester tester, List<String> labels) {
  final rows = tester.widgetList<FitnessChoiceWidget>(
    find.byType(FitnessChoiceWidget),
  );
  expect(rows.where((row) => row.selected).map((row) => row.label), labels);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Priorities and obstacles preserve edits in $brightness', (
      tester,
    ) async {
      await launchFitness(tester, const Username(), brightness: brightness);
      final action = find.byType(FilledButton);
      final style = tester.widget<FilledButton>(action).style!;
      expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w800);
      expect(style.textStyle!.resolve({})!.fontSize, 18);
      expect(
        style.backgroundColor!.resolve({}),
        brightness == Brightness.light
            ? const Color(0xff006948)
            : const Color(0xff6aeab1),
      );
      expect(tester.getRect(action), const Rect.fromLTWH(20, 748, 350, 58));
      final foreground = style.foregroundColor!.resolve({})!;
      final background = style.backgroundColor!.resolve({})!;
      expect(
        foreground,
        brightness == Brightness.light ? Colors.white : const Color(0xff08291d),
      );
      final foregroundLuminance = foreground.computeLuminance();
      final backgroundLuminance = background.computeLuminance();
      final contrast = brightness == Brightness.light
          ? (foregroundLuminance + .05) / (backgroundLuminance + .05)
          : (backgroundLuminance + .05) / (foregroundLuminance + .05);
      expect(contrast, greaterThanOrEqualTo(4.5));
      expect(
        tester.getSemantics(action),
        isSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      expectChoices(tester, [
        'Manter meu peso',
        'Planejar refeições',
        'Beber mais água',
      ]);
      expect(find.text('3 de 3'), findsOneWidget);
      final alternative = find.text('Ganhar peso');
      expect(
        tester.getSemantics(alternative),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      await activate(tester, find.text('Manter meu peso'));
      expect(find.text('2 de 3'), findsOneWidget);
      expect(
        tester.getSemantics(alternative),
        isSemantics(isEnabled: true, hasTapAction: true),
      );
      await activate(tester, alternative);
      await activate(tester, action);
      expectChoices(tester, ['Dias muito corridos', 'Não sei o que preparar']);
      await activate(tester, find.text('Nada disso'));
      expectChoices(tester, ['Nada disso']);
      await activate(tester, find.text('Horários irregulares'));
      expectChoices(tester, ['Horários irregulares']);
      await activate(tester, find.byType(BackButton));
      expectChoices(tester, [
        'Ganhar peso',
        'Planejar refeições',
        'Beber mais água',
      ]);
      await activate(tester, action);
      expectChoices(tester, ['Horários irregulares']);
      await activate(tester, action);
      expect(find.byType(FitnessChoicesWidget), findsNothing);
      await activate(tester, find.text('Quero experimentar'));
      expectChoices(tester, ['Planejar o almoço', 'Levar água comigo']);
      await activate(tester, find.text('Incluir frutas nos lanches'));
      await activate(tester, action);
      expect(find.byType(FitnessChoicesWidget), findsNothing);
      await activate(tester, find.byType(BackButton));
      expectChoices(tester, [
        'Planejar o almoço',
        'Levar água comigo',
        'Incluir frutas nos lanches',
      ]);
    });
  }

  testWidgets(
    'Gallery preserves habits on theme change and resets only on request',
    (tester) async {
      await openIndex(tester);
      await activate(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('MyFitnessPal')),
          matching: find.text('All screens'),
        ),
      );
      await activate(
        tester,
        find.byKey(const ValueKey('MyFitnessPal/screen/5')),
      );
      await activate(tester, find.text('Carry water'));
      await activate(tester, find.byTooltip('Switch theme'));
      expectChoices(tester, ['Plan lunch']);
      await activate(tester, find.byTooltip('Reset entry screen'));
      expectChoices(tester, ['Plan lunch', 'Carry water']);
    },
  );

  testWidgets(
    'Compact large text keeps the last choice reachable without motion',
    (tester) async {
      await launchFitness(tester, const Profile(6), compact: true);
      final header = find.byType(BackButton);
      final action = find.byType(FilledButton);
      final top = tester.getRect(header);
      final bottom = tester.getRect(action);
      final last = find.text('Fazer uma pausa para caminhar');
      await activate(tester, last);
      expect(tester.getRect(header), top);
      expect(tester.getRect(action), bottom);
      expect(
        tester.getSemantics(last),
        isSemantics(isChecked: true, hasTapAction: true),
      );
      final fade = find.descendant(
        of: find.byType(BaseSelectionMotionWidget).last,
        matching: find.byType(AnimatedOpacity),
      );
      expect(tester.widget<AnimatedOpacity>(fade).duration, Duration.zero);
    },
  );

  testWidgets('Keyboard focus and cancelled taps do not toggle obstacles', (
    tester,
  ) async {
    await launchFitness(tester, const Profile(4));
    final clock = find.text('Horários irregulares');
    final gesture = await tester.startGesture(tester.getCenter(clock));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.cancel();
    await tester.pumpAndSettle();
    expectChoices(tester, ['Dias muito corridos', 'Não sei o que preparar']);
    final clockRow = find.ancestor(
      of: clock,
      matching: find.byType(FitnessChoiceWidget),
    );
    final border = find.descendant(
      of: clockRow,
      matching: find.byType(DecoratedBox),
    );
    bool hasFocusOutline() => tester
        .widgetList<DecoratedBox>(border)
        .any(
          (box) =>
              box.decoration is BoxDecoration &&
              ((box.decoration as BoxDecoration).boxShadow?.any(
                    (shadow) => shadow.color == const Color(0xff254bc7),
                  ) ??
                  false),
        );
    expect(hasFocusOutline(), isFalse);
    Focus.of(tester.element(clock)).requestFocus();
    await tester.pumpAndSettle();
    expect(hasFocusOutline(), isTrue);
    expect(
      tester.getSemantics(clock),
      isSemantics(isFocused: true, isChecked: false),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expectChoices(tester, [
      'Dias muito corridos',
      'Não sei o que preparar',
      'Horários irregulares',
    ]);
  });

  testWidgets('Matching step numbers do not change other journeys', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    for (final concept in const <Concept>[
      MacroSecret(),
      Camera(),
      Menu(),
      Fitness(),
    ]) {
      for (final step in const <JourneyStep>[
        Username(),
        Profile(4),
        Profile(6),
        Benefits(),
      ]) {
        if (concept is Fitness && step is! Benefits) continue;
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            concept: concept,
            journey: step,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FitnessChoicesWidget), findsNothing);
        expect(tester.takeException(), isNull);
      }
    }
  });
}
