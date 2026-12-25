import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_entry_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone, swipe;
import 'strong_motion_test.dart' show launchStrong;

StrongAccessWidget access(WidgetTester tester) =>
    tester.widget<StrongAccessWidget>(find.byType(StrongAccessWidget));

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final dialog = find.byType(AlertDialog);
  final ok = find.text('OK');
  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final skip = find.text(portuguese ? 'Pular' : 'Skip');
    final apple = find.text(
      portuguese ? 'Continuar com Apple' : 'Continue with Apple',
    );
    final google = find.text(
      portuguese ? 'Continuar com Google' : 'Continue with Google',
    );
    final signIn = find.text(
      portuguese
          ? 'Já tem uma conta? Entrar'
          : 'Already have an account? Sign in',
      findRichText: true,
    );
    final disclosure = find.text(
      portuguese
          ? 'Demonstração local. Não há conexão com contas, saúde ou serviços de pagamento.'
          : 'Local demo. No connection to accounts, health or payment services.',
    );

    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Only explicit acknowledgement opens Health $language $brightness $scale',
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
                strongStart: const StrongAccount(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final original = access(tester).session;
            final header = tester.getRect(skip);

            void verifyAccount() {
              expect(dialog, findsNothing);
              expect(access(tester).stage, isA<StrongAccount>());
              expect(access(tester).session, same(original));
              expect(tester.getRect(skip), header);
              expect(skip.hitTestable(), findsOneWidget);
            }

            await pressGym(tester, apple);
            expect(disclosure, findsOneWidget);
            await tester.tapAt(const Offset(8, 100));
            await tester.pumpAndSettle();
            verifyAccount();

            await pressGym(tester, google);
            expect(disclosure, findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            verifyAccount();

            await pressGym(tester, signIn);
            expect(disclosure, findsOneWidget);
            final touch = await tester.startGesture(tester.getCenter(ok));
            await touch.cancel();
            await tester.pumpAndSettle();
            expect(dialog, findsOneWidget);
            final focus = Focus.of(tester.element(ok));
            focus.requestFocus();
            await tester.pumpAndSettle();
            expect(focus.hasFocus, isTrue);
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pumpAndSettle();
            expect(dialog, findsNothing);
            expect(access(tester).stage, isA<StrongHealth>());
            expect(access(tester).session, same(original));
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            verifyAccount();
            expect(tester.getSemantics(skip), isSemantics(hasTapAction: true));
            await pressGym(tester, skip);
            expect(find.byType(StrongTrainingWidget), findsOneWidget);
            expect(dialog, findsNothing);
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }

  testWidgets(
    'Repeated notices and stale actions cannot skip or duplicate Health',
    (tester) async {
      final key = await launchStrong(tester, const StrongWelcome());
      await pressGym(tester, find.text('Get started'));
      final previous = access(tester).connect;
      final provider = find.text('Continue with Facebook');
      await tester.ensureVisible(provider);
      await tester.pumpAndSettle();
      await tester.tap(provider);
      previous('Continue with Apple');
      await tester.pumpAndSettle();
      expect(dialog, findsOneWidget);
      final button = find.widgetWithText(TextButton, 'OK');
      final dismissed = tester.widget<TextButton>(button).onPressed!;
      await tester.tapAt(const Offset(8, 100));
      await tester.pumpAndSettle();
      expect(access(tester).stage, isA<StrongAccount>());
      await pressGym(tester, find.text('Continue with email'));
      dismissed();
      await tester.pumpAndSettle();
      expect(dialog, findsOneWidget);
      final confirmed = tester.widget<TextButton>(button).onPressed!;
      await tester.tap(ok);
      confirmed();
      await tester.pumpAndSettle();
      expect(access(tester).stage, isA<StrongHealth>());
      await pressGym(tester, find.byType(Switch).last);
      final edited = access(tester).session;
      expect(edited.weight, isTrue);
      await swipe(tester, 295, key);
      expect(access(tester).stage, isA<StrongAccount>());
      previous('Continue with Apple');
      confirmed();
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      await swipe(tester, 95, key);
      expect(access(tester).stage, isA<StrongAccount>());
      await pressGym(tester, provider);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(access(tester).session, same(edited));
      await pressGym(tester, provider);
      await pressGym(tester, ok);
      expect(access(tester).stage, isA<StrongHealth>());
      expect(access(tester).session, same(edited));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(access(tester).stage, isA<StrongAccount>());
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(access(tester).stage, isA<StrongWelcome>());
    },
    variant: ios,
  );
}
