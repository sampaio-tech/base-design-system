import 'package:base_design_system_example/kitchen/kitchen_copy.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/meal_plan_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;
import 'kitchen_navigation_test.dart' show label;

void checkRange(WidgetTester tester, String expected) {
  final title = find.text(expected);
  expect(title, findsOneWidget);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: title, matching: find.byType(RichText)),
  );
  expect(paragraph.didExceedMaxLines, isFalse);
  final halfTracking = (paragraph.text.style?.letterSpacing ?? 0).abs() / 2;
  for (final word in RegExp(r'\S+').allMatches(expected)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .1), reason: word.group(0));
      expect(box.left, greaterThanOrEqualTo(-halfTracking - .01));
      expect(
        box.right,
        lessThanOrEqualTo(paragraph.size.width + halfTracking + .01),
      );
    }
  }
}

void main() {
  test('calendar offsets retain whole UTC dates in either direction', () {
    for (final (offset, first, last) in [
      (-441, DateTime.utc(2024, 2, 26), DateTime.utc(2024, 3, 3)),
      (-72, DateTime.utc(2025, 2, 24), DateTime.utc(2025, 3, 2)),
      (-64, DateTime.utc(2025, 3, 3), DateTime.utc(2025, 3, 9)),
      (0, DateTime.utc(2025, 5, 12), DateTime.utc(2025, 5, 18)),
      (20, DateTime.utc(2025, 5, 26), DateTime.utc(2025, 6, 1)),
      (174, DateTime.utc(2025, 10, 27), DateTime.utc(2025, 11, 2)),
      (237, DateTime.utc(2025, 12, 29), DateTime.utc(2026, 1, 4)),
    ]) {
      final week = MealWeekDates(offset);
      expect(week.dateAt(0), first);
      expect(week.dateAt(6), last);
      expect(week.dateAt(6).isUtc, isTrue);
    }
    final first = DateTime.utc(2025, 12, 29), last = DateTime.utc(2026, 1, 4);
    expect(
      const EnglishKitchenCopy().range(first, last),
      'Dec 29, 2025 – Jan 4, 2026',
    );
    expect(
      const PortugueseKitchenCopy().range(first, last),
      '29 de dezembro de 2025 a 4 de janeiro de 2026',
    );
  });

  for (final edition in KitchenEdition.values) {
    for (final language in ['en', 'pt']) {
      final portuguese = language == 'pt';
      Finder arrow(String tooltip) => find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == tooltip,
      );
      final previous = arrow(portuguese ? 'Semana anterior' : 'Previous week');
      final next = arrow(portuguese ? 'Próxima semana' : 'Next week');
      final monday = find.byKey(ValueKey(DateTime.utc(2025, 5, 26)));
      final sunday = find.byKey(ValueKey(DateTime.utc(2025, 6, 1)));
      final dinner = portuguese ? 'Jantar' : 'Dinner';
      final chicken = portuguese ? 'Frango grelhado' : 'Grilled chicken';
      final groceries = label(portuguese ? 'Compras' : 'Groceries');
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language ${brightness.name} $scale keeps weekly dates and meals distinct',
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
                  locale: Locale(language),
                  initialBrightness: brightness,
                  kitchenStart: const MealWeek(),
                  kitchenEdition: edition,
                ),
              );
              await tester.pumpAndSettle();
              MealPlanWidget planner() =>
                  tester.widget<MealPlanWidget>(find.byType(MealPlanWidget));
              checkRange(tester, portuguese ? '12 a 18 de maio' : 'May 12–18');
              for (final button in [previous, next]) {
                expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
                expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
                expect(button.hitTestable(), findsOneWidget);
              }
              await pressGym(tester, next);
              await pressGym(tester, next);
              checkRange(
                tester,
                portuguese ? '26 de maio a 1 de junho' : 'May 26 – Jun 1',
              );
              expect(planner().day, 14);
              for (var i = 0; i < 7; i++) {
                final date = DateTime.utc(2025, 5, 26 + i);
                final cell = find.byKey(ValueKey(date));
                expect(
                  find.descendant(of: cell, matching: find.text('${date.day}')),
                  findsOneWidget,
                );
              }
              await pressGym(tester, sunday);
              expect(planner().day, 20);
              expect(
                tester.getSemantics(sunday),
                isSemantics(
                  label: MaterialLocalizations.of(
                    tester.element(sunday),
                  ).formatFullDate(DateTime.utc(2025, 6, 1)),
                  isSelected: true,
                  isButton: true,
                  hasTapAction: true,
                ),
              );
              await pressGym(tester, find.text(dinner));
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              expect(planner().plan.at(20, 2), isNull);
              await pressGym(tester, find.text(dinner));
              await pressGym(tester, find.text(chicken).last);
              expect(planner().plan.at(20, 2), isA<Chicken>());
              await pressGym(tester, monday);
              expect(planner().plan.at(14, 2), isNull);
              expect(find.text(chicken), findsNothing);
              await pressGym(tester, sunday);
              await pressGym(tester, previous);
              expect(planner().day, 13);
              final icon = find.descendant(
                of: next,
                matching: find.byIcon(Icons.chevron_right),
              );
              final focus = Focus.of(tester.element(icon));
              focus.requestFocus();
              await tester.pumpAndSettle();
              expect(focus.hasFocus, isTrue);
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
              await tester.pumpAndSettle();
              expect(planner().day, 20);
              expect(find.text(chicken), findsOneWidget);
              await pressGym(tester, groceries);
              await pressGym(
                tester,
                find.text(portuguese ? 'Massa gravata' : 'Farfalle'),
              );
              await pressGym(tester, find.byType(BackButton));
              expect(planner().day, 20);
              expect(find.text(chicken), findsOneWidget);
              planner().setDay(224);
              await tester.pumpAndSettle();
              await pressGym(tester, next);
              checkRange(
                tester,
                portuguese
                    ? '29 de dezembro de 2025 a 4 de janeiro de 2026'
                    : 'Dec 29, 2025 – Jan 4, 2026',
              );
              await pressGym(
                tester,
                find.byKey(ValueKey(DateTime.utc(2026, 1, 4))),
              );
              expect(planner().day, 237);
              expect(planner().plan.at(237, 2), isNull);
              expect(planner().plan.at(20, 2), isA<Chicken>());
              expect(planner().plan.at(0, 2), isA<Pasta>());
              await pressGym(tester, groceries);
              expect(
                find.text(portuguese ? '1 de 5' : '1 of 5'),
                findsOneWidget,
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
