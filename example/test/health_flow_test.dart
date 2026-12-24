import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, frame;

Future<void> prepareHealth(WidgetTester tester) async {
  await configurePhone(tester);
  await tester.runAsync(() async {
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
}

Future<void> pressHealth(WidgetTester tester, String id) =>
    pressGym(tester, find.byKey(ValueKey('health/$id')));

Future<void> openHealth(
  WidgetTester tester,
  String query,
  String destination,
) async {
  await pressGym(tester, find.byKey(const ValueKey('gallery/search')));
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
  await pressGym(
    tester,
    find.byKey(ValueKey('result/MacroSecret Saúde$destination')),
  );
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test(
    'The three sample entries account for all energy and nutrient values',
    () {
      final session = HealthSession.seed();
      expect(session.journal.entries.length, 3);
      expect(session.total.calories, 570);
      expect(session.total.grams, [53, 58, 14]);
      expect(
        session.journal.total(session.day, HealthSession.meals.first).calories,
        250,
      );
      expect(
        session.journal.total(session.day, HealthSession.meals.last).calories,
        320,
      );
      expect(
        session
            .select(session.day.subtract(const Duration(days: 2)))
            .total
            .calories,
        0,
      );
      for (final dark in [false, true]) {
        final palette = HealthPalette(dark);
        final first = palette.action.computeLuminance() + .05;
        final second = palette.onAction.computeLuminance() + .05;
        expect(
          first > second ? first / second : second / first,
          greaterThan(4.5),
        );
      }
    },
  );

  testWidgets('Every appended direct key opens the matching health screen', (
    tester,
  ) async {
    await prepareHealth(tester);
    for (final prefix in ['health', 'healthIcons']) {
      for (var index = 0; index < 18; index++) {
        await tester.pumpWidget(
          const ExampleApplicationWidget(showFlows: true, locale: Locale('en')),
        );
        await tester.pumpAndSettle();
        await pressGym(tester, find.byKey(ValueKey('$prefix/screen/$index')));
        final flow = tester.widget<HealthFlowWidget>(
          find.byType(HealthFlowWidget, skipOffstage: false),
        );
        expect(
          flow.initial.presentation is HealthIcons,
          prefix == 'healthIcons',
        );
        expect(
          flow.initial.stage.english,
          [
            'Home',
            'Daily intake',
            'Quick actions',
            'My favorites',
            'Manual entry',
            'Meal review',
            'Weekly overview',
            'Calories',
            'Macronutrients',
            'Workout library',
            'Medals',
            'Weekly challenge',
            'Camera preview',
            'Example analysis',
            'Text entry',
            'Energy',
            'Heart health',
            'Voice',
          ][index],
        );
        if (index == 2) await pressGym(tester, find.text('Cancel'));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
  }, variant: ios);

  testWidgets(
    'Gallery shares one diary across date, theme and presentation changes',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao inicio', '/1');
      expect(find.text('570'), findsOneWidget);
      await pressHealth(tester, 'quick');
      await pressHealth(tester, 'action/2');
      final semantics = tester.ensureSemantics();
      try {
        expect(
          tester
              .widget<HealthActionWidget>(
                find.byKey(const ValueKey('health/save')),
              )
              .onPressed,
          isNull,
        );
        await pressHealth(tester, 'food/1');
        expect(
          tester.getSemantics(find.byKey(const ValueKey('health/food/1'))),
          isSemantics(hasTapAction: true, isEnabled: true),
        );
      } finally {
        semantics.dispose();
      }
      await pressHealth(tester, 'save');
      expect(find.text('670'), findsOneWidget);
      await pressHealth(tester, 'intake');
      expect(find.text('350 kcal'), findsOneWidget);
      await pressHealth(tester, 'presentation');
      expect(
        tester
            .widget<HealthIntakeWidget>(find.byType(HealthIntakeWidget))
            .vivid,
        isTrue,
      );
      await pressGym(tester, find.byTooltip('Alternar tema'));
      expect(find.text('350 kcal'), findsOneWidget);
      await pressHealth(tester, 'back');
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'previous');
      expect(find.text('0'), findsOneWidget);
      await pressHealth(tester, 'quick');
      await pressHealth(tester, 'action/2');
      await pressHealth(tester, 'food/0');
      await pressHealth(tester, 'cancel');
      expect(find.text('0'), findsOneWidget);
      await pressHealth(tester, 'quick');
      await pressHealth(tester, 'action/2');
      await pressHealth(tester, 'food/0');
      await pressHealth(tester, 'save');
      expect(find.text('150'), findsOneWidget);
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'today');
      expect(find.text('670'), findsOneWidget);
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'previous');
      expect(find.text('150'), findsOneWidget);
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'today');
      expect(find.text('670'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Fluxos'));
      await openHealth(tester, 'health icons daily intake', ' Icons/2');
      expect(find.text('350 kcal'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Reiniciar tela de entrada'));
      expect(find.text('250 kcal'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'Direct quick actions explain the camera without changing the diary',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude icones acoes rapidas', ' Icons/3');
      await pressHealth(tester, 'action/0');
      expect(find.byType(HealthCameraWidget), findsOneWidget);
      expect(find.text('Foto não disponível'), findsOneWidget);
      await pressHealth(tester, 'photo-close');
      expect(find.text('570'), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets('Removing a banana changes the day only when saved', (
    tester,
  ) async {
    await prepareHealth(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        healthStart: (presentation: HealthIcons(), stage: HealthIntake()),
        locale: Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await pressHealth(tester, 'meal/0');
    await pressHealth(tester, 'remove/1');
    expect(find.text('150 kcal'), findsWidgets);
    await pressHealth(tester, 'cancel');
    expect(find.text('250 kcal'), findsOneWidget);
    await pressHealth(tester, 'meal/0');
    await pressHealth(tester, 'remove/1');
    await pressHealth(tester, 'save');
    expect(find.text('150 kcal'), findsOneWidget);
    expect(find.text('320 kcal'), findsOneWidget);
    await pressHealth(tester, 'back');
    expect(find.text('470'), findsOneWidget);
    expect(find.text('Carbs 23 g'), findsOneWidget);
    expect(find.text('Prot. 57 g'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'Reduced motion and enlarged text keep the log action reachable',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          healthStart: (presentation: HealthStandard(), stage: HealthIntake()),
          initialBrightness: Brightness.dark,
          locale: Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      final header = find.byKey(const ValueKey('health/back'));
      final footer = find.byKey(const ValueKey('health/log'));
      final top = tester.getRect(header);
      final bottom = tester.getRect(footer);
      await tester.ensureVisible(find.byKey(const ValueKey('health/meal/1')));
      await tester.pumpAndSettle();
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(bottom.height, greaterThanOrEqualTo(48));
      final button = find.descendant(
        of: footer,
        matching: find.byType(FilledButton),
      );
      final style = tester.widget<FilledButton>(button).style!;
      final foreground = style.foregroundColor!.resolve({})!;
      final background = style.backgroundColor!.resolve({})!;
      expect(foreground, const Color(0xff260f0b));
      expect(background, const Color(0xffff8874));
      expect(
        (background.computeLuminance() + .05) /
            (foreground.computeLuminance() + .05),
        greaterThan(4.5),
      );
      final label = tester.widget<Text>(
        find.descendant(of: footer, matching: find.text('Log food')),
      );
      expect(label.style!.fontWeight, FontWeight.w800);
      expect(label.style!.fontSize, 18);
      expect(label.style!.fontFamily, 'RecipeAction');
      expect(
        tester.getSemantics(button),
        isSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      await pressHealth(tester, 'log');
      await pressHealth(tester, 'action/1');
      await pressHealth(tester, 'voice-info');
      expect(find.text('Microphone unavailable'), findsOneWidget);
      expect(find.textContaining('does not record audio'), findsOneWidget);
      await pressHealth(tester, 'voice-close');
      await pressHealth(tester, 'description-close');
      expect(find.byType(HealthIntakeWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );

  for (final dark in [false, true]) {
    testWidgets(
      'Capture every health destination in ${dark ? "dark" : "light"} mode',
      (tester) async {
        await prepareHealth(tester);
        tester.view.physicalSize = const Size(390, 844);
        tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
        tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
        final path = Platform.environment['HEALTH_PHOTO'];
        final image = path == null
            ? null
            : MemoryImage(File(path).readAsBytesSync());
        for (final presentation in HealthPresentation.order) {
          for (final (index, stage) in HealthStage.order.indexed) {
            final boundary = GlobalKey();
            await tester.pumpWidget(
              RepaintBoundary(
                key: boundary,
                child: ExampleApplicationWidget(
                  healthStart: (presentation: presentation, stage: stage),
                  cameraPhotograph: image,
                  locale: const Locale('pt'),
                  initialBrightness: dark ? Brightness.dark : Brightness.light,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              find.byType(switch (stage) {
                HealthHome() => HealthHomeWidget,
                HealthIntake() => HealthIntakeWidget,
                HealthActions() => HealthActionsWidget,
                HealthFavorites() => HealthFavoritesWidget,
                HealthManual() => HealthManualWidget,
                HealthReview() => HealthReviewWidget,
                HealthReport() => HealthReportWidget,
                HealthLibrary() => HealthLibraryWidget,
                HealthMedals() => HealthMedalsWidget,
                HealthChallenge() => HealthChallengeWidget,
                HealthCamera() => HealthCameraWidget,
                HealthAnalysis() => HealthAnalysisWidget,
                HealthTextEntry() => HealthDescriptionWidget,
                HealthEnergy() => HealthEnergyWidget,
                HealthHeart() => HealthHeartWidget,
                HealthVoice() => HealthVoiceWidget,
              }),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
            await frame(
              tester,
              boundary,
              '${presentation.prefix}-${dark ? "dark" : "light"}-$index',
            );
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pumpAndSettle();
          }
        }
      },
      variant: ios,
    );
  }
}
