import 'package:base_design_system_example/coral/coral_data.dart';
import 'package:base_design_system_example/coral/coral_flow_widget.dart';
import 'package:base_design_system_example/macros/macros_data.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show prepareHealth;
import 'journey_motion_test.dart' show frame;

CoralSession sessionOf(WidgetTester tester) => tester
    .widget<CoralFlowWidget>(find.byType(CoralFlowWidget, skipOffstage: false))
    .session;

Finder keyOf(String path) => find.byKey(ValueKey('coral/$path'));
Future<void> press(WidgetTester tester, String path) =>
    pressGym(tester, keyOf(path));

Future<void> openLunch(WidgetTester tester) async {
  await press(tester, 'add/1');
  await tester.enterText(keyOf('query'), 'IOGURTE');
  await tester.pumpAndSettle();
  expect(find.text('Frango grelhado'), findsNothing);
  await pressGym(tester, find.text('Iogurte grego'));
  await press(tester, 'enter');
  for (final invalid in ['0', '-1', '1,2,3', '']) {
    await tester.enterText(keyOf('quantity'), invalid);
    await tester.pumpAndSettle();
    expect(tester.widget<CoralActionWidget>(keyOf('primary')).action, isNull);
  }
  await tester.enterText(keyOf('quantity'), '0,5');
  await tester.pumpAndSettle();
  expect(find.text('Adicionar 75 kcal'), findsOneWidget);
  expect(find.text('85 g'), findsOneWidget);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test('Primary labels and secondary links meet the contrast threshold', () {
    for (final dark in [false, true]) {
      final colors = CoralColors(dark);
      expect(
        (colors.primary.computeLuminance() + .05) /
            (CoralColors.onAction.computeLuminance() + .05),
        greaterThan(4.5),
      );
      final text = colors.accent.computeLuminance() + .05;
      expect(dark ? text / .05 : 1.05 / text, greaterThan(4.5));
    }
  });

  test(
    'The recorded meal pairs and the independent cup match the Coral reference',
    () {
      final session = CoralSession.seed();
      expect(session.totals().calories, 1130);
      expect(session.totals().nutrients!.grams, [128, 87, 30]);
      expect(session.totals().shares.map((item) => item.toStringAsFixed(1)), [
        '45.3',
        '30.8',
        '23.9',
      ]);
      expect(session.totals(const Breakfast()).calories, 410);
      expect(session.totals(const Lunch()).calories, 570);
      expect(session.totals(const Lunch()).nutrients!.grams, [58, 53, 14]);
      expect(session.totals(const Snacks()).nutrients!.grams, [18, 15, 2]);
      final yesterday = DateUtils.addDaysToDate(session.day, -1);
      final other = session.update(date: yesterday);
      expect(other.totals().shares, isEmpty);
      final draft = Entry(yesterday, const Lunch(), CoralSession.yogurt, 85);
      expect(session.save(draft), same(session));
      final recorded = other.save(draft);
      expect(recorded.totals().calories, 75);
      expect(recorded.totals().nutrients!.grams, [9, 7.5, 1]);
      final updated = recorded.save(
        Entry(yesterday, const Dinner(), CoralSession.yogurt, 170),
        replacing: draft,
      );
      expect(updated.journal.items(yesterday).length, 1);
      expect(updated.totals(const Dinner()).calories, 150);
      expect(updated.totals(const Lunch()).calories, 0);
      expect(updated.update(date: session.day).totals().calories, 1130);
      final chicken = session.journal.items(session.day, const Lunch()).last;
      final moved = session.move(chicken, const Dinner());
      expect(moved.totals(const Lunch()).nutrients, isNull);
      expect(moved.totals(const Dinner()).nutrients, isNull);
      expect(moved.totals().nutrients!.grams, [128, 87, 30]);
      final removed = session.move(chicken, null);
      expect(removed.totals().calories, 920);
      expect(removed.totals().nutrients, isNull);
      expect(removed.totals().shares, isEmpty);
    },
  );

  test(
    'A lunch-only 570 kcal fixture becomes 645 and removing the entry restores it',
    () {
      final seeded = CoralSession.seed();
      var journal = const Journal.empty();
      for (final entry in seeded.journal.items(seeded.day, const Lunch())) {
        journal = journal.add(entry);
      }
      final sample = seeded.update(entries: journal);
      expect(sample.totals().calories, 570);
      final addition = Entry(
        sample.day,
        const Lunch(),
        CoralSession.yogurt,
        85,
      );
      final updated = sample.save(addition);
      expect(updated.totals().calories, 645);
      expect(updated.totals().nutrients!.grams, [67, 60.5, 15]);
      expect(updated.move(addition, null).totals().calories, 570);
      expect(sample.totals().calories, 570);
    },
  );

  testWidgets(
    'Gallery lunch review never commits on cancel or twice on rapid taps',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.byKey(const ValueKey('gallery/search')));
      await tester.enterText(find.byType(TextField), 'coral diario');
      await tester.pumpAndSettle();
      await pressGym(
        tester,
        find.byKey(const ValueKey('result/MacroSecret Coral/1')),
      );
      final original = sessionOf(tester);
      await openLunch(tester);
      await press(tester, 'close');
      expect(sessionOf(tester).journal, same(original.journal));
      await openLunch(tester);
      await tester.tap(keyOf('primary'));
      await tester.tap(keyOf('primary'));
      await tester.pumpAndSettle();
      final changed = sessionOf(tester);
      expect(changed.journal.entries.length, 6);
      expect(changed.totals(const Lunch()).calories, 645);
      expect(changed.totals().calories, 1205);
      expect(changed.totals().nutrients!.grams, [137, 94.5, 31]);
      expect(changed.journal.items(changed.day, const Lunch()).last.amount, 85);
      await pressGym(tester, find.byTooltip('Alternar tema'));
      await press(tester, 'summary');
      expect(find.text('1.205 kcal'), findsOneWidget);
      expect(find.text('645 kcal'), findsOneWidget);
      await press(tester, 'back');
      await press(tester, 'previous');
      expect(sessionOf(tester).totals().calories, 0);
      expect(find.text('Iogurte grego'), findsNothing);
      await press(tester, 'next');
      await press(tester, 'item/1/2');
      await pressGym(tester, find.text('Remover'));
      expect(sessionOf(tester).totals(const Lunch()).calories, 570);
      expect(sessionOf(tester).totals().calories, 1130);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'Preferences and objective survive back, theme and opening the diary',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await press(tester, 'screen/1');
      await press(tester, 'primary');
      await press(tester, 'goal/2');
      await press(tester, 'primary');
      await press(tester, 'metric/1');
      await press(tester, 'metric/2');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      await press(tester, 'back');
      expect(sessionOf(tester).objective, CoralObjective.options.last);
      await press(tester, 'primary');
      await press(tester, 'primary');
      expect(sessionOf(tester).visible, {
        CoralMetric.calories,
        CoralMetric.water,
      });
      expect(find.text('Água · Sem registros'), findsOneWidget);
      expect(find.text('128 g'), findsNothing);
      expect(sessionOf(tester).totals().nutrients!.grams, [128, 87, 30]);
      await press(tester, 'tab/4');
      await pressGym(tester, find.text('Pular'));
      expect(sessionOf(tester).objective, isNull);
      await press(tester, 'primary');
      expect(find.byType(CoralDiaryWidget), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'Serving units, bookmarks and replacement stay local to this session',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          coralStart: CoralDiary(),
          locale: Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      await press(tester, 'item/2/0');
      await pressGym(tester, find.text('Editar'));
      await press(tester, 'bookmark');
      await press(tester, 'measure');
      await pressGym(tester, find.text('Gramas'));
      await press(tester, 'enter');
      await tester.enterText(keyOf('quantity'), '85');
      await tester.pumpAndSettle();
      expect(find.text('Salvar 75 kcal'), findsOneWidget);
      await press(tester, 'primary');
      expect(sessionOf(tester).totals().calories, 1055);
      expect(sessionOf(tester).journal.entries.length, 5);
      await press(tester, 'tab/3');
      expect(find.text('Iogurte grego'), findsOneWidget);
      expect(find.text('Café com leite'), findsNothing);
      await press(tester, 'back');
      await press(tester, 'item/2/0');
      await pressGym(tester, find.text('Mover para'));
      await pressGym(tester, find.text('Jantar').last);
      expect(sessionOf(tester).totals(const Dinner()).calories, 75);
      expect(sessionOf(tester).totals().calories, 1055);
    },
    variant: ios,
  );

  testWidgets(
    'Held food can be cancelled or moved via an actual pointer drop',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(390, 1200);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          coralStart: CoralDiary(),
          locale: Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      final chicken = keyOf('item/1/1');
      final dinner = find.text('Jantar');
      await tester.ensureVisible(dinner);
      await tester.pumpAndSettle();
      expect(chicken.hitTestable(), findsOneWidget);
      expect(dinner.hitTestable(), findsOneWidget);
      final original = sessionOf(tester);
      final start = tester.getCenter(chicken);
      final destination = tester.getCenter(dinner);
      final cancelled = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 650));
      await cancelled.moveTo(destination);
      await tester.pump(const Duration(milliseconds: 150));
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(sessionOf(tester).journal, same(original.journal));
      final moved = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 650));
      await moved.moveTo(destination);
      await tester.pump(const Duration(milliseconds: 150));
      await moved.up();
      await tester.pumpAndSettle();
      final result = sessionOf(tester);
      expect(result.totals(const Lunch()).calories, 360);
      expect(result.totals(const Dinner()).calories, 210);
      expect(result.totals().calories, 1130);
      expect(result.totals().nutrients!.grams, [128, 87, 30]);
      expect(result.totals(const Lunch()).nutrients, isNull);
      expect(result.totals(const Dinner()).nutrients, isNull);
      expect(result.journal.items(result.day, const Dinner()).length, 1);
      expect(
        result.journal.items(result.day, const Dinner()).single.food,
        same(CoralSession.chicken),
      );
      expect(find.text('Macros incompletos'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );

  for (final dark in [false, true]) {
    testWidgets('All seven Coral stages in ${dark ? "dark" : "light"} mode', (
      tester,
    ) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      for (final (index, stage) in CoralStage.order.indexed) {
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: ExampleApplicationWidget(
              coralStart: stage,
              initialBrightness: dark ? Brightness.dark : Brightness.light,
              locale: const Locale('pt'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(switch (stage) {
            CoralDiary() || CoralSummary() => CoralDiaryWidget,
            CoralWelcome() => CoralWelcomeWidget,
            CoralGoal() => CoralGoalWidget,
            CoralPreferences() => CoralPreferencesWidget,
            CoralSearch() => CoralSearchWidget,
            CoralPortion() => CoralPortionWidget,
          }),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await frame(
          tester,
          boundary,
          'coral-${dark ? "dark" : "light"}-$index',
        );
      }
    }, variant: ios);
  }

  testWidgets(
    'Compact pages allow large text and reduced motion above keyboard',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      for (final stage in CoralStage.order) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: ValueKey(stage),
            coralStart: stage,
            locale: const Locale('pt'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          key: ValueKey('keyboard'),
          coralStart: CoralPortion(),
          locale: Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      await press(tester, 'enter');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 47);
      await tester.enterText(keyOf('quantity'), '0,5');
      await tester.pumpAndSettle();
      expect(tester.getRect(keyOf('primary')).bottom, lessThanOrEqualTo(358));
      expect(keyOf('primary').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: ios,
  );
}
