import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:base_design_system_example/interval/interval_setup_widget.dart';
import 'package:base_design_system_example/interval/watch_preview_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final health = portuguese ? 'Saúde' : 'Health';
    final workouts = portuguese ? 'Treinos' : 'Workouts';
    final settings = portuguese ? 'Ajustes' : 'Settings';
    final explanation = portuguese
        ? 'Sem acesso ao dispositivo, sincronização ou compras.'
        : 'No device access, syncing or purchases.';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Connection previews keep local settings $language $brightness $scale',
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
                intervalStart: const TimerHome(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            await pressGym(tester, find.text(settings));

            void verifySettings(Set<int> expected) {
              final page = tester.widget<IntervalSetupWidget>(
                find.byType(IntervalSetupWidget),
              );
              expect(page.stage, isA<TimerSettings>());
              expect(page.switches, expected);
              expect(page.sound, 0);
              expect(
                find.text(portuguese ? 'Conexões · demo' : 'Demo connections'),
                findsOneWidget,
              );
              for (final (label, status) in [
                (health, portuguese ? 'Sem acesso' : 'No access'),
                ('Apple Watch', portuguese ? 'Prévia' : 'Preview'),
                ('Playlist', portuguese ? 'Exemplo' : 'Sample'),
              ]) {
                final row = find.widgetWithText(IntervalRowWidget, label);
                expect(
                  find.descendant(of: row, matching: find.text(status)),
                  findsOneWidget,
                );
                expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
              }
              expect(
                find.text(portuguese ? 'Conectado' : 'Connected'),
                findsNothing,
              );
              expect(find.text(portuguese ? 'Ativo' : 'Active'), findsNothing);
            }

            verifySettings({0, 1, 4});
            await pressGym(
              tester,
              find.text(portuguese ? 'Pausar no descanso' : 'Rest pause'),
            );
            await pressGym(tester, find.text(health));
            expect(find.byType(AlertDialog), findsOneWidget);
            expect(find.textContaining(explanation), findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(find.byType(AlertDialog), findsNothing);
            verifySettings({0, 1, 3, 4});

            for (final name in [health, 'Playlist']) {
              await pressGym(tester, find.text(name));
              expect(find.textContaining(explanation), findsOneWidget);
              final focus = Focus.of(tester.element(find.text('OK')));
              focus.requestFocus();
              await tester.pumpAndSettle();
              expect(focus.hasFocus, isTrue);
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
              await tester.pumpAndSettle();
              expect(find.byType(AlertDialog), findsNothing);
              verifySettings({0, 1, 3, 4});
            }

            for (final systemBack in [false, true]) {
              await pressGym(tester, find.text('Apple Watch'));
              expect(
                tester
                    .widget<WatchPreviewWidget>(find.byType(WatchPreviewWidget))
                    .stage,
                isA<WatchRoutines>(),
              );
              if (systemBack) {
                await tester.binding.handlePopRoute();
                await tester.pumpAndSettle();
              } else {
                await pressGym(
                  tester,
                  find.widgetWithText(TextButton, workouts),
                );
              }
              verifySettings({0, 1, 3, 4});
            }
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(find.text('Tabata'), findsOneWidget);
            await pressGym(tester, find.text(settings));
            verifySettings({0, 1, 3, 4});
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }
}
