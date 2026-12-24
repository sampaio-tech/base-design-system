import 'dart:typed_data';
import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/macros/macros_data.dart' show Lunch;
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'camera_photograph_test.dart' show sampleImage;
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show prepareHealth, openHealth, pressHealth;
import 'health_registration_test.dart' show sessionOf;

String fieldValue(WidgetTester tester, String id) => tester
    .widget<TextField>(find.byKey(ValueKey('health/$id')))
    .controller!
    .text;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  for (final failed in [false, true]) {
    testWidgets(
      'Text after cancelling a ${failed ? "failed" : "missing"} image never populates nutrition',
      (tester) async {
        await prepareHealth(tester);
        final provider = failed
            ? MemoryImage(Uint8List.fromList([0, 1, 2]))
            : null;
        await tester.pumpWidget(
          ExampleApplicationWidget(
            healthStart: const (
              presentation: HealthIcons(),
              stage: HealthCamera(),
            ),
            locale: const Locale('pt'),
            cameraPhotograph: provider,
          ),
        );
        if (provider != null) {
          final context = tester.element(find.byType(HealthCameraWidget));
          await tester.runAsync(
            () => precacheImage(provider, context, onError: (error, stack) {}),
          );
        }
        await tester.pumpAndSettle();
        expect(
          find.text(failed ? 'Erro ao carregar a foto' : 'Foto não disponível'),
          findsOneWidget,
        );
        final original = sessionOf(tester);
        await pressHealth(tester, 'photo-close');
        await pressHealth(tester, 'quick');
        await pressHealth(tester, 'action/1');
        final field = find.byKey(const ValueKey('health/description'));
        final next = find.byKey(const ValueKey('health/description-next'));
        expect(fieldValue(tester, 'description'), isEmpty);
        await tester.enterText(field, '   ');
        await tester.pumpAndSettle();
        expect(tester.widget<HealthActionWidget>(next).onPressed, isNull);
        await tester.enterText(field, '1 maçã');
        await tester.pumpAndSettle();
        await pressHealth(tester, 'description-next');
        expect(fieldValue(tester, 'name'), '1 maçã');
        for (final id in [
          'portion',
          'energy',
          'nutrient/0',
          'nutrient/1',
          'nutrient/2',
        ]) {
          expect(fieldValue(tester, id), isEmpty);
        }
        expect(find.textContaining('anqueca'), findsNothing);
        expect(find.textContaining('360'), findsNothing);
        expect(
          tester
              .widget<HealthManualWidget>(find.byType(HealthManualWidget))
              .product,
          isNull,
        );
        expect(
          tester
              .widget<HealthActionWidget>(find.byType(HealthActionWidget))
              .onPressed,
          isNull,
        );
        await pressHealth(tester, 'registration-back');
        expect(fieldValue(tester, 'description'), '1 maçã');
        await pressHealth(tester, 'description-close');
        await pressHealth(tester, 'quick');
        await pressHealth(tester, 'action/1');
        expect(fieldValue(tester, 'description'), isEmpty);
        await pressHealth(tester, 'description-close');
        expect(sessionOf(tester).journal, same(original.journal));
        expect(sessionOf(tester).favorites, same(original.favorites));
        expect(sessionOf(tester).total.calories, 570);
      },
      variant: ios,
    );
  }

  testWidgets(
    'Only explicit review saves one aggregate lunch across presentations',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao camera', '/13');
      await pressHealth(tester, 'example');
      expect(find.text('140 g'), findsOneWidget);
      expect(find.text('40 g'), findsOneWidget);
      expect(find.textContaining('não foi analisada'), findsOneWidget);
      expect(sessionOf(tester).journal.entries.length, 3);
      await pressGym(tester, find.text('Conferir porção'));
      expect(fieldValue(tester, 'portion'), '180');
      await pressHealth(tester, 'meal-choice');
      await pressGym(tester, find.text('Almoço').last);
      await pressGym(tester, find.text('Revisar alimento'));
      expect(find.text('340 kcal'), findsOneWidget);
      expect(find.text('20 kcal'), findsOneWidget);
      final review = tester.widget<HealthReviewWidget>(
        find.byType(HealthReviewWidget),
      );
      expect(review.entry.amount, 180);
      expect(review.entry.value.calories, 360);
      expect(review.entry.value.grams, [54, 13.5, 10]);
      expect(review.entry.meal, isA<Lunch>());
      expect(sessionOf(tester).total.calories, 570);
      final save = find.text('Salvar refeição');
      await tester.tap(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      await pressHealth(tester, 'presentation');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      final saved = sessionOf(tester);
      expect(saved.journal.entries.length, 4);
      expect(saved.total.calories, 930);
      expect(saved.total.grams, [107, 71.5, 24]);
      final items = saved.journal.items(HealthSession.today, const Lunch());
      expect(items.length, 2);
      expect(items.last.food, same(HealthProduct.pancakes.food));
      expect(items.last.amount, 180);
      expect(
        tester
            .widget<HealthIntakeWidget>(find.byType(HealthIntakeWidget))
            .vivid,
        isTrue,
      );
      await pressHealth(tester, 'meal/1');
      expect(find.text('180 g · 360 kcal'), findsOneWidget);
      await pressHealth(tester, 'remove/1');
      await pressHealth(tester, 'save');
      expect(sessionOf(tester).total.calories, 570);
      expect(sessionOf(tester).journal.entries.length, 3);
    },
    variant: ios,
  );

  testWidgets(
    'A synthetic image is display only and direct example entries are unsaved',
    (tester) async {
      await prepareHealth(tester);
      final provider = (await tester.runAsync(sampleImage))!;
      for (final stage in const <HealthStage>[
        HealthCamera(),
        HealthAnalysis(),
        HealthReview(),
      ]) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            locale: const Locale('en'),
            healthStart: (presentation: const HealthStandard(), stage: stage),
            cameraPhotograph: provider,
          ),
        );
        final context = tester.element(
          find.byType(HealthFlowWidget, skipOffstage: false),
        );
        await tester.runAsync(() => precacheImage(provider, context));
        await tester.pumpAndSettle();
        final picture = find.byWidgetPredicate(
          (widget) => widget is Image && widget.image == provider,
        );
        expect(picture, findsOneWidget);
        expect(find.textContaining('Analyzing'), findsNothing);
        if (stage is HealthAnalysis) {
          expect(find.textContaining('No photo was analyzed'), findsOneWidget);
        }
        if (stage is HealthCamera) {
          expect(find.text('Demo photo'), findsOneWidget);
        }
        expect(sessionOf(tester).journal.entries.length, 3);
        expect(sessionOf(tester).total.calories, 570);
        expect(tester.takeException(), isNull);
      }
    },
    variant: ios,
  );

  testWidgets(
    'A manually supplied serving only updates the selected day after review',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          locale: Locale('pt'),
          healthStart: (presentation: HealthStandard(), stage: HealthHome()),
        ),
      );
      await tester.pumpAndSettle();
      await pressHealth(tester, 'date');
      await pressHealth(tester, 'previous');
      final yesterday = DateUtils.addDaysToDate(HealthSession.today, -1);
      await pressHealth(tester, 'quick');
      await pressHealth(tester, 'action/1');
      await tester.enterText(
        find.byKey(const ValueKey('health/description')),
        'Iogurte grego',
      );
      await tester.pumpAndSettle();
      await pressHealth(tester, 'description-next');
      for (final (id, value) in [
        ('portion', '85'),
        ('energy', '75'),
        ('nutrient/0', '7,5'),
        ('nutrient/1', '6'),
        ('nutrient/2', '1'),
      ]) {
        final field = find.byKey(ValueKey('health/$id'));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }
      await pressGym(tester, find.text('Revisar alimento'));
      expect(sessionOf(tester).journal.items(yesterday), isEmpty);
      expect(find.byType(HealthPhotoFallbackWidget), findsNothing);
      await pressGym(tester, find.text('Salvar refeição'));
      final journal = sessionOf(tester).journal;
      expect(journal.items(yesterday).single.food.name, 'Iogurte grego');
      expect(journal.total(yesterday).grams, [7.5, 6, 1]);
      expect(journal.total(yesterday).calories, 75);
      expect(journal.total(HealthSession.today).calories, 570);
    },
    variant: ios,
  );

  testWidgets(
    'Direct text entry remains reachable with keyboard, large type and reduced motion',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          locale: Locale('en'),
          initialBrightness: Brightness.dark,
          healthStart: (presentation: HealthIcons(), stage: HealthTextEntry()),
        ),
      );
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('health/description'));
      await tester.ensureVisible(input);
      await tester.enterText(input, 'One apple');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      await tester.pumpAndSettle();
      final action = find.byKey(const ValueKey('health/description-next'));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(tester.getRect(action).bottom, lessThanOrEqualTo(358.1));
      expect(tester.getRect(action).height, greaterThanOrEqualTo(48));
      await pressHealth(tester, 'description-next');
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(fieldValue(tester, 'name'), 'One apple');
      expect(fieldValue(tester, 'energy'), isEmpty);
      await pressHealth(tester, 'discard');
      expect(sessionOf(tester).total.calories, 570);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
