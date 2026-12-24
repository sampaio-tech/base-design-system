import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:base_design_system_example/server_life/server_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Card entry, review and single save in ${brightness.name}', (
      tester,
    ) async {
      configureGym(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(
          initialBrightness: brightness,
          serverStart: const ServerTips(),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(r'R$ 170,00'), findsOneWidget);
      await pressGym(tester, find.text('Dinheiro'));
      expect(
        tester.getSemantics(find.text('Dinheiro')),
        isSemantics(isSelected: true, isChecked: true, hasTapAction: true),
      );
      await pressGym(tester, find.text('Cartão'));
      for (final key in ['1', '2', '5', ',', '7', '5']) {
        await pressGym(tester, find.text(key));
      }
      expect(find.text(r'R$ 175,75'), findsOneWidget);
      await pressGym(tester, find.text('Revisar turno'));
      expect(find.text(r'R$ 265,75'), findsOneWidget);
      expect(find.text(r'R$ 185,75 − R$ 10,00 = R$ 175,75'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Salvar turno');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      final save = tester.widget<FilledButton>(button);
      final style = save.style!.textStyle!.resolve({})!;
      expect(style.fontWeight, FontWeight.w800);
      expect(style.fontSize, 18);
      expect(style.fontFamily, 'RecipeAction');
      await tester.tap(button);
      save.onPressed!();
      await tester.pumpAndSettle();
      expect(find.text(r'R$ 2.405,75'), findsOneWidget);
      expect(find.text('Bistrô Central'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Compact forecast keeps registered income distinct in ${brightness.name}',
      (tester) async {
        configureGym(tester);
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.25;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          ExampleApplicationWidget(
            initialBrightness: brightness,
            serverStart: const ServerForecast(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Illustrative estimate'), findsOneWidget);
        expect(find.text(r'R$ 5,040'), findsOneWidget);
        expect(find.text(r'R$ 2,400'), findsOneWidget);
        expect(find.text(r'R$ 2,640'), findsOneWidget);
        expect(find.text(r'10 logged shifts · average R$ 240'), findsOneWidget);
        final header = find.byType(BaseActionBarWidget);
        final dock = find.text('Totals');
        final top = tester.getRect(header);
        final bottom = tester.getRect(dock);
        final action = find.text('Simulate extra shifts');
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(tester.getRect(header), top);
        expect(tester.getRect(dock), bottom);
        expect(tester.getRect(action).bottom, lessThan(bottom.top));
        await pressGym(tester, action);
        expect(find.textContaining('Illustrative estimate ·'), findsOneWidget);
        expect(find.text(r'10 logged shifts · average R$ 240'), findsOneWidget);
        expect(find.text('Based on the past 90 days'), findsNothing);
        expect(
          const PortugueseServerCopy().illustrative,
          'Estimativa ilustrativa',
        );
        expect(
          const PortugueseServerCopy().sampleBasis(10, 24000),
          r'10 turnos registrados · média de R$ 240',
        );
        expect(find.text(r'R$ 5,520'), findsOneWidget);
        await pressGym(tester, find.text('+'));
        expect(find.text(r'R$ 5,760'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Closing a compact review discards a new shift without adding wages',
    (tester) async {
      configureGym(tester);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        const ExampleApplicationWidget(serverStart: ServerCalendar()),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Log shift'));
      await pressGym(tester, find.text('Add tips'));
      final footer = tester.getRect(find.text('Review shift'));
      await pressGym(tester, find.text('8'));
      await pressGym(tester, find.text('0'));
      expect(tester.getRect(find.text('Review shift')), footer);
      await pressGym(tester, find.text('Review shift'));
      expect(find.text(r'R$ 170.00'), findsOneWidget);
      await pressGym(tester, find.byType(CloseButton));
      expect(find.text(r'R$ 2,400'), findsOneWidget);
      expect(find.text('Bistrô Central'), findsOneWidget);
    },
  );
}
