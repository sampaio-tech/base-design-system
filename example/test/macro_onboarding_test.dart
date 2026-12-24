import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/breakfast_scene_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/macro_onboarding_widget.dart';
import 'package:base_design_system_example/journey/macro_preferences_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'camera_photograph_test.dart' show sampleImage;
import 'gym_flow_test.dart' show configureGym;
import 'journey_index_test.dart' show activate, openIndex;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'Breakfast photo, fixed primary and name in ${brightness.name}',
      (tester) async {
        configureGym(tester);
        final provider = (await tester.runAsync(sampleImage))!;
        await tester.pumpWidget(
          ExampleApplicationWidget(
            initialBrightness: brightness,
            locale: const Locale('pt'),
            journey: const Welcome(),
            cameraPhotograph: provider,
          ),
        );
        final photo = find.byType(BreakfastPhotographWidget);
        expect(photo, findsOneWidget);
        await tester.runAsync(
          () => precacheImage(provider, tester.element(photo)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BreakfastPlaceholderWidget), findsNothing);
        expect(tester.getSize(photo).width, 350);
        expect(tester.getSize(photo).height, closeTo(318, .01));
        expect(find.bySemanticsLabel('Foto da refeição'), findsOneWidget);
        expect(find.text('Café da manhã'), findsOneWidget);
        expect(find.text('Ver macros'), findsOneWidget);
        final action = find.widgetWithText(FilledButton, 'Começar');
        final style = tester.widget<FilledButton>(action).style!;
        expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w800);
        expect(style.textStyle!.resolve({})!.fontSize, 18);
        expect(
          style.backgroundColor!.resolve({}),
          brightness == Brightness.light
              ? const Color(0xff2252d9)
              : const Color(0xff90baff),
        );
        expect(tester.getSize(action).height, greaterThanOrEqualTo(58));
        await activate(tester, action);
        expect(find.byType(TextField), findsOneWidget);
        expect(photo, findsNothing);
        await activate(tester, find.byType(BackButton));
        expect(photo, findsOneWidget);
      },
    );

    testWidgets(
      'Diary choices survive review and editing in ${brightness.name}',
      (tester) async {
        configureGym(tester);
        await tester.pumpWidget(
          ExampleApplicationWidget(
            initialBrightness: brightness,
            journey: const Profile(9),
          ),
        );
        await tester.pumpAndSettle();
        final switches = find.byType(Switch);
        expect(tester.widgetList<Switch>(switches).map((item) => item.value), [
          true,
          true,
          false,
          false,
        ]);
        final water = find.text('Water');
        await activate(tester, water);
        expect(
          tester.getSemantics(water),
          isSemantics(isToggled: true, hasTapAction: true),
        );
        await activate(tester, find.text('Continue'));
        expect(find.text('Calories, Macronutrients, Water'), findsOneWidget);
        await activate(tester, find.text('Daily summary'));
        expect(tester.widget<Switch>(switches.at(2)).value, isTrue);
        await activate(tester, switches.at(2));
        await activate(tester, find.text('Continue'));
        expect(find.text('Create profile'), findsOneWidget);
        await activate(tester, find.byType(BackButton));
        expect(tester.widget<Switch>(switches.at(2)).value, isFalse);
      },
    );
  }

  testWidgets(
    'Gallery keeps goal across theme and resets to the example choice',
    (tester) async {
      await openIndex(tester);
      await activate(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('MacroSecret')),
          matching: find.text('All screens'),
        ),
      );
      await activate(
        tester,
        find.byKey(const ValueKey('MacroSecret/screen/5')),
      );
      final first = find.text('Lose weight');
      await activate(tester, first);
      await activate(tester, find.byTooltip('Switch theme'));
      expect(
        tester.getSemantics(first),
        isSemantics(isChecked: true, isSelected: true, hasTapAction: true),
      );
      await activate(tester, find.text('Continue'));
      await activate(tester, find.byType(BackButton));
      expect(tester.getSemantics(first), isSemantics(isSelected: true));
      await activate(tester, find.byTooltip('Reset entry screen'));
      expect(
        tester.getSemantics(find.text('Maintain weight')),
        isSemantics(isChecked: true, isSelected: true),
      );
    },
  );

  testWidgets(
    'Compact reduced motion keeps controls reachable without private media',
    (tester) async {
      configureGym(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(journey: Welcome()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BreakfastPhotographWidget), findsNothing);
      expect(find.byType(MacroMealLabelWidget), findsNWidgets(2));
      expect(find.text('Get started').hitTestable(), findsOneWidget);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          key: ValueKey('preferences'),
          journey: Profile(6),
        ),
      );
      await tester.pumpAndSettle();
      final action = find.byType(FilledButton);
      final original = tester.getRect(action);
      final last = find.text('Gain weight');
      await activate(tester, last);
      expect(tester.getRect(action), original);
      final mark = find.descendant(
        of: find.byType(MacroGoalWidget).last,
        matching: find.byType(BaseSelectionMotionWidget),
      );
      final fade = find.descendant(
        of: mark,
        matching: find.byType(AnimatedOpacity),
      );
      expect(tester.widget<AnimatedOpacity>(fade).duration, Duration.zero);
      expect(tester.getSemantics(last), isSemantics(isChecked: true));
    },
  );
}
