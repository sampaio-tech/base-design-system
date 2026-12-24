import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/menu_setup_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;

Future<void> launchMenu(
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
      concept: const Menu(),
      journey: step,
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
}

List<String> selections(WidgetTester tester) => [
  for (final row in tester.widgetList<MenuChoiceWidget>(
    find.byType(MenuChoiceWidget),
  ))
    if (row.selected) row.label,
];

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'One goal, persistent radio and primary contrast in $brightness',
      (tester) async {
        await launchMenu(tester, const Welcome(), brightness: brightness);
        expect(selections(tester), ['Manter o peso']);
        final action = find.byType(FilledButton);
        final style = tester.widget<FilledButton>(action).style!;
        final foreground = style.foregroundColor!.resolve({})!;
        final background = style.backgroundColor!.resolve({})!;
        expect(
          background,
          brightness == Brightness.light
              ? const Color(0xffad174f)
              : const Color(0xffff95b7),
        );
        final luminance = [
          foreground.computeLuminance(),
          background.computeLuminance(),
        ]..sort();
        expect(
          (luminance.last + .05) / (luminance.first + .05),
          greaterThan(4.5),
        );
        expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w800);
        expect(style.textStyle!.resolve({})!.fontSize, 18);
        expect(tester.getRect(action), const Rect.fromLTWH(20, 748, 350, 58));
        final goal = find.text('Ganhar peso');
        await activate(tester, goal);
        await activate(tester, goal);
        expect(selections(tester), ['Ganhar peso']);
        expect(
          tester.getSemantics(goal),
          isSemantics(
            isChecked: true,
            isSelected: true,
            isInMutuallyExclusiveGroup: true,
            hasTapAction: true,
          ),
        );
        await activate(tester, action);
        expect(find.byType(MenuSetupWidget), findsNothing);
        await activate(tester, find.byType(BackButton));
        expect(selections(tester), ['Ganhar peso']);
      },
    );

    testWidgets('Multiple foods, empty selection and return in $brightness', (
      tester,
    ) async {
      await launchMenu(tester, const Profile(8), brightness: brightness);
      const initial = ['Ovos', 'Arroz', 'Frutas', 'Iogurte'];
      expect(selections(tester), initial);
      final chicken = find.text('Frango');
      final gesture = await tester.startGesture(tester.getCenter(chicken));
      await tester.pump(const Duration(milliseconds: 90));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(selections(tester), initial);
      for (final label in initial) {
        await activate(tester, find.text(label));
      }
      expect(selections(tester), isEmpty);
      await activate(tester, find.text('Continuar'));
      expect(find.byType(MealTimeRowWidget), findsNWidgets(4));
      await activate(tester, find.byType(BackButton));
      expect(selections(tester), isEmpty);
      Focus.of(tester.element(chicken)).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(chicken),
        isSemantics(
          isChecked: true,
          isInMutuallyExclusiveGroup: false,
          hasTapAction: true,
        ),
      );
      await activate(tester, find.text('Pão'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.byType(BackButton));
      expect(selections(tester), ['Frango', 'Pão']);
    });

    testWidgets(
      'Meal times validate, cancel and survive the review in $brightness',
      (tester) async {
        await launchMenu(tester, const Profile(9), brightness: brightness);
        final meals = find.byType(MealTimeRowWidget);
        expect(
          tester.widgetList<MealTimeRowWidget>(meals).map((item) => item.time),
          ['07h30', '12h30', '16h00', '20h00'],
        );
        final lunch = find.bySemanticsLabel('Editar horário de Almoço');
        expect(
          tester.getSemantics(lunch),
          isSemantics(isButton: true, hasTapAction: true),
        );
        await activate(tester, find.text('12h30'));
        final field = find.byType(TextField);
        final editor = find.byType(MealTimeEditorWidget);
        final local = MaterialLocalizations.of(tester.element(editor));
        final save = find.descendant(
          of: editor,
          matching: find.byType(FilledButton),
        );
        for (final value in ['', '24:00', '12:60', '8:1', 'invalid']) {
          await tester.enterText(field, value);
          await tester.pump();
          expect(tester.widget<FilledButton>(save).onPressed, isNull);
        }
        await tester.enterText(field, '14:10');
        await tester.pumpAndSettle();
        await activate(tester, find.text(local.cancelButtonLabel));
        expect(find.text('12h30'), findsOneWidget);
        await activate(tester, find.text('6'));
        expect(meals, findsNWidgets(6));
        await activate(tester, find.text('Ceia'));
        await tester.enterText(field, '23:59');
        await tester.pumpAndSettle();
        await activate(tester, save);
        await activate(tester, find.text('3'));
        expect(meals, findsNWidgets(3));
        await activate(tester, find.text('6'));
        expect(find.text('23h59'), findsOneWidget);
        await activate(tester, find.text('Café da manhã'));
        await tester.enterText(field, '0815');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('08h15'), findsOneWidget);
        for (var step = 9; step < 12; step++) {
          await activate(tester, find.byType(FilledButton));
        }
        expect(find.text('08h15 · Café da manhã'), findsOneWidget);
        expect(find.text('23h59 · Ceia'), findsOneWidget);
      },
    );
  }

  testWidgets('Compact layout with reduced motion and keyboard insets', (
    tester,
  ) async {
    await launchMenu(tester, const Profile(8), compact: true);
    final action = find.byType(FilledButton);
    final top = tester.getRect(find.byType(BackButton));
    final bottom = tester.getRect(action);
    await activate(tester, find.text('Iogurte'));
    expect(selections(tester), ['Ovos', 'Arroz', 'Frutas']);
    expect(tester.getRect(find.byType(BackButton)), top);
    expect(tester.getRect(action), bottom);
    final indicator = find.descendant(
      of: find.byType(BaseSelectionMotionWidget).last,
      matching: find.byType(AnimatedOpacity),
    );
    expect(
      tester.widget<AnimatedOpacity>(indicator.first).duration,
      Duration.zero,
    );
    await activate(tester, action);
    await activate(tester, find.text('Jantar'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 245);
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    await tester.enterText(field, '19h45');
    await tester.pumpAndSettle();
    final save = find.descendant(
      of: find.byType(MealTimeEditorWidget),
      matching: find.byType(FilledButton),
    );
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(323));
    await activate(tester, save);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('19h45'), findsOneWidget);
  });

  testWidgets(
    'Gallery keeps foods through theme changes and resets on request',
    (tester) async {
      await openIndex(tester);
      await activate(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('Alimente-se')),
          matching: find.text('All screens'),
        ),
      );
      await activate(
        tester,
        find.byKey(const ValueKey('Alimente-se/screen/7')),
      );
      await activate(tester, find.text('Chicken'));
      await activate(tester, find.byTooltip('Switch theme'));
      expect(selections(tester), [
        'Eggs',
        'Chicken',
        'Rice',
        'Fruit',
        'Yogurt',
      ]);
      await activate(tester, find.byTooltip('Reset entry screen'));
      expect(selections(tester), ['Eggs', 'Rice', 'Fruit', 'Yogurt']);
    },
  );

  testWidgets('Menu styling stays within the three named routes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    for (final concept in const <Concept>[
      MacroSecret(),
      Camera(),
      Fitness(),
      Menu(),
    ]) {
      final steps = concept is Menu
          ? const <JourneyStep>[Profile(7), Profile(10), Benefits()]
          : const <JourneyStep>[Welcome(), Profile(8), Profile(9)];
      for (final step in steps) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            concept: concept,
            journey: step,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MenuSetupWidget), findsNothing);
        expect(tester.takeException(), isNull);
      }
    }
  });
}
