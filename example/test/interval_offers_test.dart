import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'interval_motion_test.dart' show launchInterval;
import 'journey_motion_test.dart' show configurePhone, swipe;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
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
    final annualPrice = find.text(portuguese ? r'R$ 119,40' : r'R$ 119.40');
    final monthlyPrice = find.text(portuguese ? r'R$ 19,90' : r'R$ 19.90');
    final annualAction = find.text(
      portuguese ? 'Ver plano anual' : 'View annual plan',
    );
    final monthlyAction = find.text(
      portuguese ? 'Ver plano mensal' : 'View monthly plan',
    );

    void verifyDisclosure() {
      expect(notice.hitTestable(), findsOneWidget);
      for (final claim in [
        'Subscribe',
        'Assinar',
        'billed today',
        'cobrados hoje',
        'Total today',
        'Total de hoje',
        'Gym WP Pro',
      ]) {
        expect(find.textContaining(claim), findsNothing);
      }
    }

    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Local plan comparison and review $language $brightness $scale',
          (tester) async {
            await configurePhone(tester);
            final compact = scale > 1;
            tester.view.physicalSize = compact
                ? const Size(320, 568)
                : const Size(390, 844);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                FakeAccessibilityFeatures(disableAnimations: compact);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            await tester.pumpWidget(
              ExampleApplicationWidget(
                intervalStart: switch (scale) {
                  1.0 => const TimerBenefits(),
                  1.3 => const TimerCompare(),
                  _ => const TimerReview(),
                },
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            verifyDisclosure();
            if (scale == 1.4) {
              expect(annualPrice, findsNWidgets(2));
              expect(about.hitTestable(), findsOneWidget);
              await pressGym(tester, change);
            } else if (!compact) {
              expect(annualAction.hitTestable(), findsOneWidget);
              await pressGym(
                tester,
                find.byTooltip(
                  portuguese ? 'Compare os planos' : 'Compare plans',
                ),
              );
            }
            verifyDisclosure();
            expect(find.byTooltip('Interval Timer Pro'), findsOneWidget);
            expect(annualPrice, findsOneWidget);
            expect(monthlyPrice, findsOneWidget);
            expect(
              find.text(portuguese ? r'R$ 9,95 por mês' : r'R$ 9.95 per month'),
              findsOneWidget,
            );
            final footer = tester.getRect(notice);
            await tester.ensureVisible(annual);
            await tester.pumpAndSettle();
            expect(tester.getSemantics(annual), isSemantics(isSelected: true));
            await pressGym(tester, monthly);
            expect(tester.getSemantics(monthly), isSemantics(isSelected: true));
            expect(tester.getRect(notice), footer);
            await pressGym(tester, monthlyAction);
            verifyDisclosure();
            expect(monthlyPrice, findsNWidgets(2));
            expect(annualPrice, findsNothing);
            expect(
              find.text(portuguese ? 'Total ilustrativo' : 'Sample total'),
              findsOneWidget,
            );
            expect(
              find.textContaining(
                portuguese ? 'seria mensal' : 'renew monthly',
              ),
              findsOneWidget,
            );
            final focus = Focus.of(tester.element(about));
            focus.requestFocus();
            await tester.pumpAndSettle();
            expect(focus.hasFocus, isTrue);
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pumpAndSettle();
            expect(find.byType(AlertDialog), findsOneWidget);
            expect(
              find.textContaining(
                portuguese ? 'Demonstração local' : 'Silent local demo',
              ),
              findsOneWidget,
            );
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(find.byType(AlertDialog), findsNothing);
            expect(monthlyPrice, findsNWidgets(2));
            await pressGym(tester, change);
            await tester.ensureVisible(monthly);
            await tester.pumpAndSettle();
            expect(tester.getSemantics(monthly), isSemantics(isSelected: true));
            await pressGym(tester, annual);
            await pressGym(tester, annualAction);
            verifyDisclosure();
            expect(annualPrice, findsNWidgets(2));
            expect(monthlyPrice, findsNothing);
            expect(
              find.textContaining(
                portuguese ? 'seria anual' : 'renew annually',
              ),
              findsOneWidget,
            );
            await pressGym(tester, find.byType(CloseButton));
            expect(find.text('Tabata'), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }

  testWidgets(
    'Dismissal and back preserve the local selection without activating Pro',
    (tester) async {
      final key = await launchInterval(tester, const TimerBenefits());
      await pressGym(tester, find.text('Monthly'));
      await pressGym(tester, find.text('View monthly plan'));
      final about = find.text('About this demo');
      final button = find.ancestor(
        of: about,
        matching: find.byType(FilledButton),
      );
      final action = tester.widget<FilledButton>(button).onPressed!;
      await tester.tap(about);
      action();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      expect(find.byType(AlertDialog), findsNothing);
      await swipe(tester, 95, key);
      expect(about, findsOneWidget);
      await swipe(tester, 295, key);
      expect(find.text('View monthly plan'), findsOneWidget);
      await pressGym(tester, find.text('Restore purchases'));
      expect(
        find.textContaining('No device access, syncing or purchases.'),
        findsOneWidget,
      );
      await pressGym(tester, find.text('OK'));
      expect(find.text('View monthly plan'), findsOneWidget);
      await pressGym(tester, find.byType(CloseButton));
      action();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Tabata'), findsOneWidget);
    },
    variant: ios,
  );
}
