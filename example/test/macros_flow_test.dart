import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart' as app;
import 'package:base_design_system_example/macros/macros_data.dart';
import 'package:base_design_system_example/macros/macros_flow_widget.dart';
import 'journey_motion_test.dart' show configurePhone;
import 'gym_flow_test.dart' show pressGym;

Finder keyed(String value) => find.byKey(ValueKey(value));
Future<void> hit(WidgetTester tester, Finder finder) =>
    pressGym(tester, finder);
Future<void> direct(WidgetTester tester, MacrosStage stage) async {
  await configurePhone(tester);
  await tester.pumpWidget(
    app.ExampleApplicationWidget(
      macrosStart: stage,
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> typeIn(WidgetTester tester, Finder finder, String value) async {
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> dragEntry(
  WidgetTester tester,
  Meal target, {
  bool cancel = false,
}) async {
  final start = tester.getCenter(find.byType(EntryWidget));
  final end = tester.getCenter(find.byKey(ValueKey(target)));
  final gesture = await tester.startGesture(start);
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(end);
  await tester.pump(const Duration(milliseconds: 200));
  if (cancel) {
    await gesture.cancel();
  } else {
    await gesture.up();
  }
  await tester.pumpAndSettle();
}

void verify(WidgetTester tester, Meal? meal) {
  final diary = tester.widget<DiaryWidget>(find.byType(DiaryWidget));
  final journal = diary.journal;
  expect(journal.items(diary.day).length, meal == null ? 0 : 1);
  expect(journal.total(diary.day).calories, meal == null ? 0 : 6);
  for (final item in Meal.all) {
    final total = journal.total(diary.day, item);
    expect(total.calories, item == meal ? 6 : 0);
    expect(total.grams, item == meal ? [1, .4, 0] : [0, 0, 0]);
  }
  expect(
    tester.widget<LabelWidget>(keyed('daily-energy')).text,
    meal == null ? '0' : '6',
  );
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test(
    'Uneven calorie allocation is conserved and invalid percentages rejected',
    () {
      const targets = Targets.defaults();
      expect(targets.portions, [526, 526, 525, 525]);
      expect(targets.grams, [263, 105, 70]);
      expect(() => targets.update(split: [10, 30, 10]), throwsArgumentError);
      expect(
        () => targets.update(distribution: [-1, 101, 0, 0]),
        throwsArgumentError,
      );
    },
  );
  testWidgets(
    'Open Macros from the real gallery, log, move, cancel, revisit, change theme and remove',
    (tester) async {
      await configurePhone(tester);
      if (const bool.fromEnvironment('FLOWS') &&
          const bool.fromEnvironment('PORTUGUESE')) {
        await tester.runAsync(app.main);
      } else {
        await tester.pumpWidget(
          const app.ExampleApplicationWidget(
            showFlows: true,
            locale: Locale('pt'),
          ),
        );
      }
      await tester.pumpAndSettle();
      await hit(tester, keyed('gallery/search'));
      await typeIn(tester, find.byType(TextField), 'macros diario alimentar');
      await hit(tester, keyed('result/Macros/1'));
      verify(tester, null);
      await hit(tester, keyed('add-Breakfast'));
      await typeIn(tester, find.byType(TextField), 'cafe');
      expect(find.byType(ResultWidget), findsNWidgets(6));
      await hit(tester, find.text('Café coado'));
      expect(tester.testTextInput.isVisible, isTrue);
      await typeIn(tester, keyed('portion-amount'), '300');
      expect(find.text('6 kcal'), findsOneWidget);
      await hit(tester, keyed('commit-entry'));
      verify(tester, const Breakfast());
      await dragEntry(tester, const Lunch());
      verify(tester, const Lunch());
      await dragEntry(tester, const Breakfast(), cancel: true);
      verify(tester, const Lunch());
      await hit(tester, find.bySemanticsLabel('Próximo dia'));
      verify(tester, null);
      await hit(tester, find.bySemanticsLabel('Dia anterior'));
      verify(tester, const Lunch());
      await hit(tester, find.bySemanticsLabel('Menu do dia'));
      await hit(
        tester,
        find.descendant(
          of: find.byType(SheetTitleWidget),
          matching: find.byType(ControlWidget),
        ),
      );
      await hit(tester, find.byTooltip('Alternar tema'));
      verify(tester, const Lunch());
      await hit(tester, find.byType(EntryWidget));
      await hit(tester, find.text('Mover para Café da manhã'));
      verify(tester, const Breakfast());
      await hit(tester, find.byType(EntryWidget));
      await hit(tester, find.text('Remover'));
      verify(tester, null);
      await hit(tester, find.byTooltip('Fluxos'));
      expect(keyed('gallery/search'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets('Calendar moves across the year and returns to the sample day', (
    tester,
  ) async {
    await direct(tester, const Calendar());
    await hit(tester, find.bySemanticsLabel('Próximo mês'));
    expect(find.text('Janeiro de 2027'), findsOneWidget);
    await hit(tester, find.text('3'));
    expect(
      tester.widget<DiaryWidget>(find.byType(DiaryWidget)).day,
      DateTime(2027, 1, 3),
    );
    await hit(tester, find.text('3 de jan.'));
    await hit(tester, find.bySemanticsLabel('Mês anterior'));
    await hit(tester, find.text('Hoje').last);
    expect(
      tester.widget<DiaryWidget>(find.byType(DiaryWidget)).day,
      DateTime(2026, 12, 24),
    );
  }, variant: ios);
  testWidgets(
    'Edit goals and scroll to meal distribution with fixed header and footer',
    (tester) async {
      await direct(tester, const DailyGoals());
      final header = tester.getRect(keyed('goal-title'));
      final footer = tester.getRect(find.byType(DockWidget));
      await hit(tester, find.text('Meta de calorias'));
      await typeIn(tester, find.byType(TextField), '0');
      expect(
        tester.widget<ActionWidget>(find.byType(ActionWidget).last).action,
        isNull,
      );
      await typeIn(tester, find.byType(TextField), '2400');
      await hit(tester, find.text('Salvar'));
      expect(find.text('2.400 kcal'), findsWidgets);
      await hit(tester, find.text('Editar macronutrientes'));
      await typeIn(tester, find.byType(TextField).first, '40');
      expect(
        tester.widget<ActionWidget>(find.byType(ActionWidget).last).action,
        isNull,
      );
      await typeIn(tester, find.byType(TextField).at(1), '30');
      await hit(tester, find.text('Salvar'));
      expect(find.text('40%'), findsOneWidget);
      await tester.drag(find.text('Tipo de dieta'), const Offset(0, -550));
      await tester.pumpAndSettle();
      expect(tester.getRect(keyed('goal-title')), header);
      expect(tester.getRect(find.byType(DockWidget)), footer);
      expect(keyed('distribution').hitTestable(), findsOneWidget);
      await hit(tester, keyed('distribution'));
      await typeIn(tester, find.byType(TextField).first, '10');
      await typeIn(tester, find.byType(TextField).last, '40');
      await hit(tester, find.text('Salvar'));
      expect(find.text('240 kcal'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'Rice amount uses decimal input and keeps submit above the keyboard',
    (tester) async {
      await direct(tester, const Portion());
      tester.view.viewInsets = const FakeViewPadding(bottom: 295);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      final field = keyed('portion-amount');
      expect(
        tester.widget<TextField>(field).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      expect(find.text('217 kcal'), findsOneWidget);
      expect(tester.getBottomLeft(keyed('commit-entry')).dy, lessThan(579));
      await typeIn(tester, field, '-2');
      expect(tester.widget<ActionWidget>(keyed('commit-entry')).action, isNull);
      await typeIn(tester, field, '90,0');
      expect(find.text('108 kcal'), findsOneWidget);
      expect(find.text('Editar').hitTestable(), findsOneWidget);
      await hit(tester, find.text('Editar'));
      await typeIn(
        tester,
        find
            .descendant(
              of: find.byType(FieldsWidget),
              matching: find.byType(TextField),
            )
            .at(1),
        '555',
      );
      await hit(
        tester,
        find.descendant(
          of: find.byType(SheetTitleWidget),
          matching: find.byType(ControlWidget),
        ),
      );
      expect(find.text('108 kcal'), findsOneWidget);
      await hit(tester, keyed('commit-entry'));
      final entry = tester
          .widget<DiaryWidget>(find.byType(DiaryWidget))
          .journal
          .entries
          .single;
      expect(entry.amount, 90);
      expect(entry.meal, const Breakfast());
      expect(entry.day, DateTime(2026, 12, 24));
      expect(entry.value.grams, [19.3, 1.6, 2.75]);
      expect(entry.value.calories, closeTo(108.35, 0.0001));
    },
    variant: ios,
  );
  testWidgets(
    'Dismiss the add sheet, clear a search and quick add a local entry',
    (tester) async {
      await direct(tester, const AddOptions());
      await tester.dragFrom(const Offset(201, 520), const Offset(0, 310));
      await tester.pumpAndSettle();
      expect(find.byType(OptionsWidget), findsNothing);
      await typeIn(tester, find.byType(TextField), 'arroz');
      expect(find.byType(ResultWidget), findsOneWidget);
      await hit(
        tester,
        find.byWidgetPredicate((w) => w is ControlWidget && w.diameter == 21),
      );
      expect(find.byType(ResultWidget), findsNothing);
      await hit(tester, keyed('food-options'));
      await hit(tester, find.text('Adição rápida'));
      final fields = find.descendant(
        of: find.byType(FieldsWidget),
        matching: find.byType(TextField),
      );
      await typeIn(tester, fields.at(1), '120');
      await typeIn(tester, fields.at(2), '30');
      await hit(tester, find.text('Salvar'));
      expect(
        tester
            .widget<DiaryWidget>(find.byType(DiaryWidget))
            .journal
            .entries
            .single
            .value
            .carbohydrate,
        30,
      );
    },
    variant: ios,
  );
  testWidgets(
    'Independent label calories, locked actions and the profile sample',
    (tester) async {
      await direct(tester, const LoggedDay());
      final diary = tester.widget<DiaryWidget>(find.byType(DiaryWidget));
      expect(diary.journal.total(diary.day).calories, 265);
      expect(diary.journal.total(diary.day).grams, [57.7, 3.5, 1]);
      await hit(tester, find.text('Perfil'));
      await hit(tester, find.text('Meta de água'));
      await typeIn(tester, find.byType(TextField), '3000');
      await hit(tester, find.text('Salvar'));
      expect(find.text('3.000 ml'), findsOneWidget);
      await hit(tester, find.text('Gordura corporal'));
      expect(find.textContaining('Não há compras'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'Compact layout supports large text and reduced motion across ten states',
    (tester) async {
      await configurePhone(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      for (final stage in MacrosStage.order) {
        tester.view.viewInsets = FakeViewPadding(
          bottom: stage is Portion ? 210 : 0,
        );
        await tester.pumpWidget(
          app.ExampleApplicationWidget(
            key: ValueKey(stage),
            macrosStart: stage,
            locale: const Locale('pt'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: stage.english);
        if (stage is Portion) {
          expect(keyed('commit-entry').hitTestable(), findsOneWidget);
        }
      }
    },
    variant: ios,
  );
  testWidgets(
    'Create a recipe for lunch on another day and reuse without duplicating the recipe',
    (tester) async {
      await direct(tester, const Diary());
      await hit(tester, find.bySemanticsLabel('Próximo dia'));
      await hit(tester, keyed('add-Lunch'));
      await hit(tester, keyed('food-options'));
      await hit(tester, find.text('Criar uma receita'));
      final fields = find.descendant(
        of: find.byType(FieldsWidget),
        matching: find.byType(TextField),
      );
      await typeIn(tester, fields.first, 'Prato de teste');
      await typeIn(tester, fields.at(1), '180');
      await typeIn(tester, fields.at(2), '45');
      await hit(tester, find.text('Salvar'));
      await typeIn(tester, keyed('portion-amount'), '1,5');
      await hit(tester, keyed('commit-entry'));
      final diary = tester.widget<DiaryWidget>(find.byType(DiaryWidget));
      expect(diary.day, DateTime(2026, 12, 25));
      expect(diary.journal.total(diary.day, const Lunch()).calories, 270);
      expect(diary.journal.total(diary.today).calories, 0);
      await hit(tester, keyed('add-Dinner'));
      await hit(tester, find.text('Minhas receitas'));
      await hit(tester, find.text('Prato de teste'));
      await hit(tester, keyed('commit-entry'));
      await hit(tester, keyed('add-Breakfast'));
      await hit(tester, find.text('Minhas receitas'));
      expect(find.byType(ResultWidget), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'Gallery supports every Macros destination by its English label and reset',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        const app.ExampleApplicationWidget(
          showFlows: true,
          locale: Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      for (final (index, stage) in MacrosStage.order.indexed) {
        await hit(tester, keyed('gallery/search'));
        await typeIn(tester, find.byType(TextField), 'Macros ${stage.english}');
        await hit(tester, keyed('result/Macros/${index + 1}'));
        expect(
          tester
              .widget<MacrosFlowWidget>(
                find.byType(MacrosFlowWidget, skipOffstage: false),
              )
              .initial,
          stage,
        );
        if (find.byType(SheetTitleWidget).evaluate().isNotEmpty) {
          await hit(
            tester,
            find.descendant(
              of: find.byType(SheetTitleWidget),
              matching: find.byType(ControlWidget),
            ),
          );
        }
        if (stage is LoggedDay) {
          await hit(tester, find.bySemanticsLabel('Next day'));
          await hit(tester, find.byIcon(Icons.refresh));
          expect(find.byType(EntryWidget), findsNWidgets(2));
        }
        await hit(tester, find.byIcon(Icons.grid_view));
      }
    },
    variant: ios,
  );
}
