import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_plus_widget.dart';
import 'package:base_design_system_example/kitchen/plus_preview_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;
import 'kitchen_plus_test.dart' show loadPlusFont;

Future<void> openPlans(
  WidgetTester tester,
  Brightness brightness, {
  bool compact = false,
  KitchenEdition edition = const KitchenOriginal(),
  KitchenStage start = const KitchenPlans(),
}) async {
  await configurePhone(tester);
  await loadPlusFont(tester);
  tester.view.padding = const FakeViewPadding();
  tester.view.viewPadding = const FakeViewPadding();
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
  await tester.pumpWidget(
    ExampleApplicationWidget(
      kitchenEdition: edition,
      kitchenStart: start,
      initialBrightness: brightness,
      locale: Locale(compact ? 'en' : 'pt'),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

double contrast(Color first, Color second) {
  final ratio =
      (first.computeLuminance() + .05) / (second.computeLuminance() + .05);
  return ratio < 1 ? 1 / ratio : ratio;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final badge = find.byKey(const ValueKey('original-plan-badge'));
  final action = find.byType(OriginalPlanActionWidget);
  for (final brightness in Brightness.values) {
    testWidgets(
      'original plan badge, annual price and orange action in $brightness',
      (tester) async {
        await openPlans(tester, brightness);
        final decoration = tester.widget<DecoratedBox>(badge).decoration;
        final surface = (decoration as BoxDecoration).color!;
        expect(surface, Colors.white);
        final label = find.descendant(
          of: badge,
          matching: find.text('ReciMe Plus'),
        );
        final star = tester.widget<BaseIconWidget>(
          find.descendant(of: badge, matching: find.byType(BaseIconWidget)),
        );
        expect(star.icon, BaseIconData.star);
        expect(contrast(star.color!, surface), greaterThanOrEqualTo(3));
        final text = tester.widget<Text>(label).style!;
        expect(contrast(text.color!, surface), greaterThanOrEqualTo(4.5));
        expect(tester.getSize(badge).height, closeTo(36, 1));
        final price = find.text(r'R$ 119,40');
        final amount = tester.widget<Text>(price).style!;
        expect(amount.fontFamily, 'Inter');
        expect(amount.fontSize, 22);
        expect(amount.fontWeight, FontWeight.w700);
        final colors = BaseThemeWidget.of(tester.element(price)).colors;
        expect(
          contrast(amount.color!, colors.backgroundSecondary),
          greaterThanOrEqualTo(4.5),
        );
        expect(tester.getTopLeft(price).dx, closeTo(33, 1));
        expect(find.text(r'R$ 9,95 por mês'), findsOneWidget);
        expect(find.text(r'R$ 19,90'), findsOneWidget);
        final button = tester.widget<FilledButton>(
          find.descendant(of: action, matching: find.byType(FilledButton)),
        );
        final style = button.style!;
        final background = style.backgroundColor!.resolve({})!;
        final foreground = style.foregroundColor!.resolve({})!;
        final dark = brightness == Brightness.dark;
        expect(background, Color(dark ? 0xffff9545 : 0xffc73e00));
        expect(contrast(foreground, background), closeTo(dark ? 8.1 : 5.1, .1));
        final primary = find.text('Testar grátis por 7 dias');
        final type = tester.widget<Text>(primary).style!;
        expect(type.fontFamily, 'RecipeAction');
        expect(type.fontWeight, FontWeight.w800);
        expect(type.fontSize, 18);
        expect(tester.getSize(action).height, greaterThanOrEqualTo(56));
        await pressGym(tester, primary);
        expect(find.textContaining('Sem conta, rede, compras'), findsOneWidget);
        await pressGym(tester, find.text('Cancelar'));
        expect(
          tester.getSemantics(find.text('Anual')),
          isSemantics(isSelected: true),
        );
        expect(primary, findsOneWidget);
      },
      variant: ios,
    );

    testWidgets(
      'compact original plans retain choices after cancel and back in $brightness',
      (tester) async {
        await openPlans(
          tester,
          brightness,
          compact: true,
          start: const TrialPicker(),
        );
        await pressGym(tester, find.text('See all plans'));
        final reminder = find.text('Email reminder');
        await pressGym(tester, reminder);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        await pressGym(tester, find.text('Monthly'));
        expect(reminder, findsNothing);
        expect(find.text('Try free for 7 days'), findsNothing);
        expect(find.text(r'R$ 19.90 · Per month, no trial'), findsOneWidget);
        final monthly = find.text('Subscribe monthly');
        await pressGym(tester, monthly);
        expect(
          find.textContaining('No account, network, purchase'),
          findsOneWidget,
        );
        await pressGym(tester, find.text('Cancel'));
        expect(monthly, findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(action, findsNothing);
        await pressGym(tester, find.text('See all plans'));
        expect(monthly, findsOneWidget);
        await pressGym(tester, find.text('Annual'));
        await tester.ensureVisible(reminder);
        await tester.pumpAndSettle();
        expect(reminder.hitTestable(), findsOneWidget);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        expect(find.text('Try free for 7 days'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );
  }

  testWidgets('revision keeps its independent Plus review', (tester) async {
    await openPlans(tester, Brightness.dark, edition: const KitchenRevision());
    expect(find.byType(PlusPreviewWidget), findsOneWidget);
    expect(badge, findsNothing);
    expect(action, findsNothing);
    await pressGym(tester, find.text('Mensal'));
    expect(find.text('Revisar plano mensal'), findsOneWidget);
    expect(find.text('Lembrete por e-mail'), findsNothing);
  }, variant: ios);
}
