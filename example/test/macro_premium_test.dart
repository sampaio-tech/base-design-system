import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/breakfast_scene_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_plus_widget.dart';
import 'package:base_design_system_example/kitchen/plus_preview_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openPremium(
  WidgetTester tester,
  Brightness brightness, {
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
      journey: const Benefits(),
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pressLabel(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void expectMonthly(WidgetTester tester) {
  final target = find.bySemanticsLabel(
    r'Mensal, R$ 19,90 por mês, Sem período de teste',
  );
  expect(
    tester.getSemantics(target),
    isSemantics(
      isChecked: true,
      isSelected: true,
      isInMutuallyExclusiveGroup: true,
      hasTapAction: true,
    ),
  );
  expect(find.textContaining('renovação automática por'), findsNothing);
}

void main() {
  testWidgets(
    'Original Kitchen retains shared plan selection and revised Kitchen keeps its local selector',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      for (final edition in KitchenEdition.values) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            kitchenStart: const KitchenPlans(),
            kitchenEdition: edition,
            locale: const Locale('pt'),
          ),
        );
        await tester.pumpAndSettle();
        if (edition is KitchenOriginal) {
          expect(find.byType(PlansWidget), findsNothing);
          expect(find.byType(OriginalPlanPhotoWidget), findsOneWidget);
          expect(find.byType(OriginalPlanActionWidget), findsOneWidget);
          final selector = tester.widget<BasePlanSelectorWidget<Subscription>>(
            find.byType(BasePlanSelectorWidget<Subscription>),
          );
          expect(selector.selected, isA<Annual>());
          expect(find.text(r'R$ 9,95 por mês'), findsOneWidget);
          expect(find.text('Testar grátis por 7 dias'), findsOneWidget);
          expect(
            find.byType(BasePlanSelectorWidget<Subscription>),
            findsOneWidget,
          );
          expect(find.byType(PlusPreviewWidget), findsNothing);
        } else {
          expect(find.byType(PlansWidget), findsNothing);
          expect(
            find.byType(BasePlanSelectorWidget<Subscription>),
            findsNothing,
          );
          expect(find.byType(PlusPreviewWidget), findsOneWidget);
          final options = tester.widgetList<PlusChoiceWidget>(
            find.byType(PlusChoiceWidget),
          );
          final annual = options.singleWhere(
            (option) => option.label == 'Anual',
          );
          final monthly = options.singleWhere(
            (option) => option.label == 'Mensal',
          );
          expect(annual.price, r'R$ 119,40');
          expect(annual.selected, isTrue);
          expect(monthly.price, r'R$ 19,90');
          expect(monthly.selected, isFalse);
        }
        expect(find.byType(MacroPlansWidget), findsNothing);
        expect(find.text(r'R$ 119,40'), findsOneWidget);
        expect(find.text(r'R$ 19,90'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
  for (final brightness in Brightness.values) {
    testWidgets('monthly skips the trial and survives back in $brightness', (
      tester,
    ) async {
      await openPremium(tester, brightness);
      expect(find.byType(BreakfastPhotographWidget), findsNothing);
      expect(find.text(r'R$ 119,40 por ano'), findsOneWidget);
      expect(
        find.text(r'7 dias grátis · equivale a R$ 9,95/mês'),
        findsOneWidget,
      );
      final initial = tester.getRect(find.byType(FilledButton));
      await pressLabel(tester, 'Mensal');
      expectMonthly(tester);
      await pressLabel(tester, 'Comparar planos');
      expectMonthly(tester);
      expect(
        find.bySemanticsLabel('Registro manual, disponível nos dois planos'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Registro por voz, disponível somente no Premium',
        ),
        findsOneWidget,
      );
      expect(tester.getRect(find.byType(FilledButton)), initial);
      await pressLabel(tester, 'Escolher mensal');
      expect(
        find.text('Demonstração local. Sem cobrança ou envio de dados.'),
        findsOneWidget,
      );
      expect(find.byType(TimelineWidget), findsNothing);
      await pressLabel(tester, 'OK');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Comparar planos'), findsOneWidget);
      expectMonthly(tester);
    });

    testWidgets('annual terms, local notices and summary in $brightness', (
      tester,
    ) async {
      await openPremium(tester, brightness);
      await pressLabel(tester, 'Comparar planos');
      await pressLabel(tester, 'Ver os 7 dias grátis');
      expect(find.text(r'R$ 0,00'), findsOneWidget);
      expect(find.text(r'R$ 119,40 por ano'), findsOneWidget);
      expect(
        find.textContaining('Cancele antes para não pagar.'),
        findsOneWidget,
      );
      for (final (action, message) in [
        ('Restaurar compras', 'não acessa sua conta da loja'),
        ('Termos', 'Nenhuma assinatura é criada'),
        ('Privacidade', 'Nenhum dado é enviado'),
        ('Simular teste de 7 dias', 'Sem cobrança ou envio de dados'),
      ]) {
        await pressLabel(tester, action);
        expect(find.textContaining(message), findsOneWidget);
        await pressLabel(tester, 'OK');
        expect(find.byType(TimelineWidget), findsOneWidget);
      }
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(find.text('Começar'), findsOneWidget);
    });
  }

  testWidgets(
    'compact iOS comparison scrolls independently and keeps its plan after sheet dismissal',
    (tester) async {
      await openPremium(tester, Brightness.dark, compact: true);
      await pressLabel(tester, 'Comparar planos');
      final header = tester.getRect(find.byType(IconButton));
      final action = tester.getRect(find.byType(FilledButton));
      await tester.ensureVisible(find.text('Mensal'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(IconButton)), header);
      expect(tester.getRect(find.byType(FilledButton)), action);
      await pressLabel(tester, 'Mensal');
      expectMonthly(tester);
      final fades = find.descendant(
        of: find.byType(BaseSelectionMotionWidget),
        matching: find.byType(AnimatedOpacity),
      );
      expect(fades, findsNWidgets(2));
      expect(
        tester
            .widgetList<AnimatedOpacity>(fades)
            .every((fade) => fade.duration == Duration.zero),
        isTrue,
      );
      expect(find.byType(EditableText), findsNothing);
      await pressLabel(tester, 'Termos');
      expect(find.byType(BaseAdaptiveSheetWidget), findsOneWidget);
      await pressLabel(tester, 'OK');
      await tester.ensureVisible(find.text('Mensal'));
      await tester.pumpAndSettle();
      expectMonthly(tester);
      await pressLabel(tester, 'Anual');
      await pressLabel(tester, 'Ver os 7 dias grátis');
      expect(find.text('Após 7 dias'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
