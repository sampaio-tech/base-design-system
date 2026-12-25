import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

final dock = find.byType(KitchenTabsWidget);

Finder label(String text) =>
    find.descendant(of: dock, matching: find.text(text));

Finder get plus => find.descendant(of: dock, matching: find.byIcon(Icons.add));

List<Rect> checkDock(
  WidgetTester tester,
  List<String> labels,
  int selected,
  double scale,
) {
  final bounds = tester.getRect(dock);
  final areas = <Rect>[];
  final centers = <Offset>[];
  for (final (index, name) in labels.indexed) {
    final content = index == 2 ? plus : label(name);
    expect(content.hitTestable(), findsOneWidget, reason: name);
    final target = find
        .ancestor(of: content, matching: find.byType(InkWell))
        .first;
    final area = tester.getRect(target);
    expect(area.width, greaterThanOrEqualTo(48));
    expect(area.height, greaterThanOrEqualTo(48));
    expect(area.left, greaterThanOrEqualTo(bounds.left - .01));
    expect(area.right, lessThanOrEqualTo(bounds.right + .01));
    for (final previous in areas) {
      expect(previous.overlaps(area), isFalse);
    }
    areas.add(area);
    final icon = find.descendant(of: target, matching: find.byType(Icon));
    final center = tester.getCenter(icon);
    expect(center.dx, closeTo(area.center.dx, .1));
    expect(
      tester.getSemantics(content),
      isSemantics(
        label: name,
        isButton: true,
        hasTapAction: true,
        isSelected: index == selected,
      ),
    );
    if (index == 2) {
      expect(center.dx, closeTo(bounds.center.dx, .1));
      continue;
    }
    centers.add(center);
    expect(tester.getCenter(content).dx, closeTo(center.dx, .1));
    final style = tester.widget<Text>(content).style!;
    expect(style.fontSize, 12);
    expect(
      style.fontWeight,
      index == selected ? FontWeight.bold : FontWeight.normal,
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: content, matching: find.byType(RichText)),
    );
    expect(paragraph.text.toPlainText(), name);
    expect(paragraph.textScaler.scale(12), closeTo(12 * scale, .01));
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .01), reason: name);
      expect(box.left, greaterThanOrEqualTo(-.1));
      expect(box.right, lessThanOrEqualTo(area.width + .1));
    }
  }
  if (scale == 2) {
    expect(centers[0].dy, closeTo(centers[2].dy, .1));
    expect(centers[1].dy, closeTo(centers[3].dy, .1));
    expect(centers[0].dy, lessThan(centers[1].dy));
  } else {
    for (final point in centers) {
      expect(point.dy, closeTo(centers.first.dy, .1));
    }
  }
  return areas;
}

void main() {
  for (final edition in KitchenEdition.values) {
    for (final language in ['pt', 'en']) {
      final labels = language == 'pt'
          ? ['Livros', 'Plano', 'Adicionar receita', 'Compras', 'Mais']
          : ['Books', 'Plan', 'Add recipe', 'Groceries', 'More'];
      for (final brightness in Brightness.values) {
        final name = '${edition.label} $language ${brightness.name}';
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets('$name keeps full dock labels at $scale', (tester) async {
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
            final initial = checkDock(tester, labels, 1, scale);
            if (compact) {
              expect(initial[3].width, greaterThan(64));
            } else {
              for (final area in initial) {
                expect(area.width, 78);
              }
            }
            final bounds = tester.getRect(dock);
            await pressGym(tester, label(labels[3]));
            expect(checkDock(tester, labels, 3, scale), initial);
            await tester.dragFrom(
              Offset(160, bounds.top - 38),
              const Offset(0, -175),
            );
            await tester.pumpAndSettle();
            expect(tester.getRect(dock), bounds);
            await pressGym(tester, find.byType(BackButton));
            expect(checkDock(tester, labels, 1, scale), initial);
            final focus = Focus.of(tester.element(label(labels.first)));
            focus.requestFocus();
            await tester.pumpAndSettle();
            expect(focus.hasFocus, isTrue);
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pumpAndSettle();
            expect(checkDock(tester, labels, 0, scale), initial);
            await pressGym(tester, label(labels[1]));
            expect(checkDock(tester, labels, 1, scale), initial);
            if (!compact) {
              await pressGym(tester, plus);
              expect(find.byType(BaseAdaptiveSheetWidget), findsOneWidget);
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              expect(checkDock(tester, labels, 1, scale), initial);
              await pressGym(tester, label(labels.last));
              expect(dock, findsNothing);
              await pressGym(tester, find.byType(BackButton));
              expect(checkDock(tester, labels, 1, scale), initial);
            }
            expect(tester.takeException(), isNull);
          });
        }

        testWidgets('$name dock alone keeps all five actions at 200%', (
          tester,
        ) async {
          await configurePhone(tester);
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          const typography = BaseTypography(
            fontFamily: 'Inter',
            displayFamily: 'UberMove-Bold',
            textFamily: 'UberMoveText-Regular',
            labelFamily: 'UberMoveText-Medium',
            emphasisFamily: 'UberMoveText-Bold',
          );
          final theme = brightness == Brightness.light
              ? const BaseLightThemeData(typography: typography)
              : const BaseDarkThemeData(typography: typography);
          final opened = <KitchenStage>[];
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: const [Locale('pt'), Locale('en')],
              theme: theme.toMaterialTheme(),
              home: BaseThemeWidget(
                data: theme,
                child: Scaffold(
                  bottomNavigationBar: KitchenTabsWidget(
                    3,
                    opened.add,
                    original: edition is KitchenOriginal,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          checkDock(tester, labels, 3, 2);
          for (final (index, text) in labels.indexed) {
            await tester.tap(index == 2 ? plus : label(text));
            await tester.pumpAndSettle();
          }
          expect(opened, const [
            Cookbooks(),
            MealWeek(),
            AddDish(),
            GroceryList(),
            KitchenAccount(),
          ]);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
