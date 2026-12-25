import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/menu_routine_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'camera_trial_test.dart' show openTrialExample;
import 'journey_index_test.dart' show activate;
import 'menu_setup_test.dart' show launchMenu;

Future<void> openMenuOffer(WidgetTester tester) async {
  await activate(tester, find.text('Abrir meu plano'));
  await activate(tester, find.text('Ver benefícios Premium'));
  await activate(tester, find.byType(FilledButton));
}

Future<void> tapTwice(WidgetTester tester, Finder target) async {
  final point = tester.getCenter(target);
  await tester.tapAt(point);
  await tester.tapAt(point);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final count in [3, 4, 6]) {
    testWidgets('Closing Premium preserves $count confirmed meals', (
      tester,
    ) async {
      await launchMenu(tester, const Profile(9));
      await activate(tester, find.text('$count'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.text('Agora não'));
      await openMenuOffer(tester);
      await tapTwice(tester, find.text('Ver exemplo de 7 dias'));
      expect(
        find.text('Seu plano local tem $count refeições por dia.'),
        findsOneWidget,
      );
      expect(find.textContaining('Exemplo de cardápio'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PlansWidget), findsOneWidget);
      await activate(tester, find.text('Mensal'));
      await activate(tester, find.byIcon(Icons.close));
      expect(find.byType(RoutineMealWidget), findsNWidgets(count));
      expect(find.text('Lembretes adiados. Nada agendado.'), findsOneWidget);
      await openMenuOffer(tester);
      expect(find.text('Ver exemplo mensal'), findsOneWidget);
      expect(
        tester.widget<PlansWidget>(find.byType(PlansWidget)).plan,
        isA<Monthly>(),
      );
    });
  }

  testWidgets('A revised count replaces the earlier menu snapshot', (
    tester,
  ) async {
    await launchMenu(tester, const Profile(9));
    for (final count in [3, 5]) {
      await activate(tester, find.text('$count'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.text('Agora não'));
      await openMenuOffer(tester);
      await activate(tester, find.text('Ver exemplo de 7 dias'));
      expect(
        find.text('Seu plano local tem $count refeições por dia.'),
        findsOneWidget,
      );
      await activate(tester, find.byIcon(Icons.close));
      for (var step = 0; step < 3; step++) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Monthly is local and reversible with no annual timeline', (
    tester,
  ) async {
    await openTrialExample(
      tester,
      concept: const Menu(),
      step: const Comparison(),
    );
    expect(find.text(r'R$ 119.40'), findsOneWidget);
    expect(find.text(r'R$ 9.95 per month'), findsOneWidget);
    expect(find.text(r'R$ 19.90'), findsOneWidget);
    expect(find.textContaining('automatically renews'), findsNothing);
    await activate(tester, find.text('Monthly'));
    expect(
      tester.getSemantics(find.text('Monthly')),
      isSemantics(isSelected: true),
    );
    expect(find.text('Monthly, no trial'), findsOneWidget);
    await tapTwice(tester, find.text('View monthly example'));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.textContaining(r'Monthly example at R$ 19.90. No trial'),
      findsOneWidget,
    );
    await activate(tester, find.text('OK'));
    expect(find.byType(TimelineWidget), findsNothing);
    expect(find.text('View monthly example'), findsOneWidget);
    await activate(tester, find.text('Annual'));
    await activate(tester, find.text('View 7-day example'));
    expect(find.text('Sample menu with 4 meals per day.'), findsOneWidget);
    expect(find.text(r'R$ 0.00'), findsOneWidget);
    expect(find.text(r'R$ 119.40 per year'), findsOneWidget);
    expect(
      find.textContaining('Your annual subscription starts'),
      findsNothing,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('View 7-day example'), findsOneWidget);
    for (final (label, fragment) in [
      ('Restore purchases', 'cannot access your store account'),
      ('Terms', 'No subscription is created'),
      ('Privacy', 'No data is sent'),
    ]) {
      await activate(tester, find.text(label));
      expect(find.textContaining(fragment), findsOneWidget);
      await activate(tester, find.text('OK'));
    }
    expect(find.text('View 7-day example'), findsOneWidget);
  });

  testWidgets(
    'Keyboard and pull dismissal restore focus without a second notice',
    (tester) async {
      await openTrialExample(tester, concept: const Menu());
      final action = find.text('About this demo');
      final focus = Focus.of(tester.element(action));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(JourneyNoticeWidget), findsOneWidget);
      await activate(tester, find.text('OK'));
      expect(focus.hasFocus, isTrue);
      await tapTwice(tester, action);
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(sheet, findsOneWidget);
      final pull = await tester.startGesture(
        tester.getTopLeft(sheet) + const Offset(190, 8),
      );
      await pull.moveBy(const Offset(0, 20));
      await tester.pump();
      await pull.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 350));
      await pull.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await pull.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(190, 8),
        const Offset(0, 370),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(find.byType(TimelineWidget), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final language in ['pt', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact menu offer in $language and $brightness', (
        tester,
      ) async {
        await openTrialExample(
          tester,
          concept: const Menu(),
          step: const Comparison(),
          language: language,
          brightness: brightness,
          compact: true,
        );
        final portuguese = language == 'pt';
        final monthly = find.text(portuguese ? 'Mensal' : 'Monthly');
        await activate(tester, monthly);
        await activate(
          tester,
          find.text(portuguese ? 'Ver exemplo mensal' : 'View monthly example'),
        );
        await activate(tester, find.text('OK'));
        await activate(tester, find.text(portuguese ? 'Anual' : 'Annual'));
        await activate(
          tester,
          find.text(
            portuguese ? 'Ver exemplo de 7 dias' : 'View 7-day example',
          ),
        );
        final action = find.text(
          portuguese ? 'Sobre a demonstração' : 'About this demo',
        );
        final header = find.text('Alimente-se Premium');
        final top = tester.getRect(header);
        final bottom = tester.getRect(action);
        expect(action.hitTestable(), findsOneWidget);
        for (final label in [
          portuguese
              ? 'Exemplo de cardápio com 4 refeições por dia.'
              : 'Sample menu with 4 meals per day.',
          portuguese
              ? 'Fim da demonstração. Nenhuma assinatura é iniciada.'
              : 'The demo ends. No subscription starts.',
          portuguese ? r'R$ 119,40 por ano' : r'R$ 119.40 per year',
        ]) {
          final line = find.text(label);
          await Scrollable.ensureVisible(tester.element(line), alignment: .5);
          await tester.pumpAndSettle();
          expect(line.hitTestable(), findsOneWidget);
          final paragraph = tester.renderObject<RenderParagraph>(line);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(tester.getRect(header), top);
          expect(tester.getRect(action), bottom);
        }
        await activate(tester, action);
        expect(
          find.textContaining(
            portuguese ? 'Nenhum teste foi ativado' : 'No trial, subscription',
          ),
          findsOneWidget,
        );
        await activate(tester, find.text('OK'));
        expect(find.byType(TimelineWidget), findsOneWidget);
      });
    }
  }
}
