import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

void main() {
  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'Hevy $language $brightness validates format without claiming availability',
        (tester) async {
          await configurePhone(tester);
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          final portuguese = language == 'pt';
          final notice = find.text(
            portuguese
                ? 'Formato válido. Disponibilidade não verificada.'
                : 'Valid format. Availability not checked.',
          );
          final unsupported = find.text(
            portuguese ? 'Nome de usuário disponível.' : 'Username available.',
          );
          final error = find.text(
            portuguese
                ? 'Use de 3 a 20 letras, números ou sublinhados.'
                : 'Use 3 to 20 letters, numbers or underscores.',
          );
          final username = find.byType(TextField).last;
          final action = find.byType(FilledButton);
          final units = find.text(
            portuguese ? 'Escolha as unidades' : 'Choose your units',
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              hevyStart: const HevyRegistration(),
              locale: Locale(language),
              initialBrightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          expect(notice, findsOneWidget);
          expect(unsupported, findsNothing);
          await tester.ensureVisible(username);
          await tester.pumpAndSettle();
          await tester.tap(username);
          tester.view.viewInsets = const FakeViewPadding(bottom: 180);
          await tester.pumpAndSettle();
          for (final input in [
            '',
            '@ab',
            'bad.name',
            '123456789012345678901',
          ]) {
            await tester.enterText(username, input);
            await tester.pumpAndSettle();
            expect(notice, findsNothing);
            expect(error, findsOneWidget);
            expect(tester.widget<FilledButton>(action).onPressed, isNull);
          }
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(units, findsNothing);
          for (final input in ['a_1', '@12345678901234567890']) {
            await tester.enterText(username, input);
            await tester.pumpAndSettle();
            expect(error, findsNothing);
            expect(unsupported, findsNothing);
            expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
            await tester.ensureVisible(notice);
            await tester.pumpAndSettle();
            final status = tester.getSemantics(notice);
            expect(status.flagsCollection.isLiveRegion, isTrue);
            expect(
              status.label,
              contains(portuguese ? 'não verificada' : 'not checked'),
            );
            expect(
              tester.getBottomLeft(notice).dy,
              lessThanOrEqualTo(tester.getTopLeft(action).dy),
            );
          }
          await tester.showKeyboard(username);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(units, findsOneWidget);
          await pressGym(tester, find.byType(BackButton));
          expect(
            tester.widget<TextField>(username).controller!.text,
            '@12345678901234567890',
          );
          expect(notice, findsOneWidget);
          expect(unsupported, findsNothing);
          await pressGym(tester, action);
          expect(units, findsOneWidget);
        },
      );
    }
  }
}
