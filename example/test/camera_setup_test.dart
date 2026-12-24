import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/camera_setup_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;

Future<void> launchCamera(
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
      concept: const Camera(),
      journey: step,
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Welcome uses a local example in $brightness', (tester) async {
      await launchCamera(tester, const Welcome(), brightness: brightness);
      expect(find.text('Foto indisponível'), findsOneWidget);
      expect(find.text('Analisar foto'), findsNothing);
      expect(find.text('Foto de exemplo'), findsNothing);
      final action = find.byType(FilledButton);
      final style = tester.widget<FilledButton>(action).style!;
      expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w800);
      expect(style.textStyle!.resolve({})!.fontSize, 18);
      expect(
        style.backgroundColor!.resolve({}),
        brightness == Brightness.light
            ? const Color(0xff6030cc)
            : const Color(0xffc2acff),
      );
      expect(tester.getRect(action), const Rect.fromLTWH(20, 692, 350, 58));
      final foreground = style.foregroundColor!.resolve({})!;
      final background = style.backgroundColor!.resolve({})!;
      expect(
        foreground,
        brightness == Brightness.light ? Colors.white : const Color(0xff221242),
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
      await activate(tester, action);
      expect(find.byType(CameraSetupWidget), findsNothing);
      await activate(tester, find.byType(BackButton));
      expect(find.text('Começar'), findsOneWidget);
    });

    testWidgets('Diary choices and meal edits persist in $brightness', (
      tester,
    ) async {
      await launchCamera(tester, const Profile(11), brightness: brightness);
      final rows = find.byType(DiarySettingWidget);
      expect(
        tester.widgetList<DiarySettingWidget>(rows).map((row) => row.active),
        [true, true, false],
      );
      final exercise = find.bySemanticsLabel('Mostrar exercícios');
      expect(
        tester.getSemantics(exercise),
        isSemantics(isToggled: false, hasTapAction: true),
      );
      final gesture = await tester.startGesture(tester.getCenter(rows.first));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(tester.widget<DiarySettingWidget>(rows.first).active, isTrue);
      await activate(tester, find.text('Mostrar exercícios'));
      expect(
        tester.getSemantics(exercise),
        isSemantics(isToggled: true, hasTapAction: true),
      );
      await activate(tester, find.text('Continuar'));
      expect(find.text('Exemplo sem análise automática.'), findsOneWidget);
      expect(find.text('Total estimado'), findsNothing);
      expect(find.text('Fotografar meu prato'), findsNothing);
      expect(find.text('360 kcal'), findsOneWidget);
      expect(find.byType(MealPortionWidget), findsNWidgets(2));
      await activate(tester, find.text('Frutas vermelhas'));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'OK'))
            .onPressed,
        isNull,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), '70 g');
      final cancel = MaterialLocalizations.of(
        tester.element(find.byType(TextField)),
      ).cancelButtonLabel;
      await activate(tester, find.text(cancel));
      expect(find.text('40 g'), findsOneWidget);
      await activate(tester, find.text('Frutas vermelhas'));
      await tester.enterText(find.byType(TextField), '60 g');
      await activate(tester, find.text('OK'));
      expect(find.text('60 g'), findsOneWidget);
      expect(find.text('360 kcal'), findsOneWidget);
      expect(
        find.text('Valor fixo, mesmo ao editar as porções.'),
        findsOneWidget,
      );
      await activate(tester, find.byType(BackButton));
      expect(tester.widget<DiarySettingWidget>(rows.last).active, isTrue);
      await activate(tester, find.text('Continuar'));
      expect(find.text('60 g'), findsOneWidget);
      await activate(tester, find.text('Como registrar manualmente'));
      expect(find.byType(BaseAdaptiveSheetWidget), findsOneWidget);
      expect(find.textContaining('Nenhum registro é salvo'), findsOneWidget);
      final close = MaterialLocalizations.of(
        tester.element(find.byType(ManualInstructionsWidget)),
      ).closeButtonLabel;
      await activate(tester, find.text(close));
      expect(find.text('60 g'), findsOneWidget);
      await activate(tester, find.text('Ver planos'));
      expect(find.text('Cal AI Premium'), findsOneWidget);
    });
  }

  testWidgets(
    'Large text keeps the compact controls reachable without motion',
    (tester) async {
      await launchCamera(tester, const Profile(11), compact: true);
      final back = find.byType(BackButton);
      final primary = find.byType(FilledButton);
      final header = tester.getRect(back);
      final footer = tester.getRect(primary);
      final row = find.byType(DiarySettingWidget).last;
      await activate(tester, find.text('Mostrar exercícios'));
      final track = find.descendant(
        of: row,
        matching: find.byType(AnimatedAlign),
      );
      expect(tester.widget<AnimatedAlign>(track).duration, Duration.zero);
      expect(tester.getRect(back), header);
      expect(tester.getRect(primary), footer);
      await activate(tester, primary);
      await tester.ensureVisible(find.text('360 kcal'));
      await tester.pumpAndSettle();
      expect(tester.getRect(back), header);
      expect(
        tester.getBottomLeft(find.text('360 kcal')).dy,
        lessThan(tester.getTopLeft(primary).dy),
      );
      expect(primary.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Gallery theme preserves choices and reset restores defaults', (
    tester,
  ) async {
    await openIndex(tester);
    await activate(
      tester,
      find.descendant(
        of: find.byKey(const PageStorageKey('Cal AI')),
        matching: find.text('All screens'),
      ),
    );
    await activate(tester, find.byKey(const ValueKey('Cal AI/screen/10')));
    final first = find.byType(DiarySettingWidget).first;
    await activate(tester, find.text('Start with camera'));
    await activate(tester, find.byTooltip('Switch theme'));
    expect(tester.widget<DiarySettingWidget>(first).active, isFalse);
    await activate(tester, find.byTooltip('Reset entry screen'));
    expect(tester.widget<DiarySettingWidget>(first).active, isTrue);
  });
}
