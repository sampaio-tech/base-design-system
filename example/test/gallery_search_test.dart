import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart' as app;
import 'package:base_design_system_example/showcase/gallery_directory.dart';
import 'package:base_design_system_example/showcase/gallery_search_widget.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_flow_widget.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_flow_widget.dart';
import 'journey_motion_test.dart' show configurePhone, frame;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> launchSearch(
  WidgetTester tester, {
  bool compact = false,
}) async {
  await configurePhone(tester);
  if (compact) {
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: app.ExampleApplicationWidget(
        showFlows: true,
        initialBrightness: compact ? Brightness.dark : Brightness.light,
        locale: Locale(compact ? 'en' : 'pt'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (!compact) await frame(tester, key, 'after');
  await pressGym(tester, find.byKey(const ValueKey('gallery/search')));
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  testWidgets('all 290 gallery destinations match both localized titles', (
    tester,
  ) async {
    final key = await launchSearch(tester);
    await frame(tester, key, 'groups');
    final groups = tester
        .widget<GallerySearchWidget>(find.byType(GallerySearchWidget))
        .families;
    expect(groups.map((g) => g.screens.length), [
      15,
      15,
      15,
      15,
      24,
      21,
      21,
      24,
      21,
      12,
      10,
      27,
      27,
      18,
      18,
      7,
    ]);
    final all = galleryMatches(groups, '');
    expect(groups.length, 16);
    expect(galleryMatches(groups.take(13).toList(), '').length, 247);
    expect(all.length, 290);
    expect(all.take(283), galleryMatches(groups.take(15).toList(), ''));
    expect(all.skip(283), groups.last.screens);
    expect(all.skip(283).map((item) => item.number), [1, 2, 3, 4, 5, 6, 7]);
    expect(galleryMatches(groups, 'coral porcao').single.number, 6);
    expect(galleryMatches(groups, 'coral daily summary').single.number, 7);
    expect(all.skip(259).take(6).map((item) => item.number), [
      7,
      8,
      9,
      7,
      8,
      9,
    ]);
    expect(
      galleryMatches(groups, 'health standard weekly overview').single.number,
      7,
    );
    expect(galleryMatches(groups, 'saude icones calorias').single.number, 8);
    expect(
      galleryMatches(groups, 'health icons macronutrients').single.number,
      9,
    );
    expect(all.skip(265).take(6).map((item) => item.number), [
      10,
      11,
      12,
      10,
      11,
      12,
    ]);
    expect(
      galleryMatches(groups, 'health standard workout library').single.number,
      10,
    );
    expect(galleryMatches(groups, 'saude icones medalhas').single.number, 11);
    expect(
      galleryMatches(groups, 'health icons weekly challenge').single.number,
      12,
    );
    expect(all.skip(277).take(6).map((item) => item.number), [
      16,
      17,
      18,
      16,
      17,
      18,
    ]);
    expect(galleryMatches(groups, 'health standard energy').single.number, 16);
    expect(galleryMatches(groups, 'saude icones coracao').single.number, 17);
    expect(galleryMatches(groups, 'health icons voice').single.number, 18);
    expect(galleryMatches(groups, 'saude padrao voz').single.number, 18);
    for (final group in groups.skip(13).take(2)) {
      for (final destination in group.screens.take(15)) {
        final original = all
            .take(277)
            .singleWhere(
              (item) =>
                  item.family == group.name &&
                  item.number == destination.number,
            );
        expect(original, destination);
      }
    }
    expect(all.skip(271).take(6).map((item) => item.number), [
      13,
      14,
      15,
      13,
      14,
      15,
    ]);
    expect(
      galleryMatches(groups, 'health standard camera preview').single.number,
      13,
    );
    expect(galleryMatches(groups, 'saude icones analise').single.number, 14);
    expect(galleryMatches(groups, 'health icons text entry').single.number, 15);
    expect(all.take(253), [
      for (final group in groups.take(13)) ...group.screens,
      for (final group in groups.skip(13).take(2)) ...group.screens.take(3),
    ]);
    expect(all.skip(253).take(6).map((item) => item.number), [
      4,
      5,
      6,
      4,
      5,
      6,
    ]);
    expect(
      galleryMatches(groups, 'saude icones revisao da refeicao').single.number,
      6,
    );
    expect(
      galleryMatches(groups, 'health standard manual entry').single.number,
      5,
    );
    expect(
      galleryMatches(groups, 'health icons my favorites').single.number,
      4,
    );
    for (final group in groups.skip(13).take(2)) {
      expect(
        group.screens
            .take(3)
            .map((item) => (item.number, item.english, item.portuguese)),
        [
          (1, 'Home', 'Início'),
          (2, 'Daily intake', 'Consumo diário'),
          (3, 'Quick actions', 'Ações rápidas'),
        ],
      );
    }
    expect(
      galleryMatches(groups, 'health icons daily intake').single.number,
      2,
    );
    expect(
      galleryMatches(groups, 'saude padrao acoes rapidas').single.number,
      3,
    );
    expect(all.map((item) => (item.family, item.number)).toSet().length, 290);
    for (final item in all) {
      for (final label in [item.english, item.portuguese]) {
        expect(label.trim(), isNotEmpty);
        expect(galleryMatches(groups, label.toUpperCase()), contains(item));
      }
    }
    expect(galleryMatches(groups, 'GYM wp resumo do treino').single.number, 18);
    expect(
      galleryMatches(groups, 'ReciMe v2 porc\u0327o\u0303es').single.number,
      23,
    );
    expect(galleryMatches(groups, 'watch ESFORCO').single.number, 4);
    expect(
      galleryMatches(
        groups,
        'ReciMe ORIGINAL groceries by aisle',
      ).single.number,
      27,
    );
  }, variant: ios);
  testWidgets('select the original recipe family and its last grocery entry', (
    tester,
  ) async {
    final key = await launchSearch(tester);
    await pressGym(
      tester,
      find.byKey(const ValueKey('family/ReciMe · Original')),
    );
    await tester.enterText(find.byType(TextField), 'GROCERIES BY AISLE');
    await tester.pumpAndSettle();
    await frame(tester, key, 'result');
    await pressGym(tester, find.text('Compras por setor'));
    final flow = tester.widget<KitchenFlowWidget>(
      find.byType(KitchenFlowWidget),
    );
    expect(flow.edition, isA<KitchenOriginal>());
    expect(flow.initial, isA<GroceryList>());
    await pressGym(tester, find.byTooltip('Fluxos'));
    expect(find.text('Buscar app ou tela'), findsOneWidget);
  }, variant: ios);
  testWidgets(
    'accent-free search opens the exact edition and preserves theme and reset',
    (tester) async {
      await launchSearch(tester);
      await tester.enterText(find.byType(TextField), 'RECiMe v2 porcoes');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      final flow = tester.widget<KitchenFlowWidget>(
        find.byType(KitchenFlowWidget),
      );
      expect(flow.edition, isA<KitchenRevision>());
      expect(flow.initial, isA<ServingSize>());
      await pressGym(tester, find.byTooltip('+'));
      expect(find.text('500 g'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Alternar tema'));
      expect(find.text('500 g'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Reiniciar tela de entrada'));
      expect(find.text('400 g'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'compact keyboard leaves search results reachable with enlarged type',
    (tester) async {
      final key = await launchSearch(tester, compact: true);
      final field = find.byType(TextField);
      await tester.enterText(field, 'nonsense');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(find.textContaining('No screens found'), findsOneWidget);
      await pressGym(tester, find.byIcon(Icons.clear));
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.enterText(field, 'WATCH recuperacao');
      await tester.pumpAndSettle();
      await frame(tester, key, 'compact');
      final target = find.byKey(
        const ValueKey('result/Interval Timer · Watch/5'),
      );
      expect(target.hitTestable(), findsOneWidget);
      await tester.tap(target);
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<IntervalFlowWidget>(find.byType(IntervalFlowWidget))
            .initial,
        isA<WatchRecovery>(),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: ios,
  );
  testWidgets(
    'real Portuguese flows entry opens search and returns from a journey',
    (tester) async {
      await configurePhone(tester);
      await tester.runAsync(app.main);
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Buscar app ou tela'));
      await tester.enterText(find.byType(TextField), 'MacroSecret');
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.byKey(const ValueKey('result/MacroSecret/1')),
      );
      expect(find.text('Começar'), findsOneWidget);
      await pressGym(tester, find.byTooltip('Fluxos'));
      expect(find.text('Buscar app ou tela'), findsOneWidget);
    },
    variant: ios,
    skip:
        !const bool.fromEnvironment('FLOWS') ||
        !const bool.fromEnvironment('PORTUGUESE'),
  );
}
