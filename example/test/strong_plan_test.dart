import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_flow_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'strong_motion_test.dart' show launchStrong;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final notice = find.text(
      portuguese
          ? 'Valores ilustrativos. Nenhuma assinatura, renovação ou cobrança.'
          : 'Sample prices. No subscription, renewal or charge.',
    );
    final about = find.text(
      portuguese ? 'Sobre a demonstração' : 'About this demo',
    );
    final change = find.text(portuguese ? 'Trocar de plano' : 'Change plan');
    final annual = find.text(portuguese ? 'Anual' : 'Annual');
    final monthly = find.text(portuguese ? 'Mensal' : 'Monthly');
    final preview = find.text(
      portuguese ? 'Ver plano mensal' : 'View monthly plan',
    );
    for (final brightness in Brightness.values) {
      for (final compact in [false, true]) {
        testWidgets(
          'Strong plan preview $language $brightness compact $compact',
          (tester) async {
            await configurePhone(tester);
            await tester.runAsync(() async {
              await (FontLoader('RecipeAction')..addFont(
                    rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'),
                  ))
                  .load();
            });
            tester.view.physicalSize = compact
                ? const Size(320, 568)
                : const Size(390, 844);
            if (compact) {
              tester.platformDispatcher.textScaleFactorTestValue = 1.3;
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(disableAnimations: true);
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            await tester.pumpWidget(
              ExampleApplicationWidget(
                strongStart: const StrongReview(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              find.text(portuguese ? r'R$ 119,40' : r'R$ 119.40'),
              findsNWidgets(2),
            );
            expect(
              find.text(portuguese ? 'Total ilustrativo' : 'Sample total'),
              findsOneWidget,
            );
            expect(notice.hitTestable(), findsOneWidget);
            expect(about.hitTestable(), findsOneWidget);
            final button = find.ancestor(
              of: about,
              matching: find.byType(FilledButton),
            );
            final bounds = tester.getRect(button);
            final header = find.byType(BaseActionBarWidget);
            final top = tester.getRect(header);
            expect(bounds.height, greaterThanOrEqualTo(56));
            expect(bounds.left, closeTo(20, .1));
            expect(tester.getBottomLeft(notice).dy, lessThan(bounds.top));
            final style = tester.widget<FilledButton>(button).style!;
            final text = style.textStyle!.resolve({});
            expect(text?.fontWeight, FontWeight.w800);
            expect(text?.fontSize, 18);
            final foreground = style.foregroundColor!
                .resolve({})!
                .computeLuminance();
            final background = style.backgroundColor!
                .resolve({})!
                .computeLuminance();
            final levels = [foreground, background]..sort();
            expect(
              (levels.last + .05) / (levels.first + .05),
              greaterThanOrEqualTo(4.5),
            );
            await tester.ensureVisible(change);
            await tester.pumpAndSettle();
            expect(tester.getRect(button), bounds);
            expect(tester.getRect(header), top);
            expect(change.hitTestable(), findsOneWidget);
            await pressGym(tester, change);
            expect(notice.hitTestable(), findsOneWidget);
            await tester.ensureVisible(annual);
            await tester.pumpAndSettle();
            expect(tester.getSemantics(annual), isSemantics(isSelected: true));
            await pressGym(tester, monthly);
            expect(tester.getSemantics(monthly), isSemantics(isSelected: true));
            expect(preview.hitTestable(), findsOneWidget);
            await pressGym(tester, preview);
            expect(
              find.text(portuguese ? r'R$ 19,90' : r'R$ 19.90'),
              findsNWidgets(2),
            );
            expect(
              find.text(
                portuguese
                    ? 'Neste exemplo, a renovação é mensal até o cancelamento.'
                    : 'This sample plan renews monthly until cancelled.',
              ),
              findsOneWidget,
            );
            expect(
              find.textContaining(portuguese ? 'cobrados hoje' : 'today'),
              findsNothing,
            );
            expect(notice.hitTestable(), findsOneWidget);
            final action = tester.widget<FilledButton>(button).onPressed!;
            action();
            action();
            await tester.pumpAndSettle();
            expect(sheet, findsOneWidget);
            expect(find.byType(StrongPlanNoticeWidget), findsOneWidget);
            expect(
              find.textContaining(
                portuguese ? 'Demonstração local' : 'Local demo',
              ),
              findsOneWidget,
            );
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(sheet, findsNothing);
            expect(about, findsOneWidget);
            await pressGym(tester, change);
            await tester.ensureVisible(monthly);
            await tester.pumpAndSettle();
            expect(tester.getSemantics(monthly), isSemantics(isSelected: true));
            await pressGym(tester, annual);
            expect(
              find.text(portuguese ? 'Ver plano anual' : 'View annual plan'),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }

  testWidgets('measurements opens Pro and cancelling returns to the profile', (
    tester,
  ) async {
    final key = await launchStrong(tester, const StrongProfile());
    await pressGym(tester, find.text('Measurements'));
    await pressGym(tester, find.byTooltip('Compare plans'));
    expect(find.byTooltip('Strong Pro'), findsOneWidget);
    await pressGym(tester, find.text('Monthly'));
    await pressGym(tester, find.text('View monthly plan'));
    final about = find.text('About this demo');
    final focus = Focus.of(tester.element(about));
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    final shortPull = await tester.startGesture(
      tester.getTopLeft(sheet) + const Offset(190, 7),
    );
    await shortPull.moveBy(const Offset(0, 24));
    await tester.pump();
    await shortPull.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 340));
    await shortPull.up();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    final gesture = await tester.startGesture(
      tester.getTopLeft(sheet) + const Offset(190, 7),
    );
    await gesture.moveBy(const Offset(0, 26));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 350));
    await tester.pump(const Duration(milliseconds: 340));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(focus.hasFocus, isTrue);
    final staleNotice = tester
        .widget<FilledButton>(
          find.ancestor(of: about, matching: find.byType(FilledButton)),
        )
        .onPressed!;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(focus.hasFocus, isTrue);
    await swipe(tester, 75, key);
    expect(about, findsOneWidget);
    await swipe(tester, 295, key);
    expect(find.byTooltip('Strong Pro'), findsOneWidget);
    expect(find.text('View monthly plan'), findsOneWidget);
    staleNotice();
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    await pressGym(tester, find.text('View monthly plan'));
    staleNotice();
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(about, findsOneWidget);
    await pressGym(tester, find.byType(CloseButton));
    expect(find.text('Body measurements'), findsOneWidget);
    expect(find.text('Strong Pro'), findsNothing);
  }, variant: ios);

  testWidgets('legal actions explain the demo without changing the plan', (
    tester,
  ) async {
    await launchStrong(tester, const StrongReview());
    for (final (action, detail) in const [
      ('Restore purchases', 'cannot access your store account'),
      ('Terms', 'No subscription is created or renewed'),
      ('Privacy', 'No data is sent to the store'),
    ]) {
      await pressGym(tester, find.text(action));
      expect(find.textContaining(detail), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      expect(sheet, findsNothing);
      expect(find.text(r'R$ 119.40'), findsNWidgets(2));
    }
  }, variant: ios);
}
