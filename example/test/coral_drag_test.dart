import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/coral/coral_data.dart';
import 'package:base_design_system_example/coral/coral_flow_widget.dart';
import 'package:base_design_system_example/macros/macros_data.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'coral_flow_test.dart' show keyOf, press, sessionOf;
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show prepareHealth;

Future<ScrollController> openDiary(
  WidgetTester tester,
  Brightness brightness,
) async {
  await prepareHealth(tester);
  tester.view.physicalSize = const Size(320, 568);
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ExampleApplicationWidget(
      coralStart: const CoralDiary(),
      locale: const Locale('pt'),
      initialBrightness: brightness,
    ),
  );
  await tester.pumpAndSettle();
  final controller = tester
      .widget<BaseScaffoldWidget>(
        find.descendant(
          of: find.byType(CoralDiaryWidget),
          matching: find.byType(BaseScaffoldWidget),
        ),
      )
      .controller!;
  final source = keyOf('item/1/1');
  final viewport = body(tester, source);
  final destination = tester.getCenter(source).dy - viewport.bottom + 24;
  controller.jumpTo(
    destination.clamp(0.0, controller.position.maxScrollExtent).toDouble(),
  );
  await tester.pump();
  expect(source.hitTestable(), findsOneWidget);
  expect(
    tester.getCenter(find.text('Jantar')).dy,
    greaterThan(viewport.bottom),
  );
  return controller;
}

Rect body(WidgetTester tester, Finder row) => tester.getRect(
  find.ancestor(of: row, matching: find.byType(Scrollable)).first,
);

Future<TestGesture> hold(WidgetTester tester, Finder row) async {
  final pointer = await tester.startGesture(tester.getCenter(row));
  await tester.pump(const Duration(milliseconds: 650));
  return pointer;
}

