import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/training_banner_widget.dart';
import 'package:base_design_system_example/journey/nutrition_icon_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/server_parts_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

Future<void> openBenefits(
  WidgetTester tester,
  Brightness brightness, {
  bool compact = false,
}) async {
  await configurePhone(tester);
  tester.view.physicalSize = const Size(390, 844);
  tester.view.padding = const FakeViewPadding();
  tester.view.viewPadding = const FakeViewPadding();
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
      serverStart: const ServerBenefits(),
      initialBrightness: brightness,
      locale: Locale(compact ? 'en' : 'pt'),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final brightness in Brightness.values) {
    testWidgets(
      'benefits align the visible target and readable labels in $brightness',
      (tester) async {
        await openBenefits(tester, brightness);
        final banner = tester.getRect(find.byType(TrainingBannerWidget));
        expect(banner.width, closeTo(350, .01));
        expect(banner.height, closeTo(145, .01));
        final target = find.descendant(
          of: find.byType(IncomeGoalTargetWidget),
          matching: find.byType(NutritionIconWidget),
        );
        final box = tester.renderObject<RenderBox>(target);
        final unit = box.size.width / 36;
        final center = box.localToGlobal(Offset(17 * unit, 19 * unit));
        final edge = box.localToGlobal(Offset(31.5 * unit, 19 * unit));
        expect((edge - center).distance * 2, closeTo(70, .01));
        expect(center.dx - banner.left, closeTo(175, .01));
        expect(center.dy - banner.top, closeTo(73, .01));
        final labels = [
          find.text('Metas de renda'),
          find.text('Escalas').last,
          find.text('Vários trabalhos'),
        ];
        for (final (index, label) in labels.indexed) {
          final bounds = tester.getRect(label);
          expect(bounds.left, closeTo(62, .1));
          expect(
            bounds.center.dy,
            closeTo(banner.bottom + 122.5 + 44 * index, 1),
          );
          final style = tester.widget<Text>(label).style!;
          expect(style.fontSize, 16);
          expect(style.fontWeight, FontWeight.w500);
          final background = BaseThemeWidget.of(
            tester.element(label),
          ).colors.backgroundPrimary.computeLuminance();
          final foreground = style.color!.computeLuminance();
          final ratio = (foreground + .05) / (background + .05);
          expect(ratio < 1 ? 1 / ratio : ratio, greaterThanOrEqualTo(4.5));
        }
        await pressGym(tester, find.text('Mensal'));
        expect(find.text('Assinar plano mensal'), findsOneWidget);
        await pressGym(tester, find.text('Anual'));
        expect(find.text('Assinar plano anual'), findsOneWidget);
        expect(find.text(r'R$ 119,40'), findsOneWidget);
      },
      variant: ios,
    );

    testWidgets(
      'compact benefits keep the forecast free and review local in $brightness',
      (tester) async {
        await openBenefits(tester, brightness, compact: true);
        final header = find.text('ServerLife Premium');
        final title = tester.getRect(header);
        final action = find.text('Subscribe annually');
        final footer = tester.getRect(action);
        final last = find.text('Multiple jobs');
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        expect(last.hitTestable(), findsOneWidget);
        expect(tester.getRect(header), title);
        expect(tester.getRect(action), footer);
        expect(tester.getBottomLeft(last).dy, lessThan(footer.top));
        final banner = find.byType(TrainingBannerWidget);
        await tester.ensureVisible(banner);
        await tester.pumpAndSettle();
        final press = await tester.startGesture(tester.getCenter(banner));
        await tester.pump(const Duration(milliseconds: 120));
        await press.cancel();
        await tester.pumpAndSettle();
        expect(find.text('Subscribe annually'), findsOneWidget);
        await pressGym(tester, banner);
        expect(find.byType(IncomeGoalTargetWidget), findsNothing);
        await tester.ensureVisible(find.text('Income forecast'));
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel('Income forecast, included in both plans'),
          findsOneWidget,
        );
        await pressGym(tester, find.text('Monthly'));
        expect(
          tester.getSemantics(find.text('Monthly')),
          isSemantics(isSelected: true, isChecked: true),
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(IncomeGoalTargetWidget), findsOneWidget);
        expect(find.text('Subscribe monthly'), findsOneWidget);
        await pressGym(tester, find.text('Subscribe monthly'));
        expect(find.text('Review monthly plan'), findsOneWidget);
        await pressGym(tester, find.text('Subscribe monthly'));
        expect(find.textContaining('Local example'), findsOneWidget);
        await pressGym(tester, find.text('OK'));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await pressGym(tester, find.text('Annual'));
        expect(find.text('Subscribe annually'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );
  }
}
