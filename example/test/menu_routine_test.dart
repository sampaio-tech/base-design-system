import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/menu_routine.dart';
import 'package:base_design_system_example/journey/menu_routine_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;
import 'menu_setup_test.dart' show launchMenu;

Finder get editor => find.byType(RoutineEditorWidget);
Finder get preview => find.byType(RoutinePreviewWidget);
Finder get fields =>
    find.descendant(of: editor, matching: find.byType(TextField));
Finder get save =>
    find.descendant(of: editor, matching: find.byType(FilledButton));

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> enterMeal(WidgetTester tester, String time, String food) async {
  await tester.enterText(fields.first, time);
  await tester.enterText(fields.last, food);
  await tester.pumpAndSettle();
}

void main() {
  test('Meals retain identity across sorting, ties and count changes', () {
    const original = LocalMealRoutine.example();
    final changed = original.update(
      count: 6,
      meal: const ScheduledMeal(1, 1200, 'Lunch'),
    );
    expect(changed.ordered.map((meal) => meal.id), [0, 2, 1, 3, 4, 5]);
    expect(changed.update(count: 3).ordered.last.food, 'Lunch');
    expect(original.ordered[1].time, '12h30');
    expect(original.count, 4);
    expect(RoutineMeal.parse('00:00'), 0);
    expect(RoutineMeal.parse('23:59'), 1439);
    expect(RoutineMeal.parse('24:00'), isNull);
    expect(RoutineMeal.parse('12:60'), isNull);
  });

  for (final count in [3, 4, 6]) {
    testWidgets('$count meals and the chosen interval reach the plan', (
      tester,
    ) async {
      await launchMenu(tester, const Profile(9));
      await activate(tester, find.text('$count'));
      await activate(tester, find.text('Continuar'));
      final ticks = find.descendant(
        of: find.byType(BaseRulerWidget),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is GestureDetector &&
              widget.onHorizontalDragUpdate != null,
        ),
      );
      Focus.of(tester.element(ticks)).requestFocus();
      await tester.pumpAndSettle();
      for (var index = 0; index < 2; index++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
      }
      await activate(tester, find.text('Continuar'));
      expect(find.text('$count horários no exemplo'), findsOneWidget);
      expect(find.text('A cada 8 semanas no exemplo'), findsOneWidget);
      expect(find.textContaining('autorização'), findsNothing);
      await activate(tester, find.text('Agora não'));
      expect(find.byType(RoutineMealWidget), findsNWidgets(count));
      expect(find.textContaining('Revisão a cada 8 semanas'), findsOneWidget);
      expect(find.text('Lembretes adiados. Nada agendado.'), findsOneWidget);
      await back(tester);
      for (final row in tester.widgetList<RoutineRowWidget>(
        find.byType(RoutineRowWidget),
      )) {
        expect(row.active, isFalse);
      }
      await activate(tester, find.text('Beber água'));
      await activate(tester, find.text('Continuar'));
      await activate(tester, find.text('Abrir meu plano'));
      expect(
        find.descendant(of: preview, matching: find.text('Beber água')),
        findsOneWidget,
      );
      expect(find.text('Alimente-se Premium'), findsNothing);
      await back(tester);
      await back(tester);
      await activate(tester, find.text('Beber água'));
      await activate(tester, find.text('Continuar'));
      expect(find.text('Nenhum lembrete agendado'), findsOneWidget);
      expect(find.textContaining('adiados'), findsNothing);
    });
  }

  testWidgets('Cancel, back, double save, reorder and explicit benefits', (
    tester,
  ) async {
    await launchMenu(tester, const Profile(12));
    final lunch = find.text('12h30 · Almoço');
    await activate(tester, lunch);
    await enterMeal(tester, '24:00', '  ');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    expect(find.text('Informe um alimento.'), findsOneWidget);
    expect(
      find.text('Informe um horário entre 00:00 e 23:59.'),
      findsOneWidget,
    );
    await enterMeal(tester, '13:15', 'Sopa');
    final local = MaterialLocalizations.of(tester.element(editor));
    await activate(tester, find.text(local.cancelButtonLabel));
    expect(lunch, findsOneWidget);
    await activate(tester, lunch);
    await enterMeal(tester, '17:15', 'Sopa');
    await back(tester);
    expect(lunch, findsOneWidget);
    expect(find.text('Sopa'), findsNothing);
    await activate(tester, lunch);
    await enterMeal(tester, '17:15', 'Sopa');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    final position = tester.getCenter(save);
    await tester.tapAt(position);
    await tester.tapAt(position);
    await tester.pumpAndSettle();
    final moved = find.text('17h15 · Almoço');
    expect(moved, findsOneWidget);
    expect(find.byType(RoutineMealWidget), findsNWidgets(4));
    expect(
      tester.getTopLeft(moved).dy,
      greaterThan(tester.getTopLeft(find.text('16h00 · Lanche')).dy),
    );
    await activate(tester, moved);
    expect(tester.widget<TextField>(fields.first).controller!.text, '17:15');
    expect(tester.widget<TextField>(fields.last).controller!.text, 'Sopa');
    await back(tester);
    await activate(tester, find.text('Abrir meu plano'));
    expect(
      find.descendant(of: preview, matching: find.text('Sopa')),
      findsOneWidget,
    );
    await activate(tester, find.text('Ver benefícios Premium'));
    expect(find.text('Alimente-se Premium'), findsOneWidget);
    await back(tester);
    expect(moved, findsOneWidget);
    expect(find.text('Sopa'), findsOneWidget);
  });

  testWidgets(
    'Short pull keeps the draft and a full dismissal discards it',
    (tester) async {
      await launchMenu(tester, const Profile(12));
      final lunch = find.text('12h30 · Almoço');
      final focus = Focus.of(tester.element(lunch));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);
      await enterMeal(tester, '13:15', 'Sopa');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final start = tester.getTopLeft(sheet) + const Offset(190, 8);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 350));
      await gesture.moveBy(const Offset(0, .1));
      await tester.pump(const Duration(milliseconds: 160));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(fields.last).controller!.text, 'Sopa');
      await tester.dragFrom(start, const Offset(0, 380));
      await tester.pumpAndSettle();
      expect(editor, findsNothing);
      expect(find.text('12h30 · Almoço'), findsOneWidget);
      expect(find.text('Sopa'), findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await enterMeal(tester, '13:15', 'Sopa');
      await activate(tester, save);
      expect(find.text('13h15 · Almoço'), findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
      final plan = find.ancestor(
        of: find.text('Abrir meu plano'),
        matching: find.byType(FilledButton),
      );
      final planFocus = tester.widget<FilledButton>(plan).focusNode!;
      planFocus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(preview, findsOneWidget);
      await back(tester);
      expect(preview, findsNothing);
      expect(planFocus.hasPrimaryFocus, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Gallery theme keeps edits and Done ends the local session', (
    tester,
  ) async {
    await openIndex(tester);
    await activate(
      tester,
      find.descendant(
        of: find.byKey(const PageStorageKey('Alimente-se')),
        matching: find.text('All screens'),
      ),
    );
    final destination = find.byKey(const ValueKey('Alimente-se/screen/11'));
    await activate(tester, destination);
    await activate(tester, find.text('12h30 · Lunch'));
    await enterMeal(tester, '13:15', 'Soup');
    await activate(tester, save);
    await activate(tester, find.byTooltip('Switch theme'));
    expect(find.text('13h15 · Lunch'), findsOneWidget);
    await activate(tester, find.text('Open my plan'));
    expect(
      find.descendant(of: preview, matching: find.text('Soup')),
      findsOneWidget,
    );
    await activate(tester, find.text('Done'));
    await activate(tester, destination);
    expect(find.text('12h30 · Lunch'), findsOneWidget);
    expect(find.text('Soup'), findsNothing);
  });

  for (final language in ['en', 'pt']) {
    for (final brightness in Brightness.values) {
      testWidgets('Compact routine in $language and $brightness', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.runAsync(() async {
          await (FontLoader('Inter')
                ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
                ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
              .load();
          await (FontLoader('RecipeAction')..addFont(
                rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'),
              ))
              .load();
        });
        await tester.pumpWidget(
          ExampleApplicationWidget(
            concept: const Menu(),
            journey: const Profile(11),
            locale: Locale(language),
            initialBrightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        final portuguese = language == 'pt';
        final toggle = find.text(
          portuguese ? 'Revisão do plano' : 'Plan review',
        );
        await activate(tester, toggle);
        await activate(
          tester,
          find.text(portuguese ? 'Continuar' : 'Continue'),
        );
        final action = find.byType(FilledButton);
        final header = find.byType(BackButton);
        final top = tester.getRect(header);
        final bottom = tester.getRect(action);
        final style = tester.widget<FilledButton>(action).style!;
        final foreground = style.foregroundColor!
            .resolve({})!
            .computeLuminance();
        final background = style.backgroundColor!
            .resolve({})!
            .computeLuminance();
        final ratio = (foreground + .05) / (background + .05);
        expect(ratio < 1 ? 1 / ratio : ratio, greaterThanOrEqualTo(4.5));
        expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w800);
        final dinner = find.text(
          portuguese ? '20h00 · Jantar' : '20h00 · Dinner',
        );
        await tester.ensureVisible(dinner);
        await tester.pumpAndSettle();
        expect(tester.getRect(header), top);
        expect(tester.getRect(action), bottom);
        expect(
          find.bySemanticsLabel(portuguese ? 'Editar Jantar' : 'Edit Dinner'),
          findsOneWidget,
        );
        await activate(tester, dinner);
        tester.view.viewInsets = const FakeViewPadding(bottom: 220);
        await tester.pumpAndSettle();
        await enterMeal(tester, '19:45', 'Pasta');
        await activate(tester, save);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.textContaining('19h45'), findsOneWidget);
        expect(find.text('Pasta'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
