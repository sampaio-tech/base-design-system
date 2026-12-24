import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/hevy/hevy_flow_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

void main() {
  testWidgets(
    'direct gallery links, theme changes and reset preserve the selected entry',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(const ExampleApplicationWidget(showFlows: true));
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('hevy')),
          matching: find.text('All screens'),
        ),
      );
      for (final (index, stage) in HevyStage.order.indexed) {
        await pressGym(tester, find.byKey(ValueKey('hevy/screen/$index')));
        expect(
          tester.widget<HevyFlowWidget>(find.byType(HevyFlowWidget)).initial,
          stage,
        );
        if (stage is HevyRegistration) {
          await tester.enterText(find.byType(TextField).last, '@sample');
          await pressGym(tester, find.byTooltip('Switch theme'));
          expect(find.text('@sample'), findsOneWidget);
          await pressGym(tester, find.byTooltip('Reset entry screen'));
          expect(find.text('@lucascosta'), findsOneWidget);
        }
        await pressGym(tester, find.byTooltip('Flows'));
      }
    },
  );
  testWidgets(
    'local onboarding validates fields, carries units through health and edits working sets',
    (tester) async {
      configureGym(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(hevyStart: HevyWelcome()),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Continue with Apple'));
      expect(find.textContaining('No account is created'), findsOneWidget);
      await pressGym(tester, find.text('OK'));
      await pressGym(tester, find.text('Continue with email'));
      final email = find.byType(TextField).first;
      await tester.enterText(email, 'bad');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.enterText(email, 'user@example.org');
      await tester.pump();
      await pressGym(tester, find.text('Continue'));
      await pressGym(tester, find.text('lb'));
      await pressGym(tester, find.byType(BackButton));
      expect(find.text('user@example.org'), findsOneWidget);
      await pressGym(tester, find.text('Continue'));
      await pressGym(tester, find.text('Continue'));
      await pressGym(tester, find.byType(Switch).first);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await pressGym(tester, find.byType(Switch).last);
      await pressGym(tester, find.text('Connect'));
      expect(find.text('132'), findsNWidgets(3));
      await pressGym(tester, find.text('132').last);
      await tester.enterText(find.byType(TextFormField), '150');
      await tester.pump();
      await pressGym(
        tester,
        find.descendant(
          of: find.byType(BaseAdaptiveSheetWidget),
          matching: find.byType(FilledButton),
        ),
      );
      await pressGym(tester, find.byType(Checkbox).last);
      await pressGym(tester, find.text('Continue'));
      expect(find.text('150 lb'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('150'), findsOneWidget);
      await pressGym(tester, find.text('Continue'));
      await pressGym(tester, find.text('Start training'));
      await pressGym(tester, find.text('OK'));
      expect(find.text('Following'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('150 lb'), findsOneWidget);
    },
  );
  testWidgets('compact keyboard, enlarged type and password validation', (
    tester,
  ) async {
    configureGym(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final stage in HevyStage.order) {
      await tester.pumpWidget(
        ExampleApplicationWidget(
          key: ValueKey(stage),
          hevyStart: stage,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      if (stage is HevyRegistration) {
        tester.view.viewInsets = const FakeViewPadding(bottom: 210);
        final password = find.byType(TextField).at(1);
        await tester.enterText(password, 'short');
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byType(FilledButton),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        await tester.enterText(password, 'sampleonly');
        await tester.enterText(find.byType(TextField).last, '@ok_user');
        await tester.pumpAndSettle();
        await pressGym(tester, find.text('Continuar'));
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.text('Escolha as unidades'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
