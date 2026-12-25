import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate;
import 'journey_motion_test.dart' show configurePhone;

Future<void> openTrialExample(
  WidgetTester tester, {
  JourneyStep step = const Trial(),
  Concept concept = const Camera(),
  String language = 'en',
  Brightness brightness = Brightness.light,
  bool compact = false,
}) async {
  await configurePhone(tester);
  tester.view.physicalSize = compact
      ? const Size(320, 568)
      : const Size(390, 844);
  if (compact) {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.runAsync(() async {
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
  await tester.pumpWidget(
    ExampleApplicationWidget(
      concept: concept,
      journey: step,
      initialBrightness: brightness,
      locale: Locale(language),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Only the annual choice opens the illustrative timeline', (
    tester,
  ) async {
    await openTrialExample(tester, step: const Comparison());
    await activate(tester, find.text('Monthly'));
    expect(find.text('Monthly, no trial'), findsWidgets);
    await activate(tester, find.text('Choose monthly'));
    expect(
      find.text('Local demo. No payment or data transfer.'),
      findsOneWidget,
    );
    expect(find.byType(TimelineWidget), findsNothing);
    await activate(tester, find.text('OK'));
    expect(
      tester.widget<PlansWidget>(find.byType(PlansWidget)).plan,
      isA<Monthly>(),
    );
    await activate(tester, find.text('Annual'));
    await activate(tester, find.text('Try free for 7 days'));
    expect(find.text('Sample annual plan and 7-day trial.'), findsOneWidget);
    expect(find.text(r'R$ 0.00'), findsOneWidget);
    expect(find.text(r'R$ 119.40 per year'), findsOneWidget);
    expect(find.text('Try free for 7 days'), findsNothing);
    await activate(tester, find.text('About this demo'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TimelineWidget), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester.widget<PlansWidget>(find.byType(PlansWidget)).plan,
      isA<Annual>(),
    );
    await activate(tester, find.text('Try free for 7 days'));
    expect(find.text('About this demo'), findsOneWidget);
  });

  testWidgets(
    'Closing the iOS notice preserves the example until explicit exit',
    (tester) async {
      await openTrialExample(tester);
      final action = find.text('About this demo');
      final focus = Focus.of(tester.element(action));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(JourneyNoticeWidget), findsOneWidget);
      await activate(tester, find.text('OK'));
      expect(find.byType(TimelineWidget), findsOneWidget);
      expect(focus.hasFocus, isTrue);
      final position = tester.getCenter(action);
      await tester.tapAt(position);
      await tester.tapAt(position);
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(find.byType(JourneyNoticeWidget), findsOneWidget);
      final gesture = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(190, 8),
      );
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 350));
      await gesture.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(190, 8),
        const Offset(0, 370),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.byType(TimelineWidget), findsOneWidget);
      expect(focus.hasFocus, isTrue);
      await activate(tester, action);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await activate(tester, find.byIcon(Icons.close));
      expect(find.byType(TimelineWidget), findsNothing);
      expect(find.text('Cal AI Premium'), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact Cal AI demo in $language and $brightness', (
        tester,
      ) async {
        await openTrialExample(
          tester,
          language: language,
          brightness: brightness,
          compact: true,
        );
        final portuguese = language == 'pt';
        final action = find.text(
          portuguese ? 'Sobre a demonstração' : 'About this demo',
        );
        final header = find.text('Cal AI Premium');
        final headerBounds = tester.getRect(header);
        final actionBounds = tester.getRect(action);
        expect(action.hitTestable(), findsOneWidget);
        expect(
          find
              .text(
                portuguese
                    ? 'Valores ilustrativos. Nenhuma assinatura, renovação ou cobrança.'
                    : 'Sample prices. No subscription, renewal or charge.',
              )
              .hitTestable(),
          findsOneWidget,
        );
        for (final line in [
          portuguese
              ? 'Plano anual e 7 dias ilustrativos.'
              : 'Sample annual plan and 7-day trial.',
          portuguese
              ? 'Refeição de exemplo. Nenhuma foto é analisada.'
              : 'Sample meal. No photo is analyzed.',
          portuguese
              ? 'Fim da demonstração. Nenhuma assinatura é iniciada.'
              : 'The demo ends. No subscription starts.',
          portuguese ? 'Preço ilustrativo' : 'Sample price',
          portuguese ? r'R$ 119,40 por ano' : r'R$ 119.40 per year',
        ]) {
          final label = find.text(line);
          await Scrollable.ensureVisible(tester.element(label), alignment: .5);
          await tester.pumpAndSettle();
          expect(label.hitTestable(), findsOneWidget);
          final paragraph = tester.renderObject<RenderParagraph>(label);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(tester.getRect(header), headerBounds);
          expect(tester.getRect(action), actionBounds);
        }
        final focus = Focus.of(tester.element(action));
        focus.requestFocus();
        await tester.pumpAndSettle();
        expect(focus.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(
          find.text(
            portuguese
                ? 'Nenhum teste foi ativado. Não há análise de foto, assinatura ou cobrança.'
                : 'No trial was activated. No photo analysis, subscription or charge.',
          ),
          findsOneWidget,
        );
        await activate(tester, find.text('OK'));
        expect(action.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final concept in const <Concept>[Fitness(), Menu()]) {
    testWidgets('Preserve the trial for ${concept.title}', (tester) async {
      await openTrialExample(tester, concept: concept);
      if (concept is Menu) {
        expect(find.text('Try free for 7 days'), findsNothing);
        expect(find.text('About this demo'), findsOneWidget);
        expect(find.text('Sample price'), findsOneWidget);
        expect(find.textContaining('photo'), findsNothing);
      } else {
        expect(find.text('Try free for 7 days'), findsOneWidget);
        expect(find.text('About this demo'), findsNothing);
        expect(find.text('After trial'), findsOneWidget);
      }
    });
  }
}