Future<void> frames(WidgetTester tester, int count) async {
  for (var frame = 0; frame < count; frame++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

void checkDay(CoralSession session, {required bool moved}) {
  expect(session.totals().calories, 1130);
  expect(session.totals().nutrients!.grams, [128, 87, 30]);
  expect(session.totals(const Lunch()).calories, moved ? 360 : 570);
  expect(session.totals(const Dinner()).calories, moved ? 210 : 0);
  final entries = session.journal.items(session.day);
  expect(entries, hasLength(5));
  final chicken = entries.singleWhere(
    (entry) => entry.food == CoralSession.chicken,
  );
  expect(chicken.meal, moved ? const Dinner() : const Lunch());
  if (moved) {
    expect(session.totals(const Lunch()).nutrients, isNull);
    expect(session.totals(const Dinner()).nutrients, isNull);
  }
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final lunch = keyOf('item/1/1');
  final dinner = keyOf('item/3/0');
  for (final brightness in Brightness.values) {
    testWidgets(
      'A stationary edge hold moves one entry in both directions in ${brightness.name}',
      (tester) async {
        final controller = await openDiary(tester, brightness);
        final viewport = body(tester, lunch);
        final header = tester.getRect(keyOf('previous'));
        final footer = tester.getRect(find.byType(CoralDockWidget));
        final before = controller.offset;
        final down = await hold(tester, lunch);
        await down.moveTo(viewport.bottomCenter - const Offset(0, 5));
        await frames(tester, 5);
        final moving = controller.offset;
        expect(moving, greaterThan(before));
        await frames(tester, 35);
        expect(controller.offset, greaterThan(moving));
        expect(controller.offset, controller.position.maxScrollExtent);
        expect(find.text('Jantar').hitTestable(), findsOneWidget);
        expect(tester.getRect(keyOf('previous')), header);
        expect(tester.getRect(find.byType(CoralDockWidget)), footer);
        checkDay(sessionOf(tester), moved: false);
        await down.moveTo(tester.getCenter(find.text('Jantar')));
        await down.up();
        await frames(tester, 8);
        checkDay(sessionOf(tester), moved: true);
        final stopped = controller.offset;
        await frames(tester, 6);
        expect(controller.offset, stopped);
        await tester.ensureVisible(dinner);
        await frames(tester, 4);
        expect(dinner.hitTestable(), findsOneWidget);
        final high = controller.offset;
        final up = await hold(tester, dinner);
        await up.moveTo(viewport.topCenter + const Offset(0, 5));
        await frames(tester, 6);
        expect(controller.offset, lessThan(high));
        final first = controller.offset;
        await frames(tester, 6);
        expect(controller.offset, lessThan(first));
        final meal = find.byType(CoralMealWidget).at(1);
        for (
          var frame = 0;
          frame < 35 && tester.getCenter(meal).dy < viewport.top + 70;
          frame++
        ) {
          await frames(tester, 1);
        }
        final target = tester.getRect(meal).intersect(viewport).center;
        expect(viewport.contains(target), isTrue);
        await up.moveTo(target);
        await up.up();
        await frames(tester, 10);
        checkDay(sessionOf(tester), moved: false);
        expect(tester.takeException(), isNull);
      },
      variant: ios,
    );
  }

  testWidgets(
    'Cancellation, leaving the viewport and a short pull never commit a move',
    (tester) async {
      final controller = await openDiary(tester, Brightness.light);
      final initial = sessionOf(tester);
      final viewport = body(tester, lunch);
      final original = controller.offset;
      final pointer = await hold(tester, lunch);
      await pointer.moveTo(viewport.bottomCenter - const Offset(0, 5));
      await frames(tester, 8);
      expect(controller.offset, greaterThan(original));
      await pointer.moveTo(viewport.bottomCenter + const Offset(0, 8));
      final outside = controller.offset;
      await frames(tester, 5);
      expect(controller.offset, outside);
      await pointer.moveTo(viewport.bottomCenter - const Offset(0, 5));
      await frames(tester, 4);
      expect(controller.offset, greaterThan(outside));
      await pointer.cancel();
      final stopped = controller.offset;
      await frames(tester, 12);
      expect(controller.offset, stopped);
      expect(sessionOf(tester).journal, same(initial.journal));
      controller.jumpTo(original);
      await tester.pump();
      final short = await tester.startGesture(tester.getCenter(lunch));
      await tester.pump(const Duration(milliseconds: 120));
      await short.moveBy(const Offset(0, -50));
      await tester.pump(const Duration(milliseconds: 250));
      await short.up();
      await frames(tester, 20);
      final afterPull = controller.offset;
      await frames(tester, 10);
      expect(controller.offset, afterPull);
      expect(sessionOf(tester).journal, same(initial.journal));
    },
    variant: ios,
  );

  testWidgets('Changing day during a hold invalidates its pending drop', (
    tester,
  ) async {
    final controller = await openDiary(tester, Brightness.dark);
    final original = sessionOf(tester);
    final viewport = body(tester, lunch);
    final pointer = await hold(tester, lunch);
    await pointer.moveTo(viewport.bottomCenter - const Offset(0, 5));
    await frames(tester, 6);
    await tester.tap(keyOf('previous'), pointer: 91);
    await frames(tester, 8);
    expect(sessionOf(tester).totals().calories, 0);
    final stopped = controller.offset;
    await frames(tester, 8);
    expect(controller.offset, stopped);
    await pointer.up();
    await frames(tester, 4);
    await press(tester, 'next');
    expect(sessionOf(tester).journal, same(original.journal));
    checkDay(sessionOf(tester), moved: false);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
    'Outside release, route switch and disposal halt scrolling without committing',
    (tester) async {
      final controller = await openDiary(tester, Brightness.light);
      final initial = sessionOf(tester);
      final viewport = body(tester, lunch);
      final initialOffset = controller.offset;
      final outside = await hold(tester, lunch);
      await outside.moveTo(viewport.bottomCenter - const Offset(0, 5));
      await frames(tester, 8);
      expect(controller.offset, greaterThan(initialOffset));
      await outside.moveTo(viewport.bottomCenter + const Offset(0, 10));
      await outside.up();
      await frames(tester, 6);
      final stopped = controller.offset;
      await frames(tester, 10);
      expect(controller.offset, stopped);
      expect(sessionOf(tester).journal, same(initial.journal));

      await tester.ensureVisible(lunch);
      await tester.pump();
      final switched = await hold(tester, lunch);
      await switched.moveTo(viewport.bottomCenter - const Offset(0, 5));
      await frames(tester, 6);
      await tester.tap(keyOf('tab/1'), pointer: 92);
      await frames(tester, 12);
      expect(sessionOf(tester).journal, same(initial.journal));
      if (controller.hasClients) {
        final offset = controller.offset;
        await frames(tester, 8);
        expect(controller.offset, offset);
      }
      await switched.up();
      await frames(tester, 8);
      await press(tester, 'tab/0');
      expect(sessionOf(tester).journal, same(initial.journal));
      checkDay(sessionOf(tester), moved: false);

      await tester.ensureVisible(lunch);
      await tester.pump();
      final disposed = await hold(tester, lunch);
      await disposed.moveTo(viewport.bottomCenter - const Offset(0, 5));
      await frames(tester, 4);
      await tester.pumpWidget(const SizedBox.shrink());
      await disposed.cancel();
      await frames(tester, 10);
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    },
    variant: ios,
  );

  testWidgets(
    'The food button names the entry, restores focus on cancel and supports a tap move',
    (tester) async {
      await openDiary(tester, Brightness.dark);
      final original = sessionOf(tester);
      await tester.ensureVisible(lunch);
      await tester.pumpAndSettle();
      final node = tester.getSemantics(lunch);
      expect(node.label, contains('Mais opções · Frango grelhado'));
      expect(node, isSemantics(hasTapAction: true));
      await press(tester, 'item/1/1');
      await pressGym(tester, find.text('Mover para'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sessionOf(tester).journal, same(original.journal));
      final control = tester.widget<BasePressButtonWidget>(
        find.descendant(
          of: lunch,
          matching: find.byType(BasePressButtonWidget),
        ),
      );
      expect(control.focusNode!.hasPrimaryFocus, isTrue);
      await press(tester, 'item/1/1');
      await pressGym(tester, find.text('Mover para'));
      await pressGym(tester, find.text('Jantar').last);
      checkDay(sessionOf(tester), moved: true);
    },
    variant: ios,
  );
}
