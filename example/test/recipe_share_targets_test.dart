import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'package:base_design_system_example/kitchen/kitchen_parts_widget.dart';
import 'package:base_design_system_example/kitchen/recipe_sheet_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

Finder option(String label) => find.descendant(
  of: find.byType(RecipeOptionsWidget),
  matching: find.text(label),
);

Future<void> checkTargets(
  WidgetTester tester,
  List<String> labels,
  bool original,
  double scale,
) async {
  final targets = <Rect>[];
  for (final (index, label) in labels.indexed) {
    final text = option(label);
    await tester.ensureVisible(text);
    await tester.pumpAndSettle();
    expect(text.hitTestable(), findsOneWidget);
    final target = find
        .ancestor(
          of: text,
          matching: original ? find.byType(TextButton) : find.byType(InkWell),
        )
        .first;
    final area = tester.getRect(target);
    expect(area.width, greaterThanOrEqualTo(48));
    expect(area.height, greaterThanOrEqualTo(48));
    expect(area.left, greaterThanOrEqualTo(0));
    expect(area.right, lessThanOrEqualTo(tester.view.physicalSize.width));
    if (targets.isNotEmpty) {
      expect(area.top, closeTo(targets.first.top, .01));
      expect(area.left, greaterThanOrEqualTo(targets.last.right - .01));
      if (scale == 1) expect(area.width, closeTo(targets.first.width, .01));
    }
    targets.add(area);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );
    final size = original ? 14.0 : 13.0;
    expect(tester.widget<Text>(text).style!.fontSize, size);
    expect(paragraph.textScaler.scale(size), closeTo(size * scale, .01));
    expect(paragraph.text.toPlainText(), label);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: label.length),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .01), reason: label);
      expect(box.right, lessThanOrEqualTo(paragraph.size.width + .1));
    }
    final child = tester.getSemantics(text);
    expect(
      child,
      isSemantics(label: label, isButton: true, hasTapAction: true),
    );
    if (original) {
      final group = find.ancestor(
        of: text,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.inMutuallyExclusiveGroup == true,
        ),
      );
      expect(group, findsOneWidget);
      final parent = tester.getSemantics(group);
      expect(
        parent,
        isSemantics(isSelected: index == 1, isInMutuallyExclusiveGroup: true),
      );
      expect(child.parent, same(parent));
    }
    if (!original) {
      final icon = find.descendant(of: target, matching: find.byType(Icon));
      expect(tester.getCenter(icon).dx, closeTo(tester.getCenter(text).dx, .1));
    }
  }
}

void main() {
  for (final edition in KitchenEdition.values) {
    for (final language in ['pt', 'en']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 1.4]) {
          testWidgets(
            '${edition.label} $language $brightness share options at $scale',
            (tester) async {
              await configurePhone(tester);
              final compact = scale > 1;
              tester.view.physicalSize = compact
                  ? const Size(320, 568)
                  : const Size(390, 844);
              tester.view.padding = const FakeViewPadding();
              tester.view.viewPadding = const FakeViewPadding();
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              await tester.pumpWidget(
                ExampleApplicationWidget(
                  kitchenStart: const ImportLesson(),
                  kitchenEdition: edition,
                  locale: Locale(language),
                  initialBrightness: brightness,
                ),
              );
              await tester.pumpAndSettle();
              final portuguese = language == 'pt';
              final labels = portuguese
                  ? ['Mensagens', 'ReciMe', 'Notas']
                  : ['Messages', 'ReciMe', 'Notes'];
              final skip = find.text(portuguese ? 'Pular' : 'Skip');
              final attempt = find.text(portuguese ? 'Experimentar' : 'Try it');
              await pressGym(tester, skip);
              await pressGym(
                tester,
                find.text(portuguese ? 'Frango grelhado' : 'Grilled chicken'),
              );
              await pressGym(tester, find.byType(BackButton));
              await pressGym(tester, attempt);
              await checkTargets(
                tester,
                labels,
                edition is KitchenOriginal,
                scale,
              );
              for (final label in [labels.first, labels.last]) {
                await pressGym(tester, option(label));
                expect(
                  find.textContaining(
                    portuguese ? 'Prévia local' : 'Local preview',
                  ),
                  findsOneWidget,
                );
                await pressGym(
                  tester,
                  find.text(portuguese ? 'Cancelar' : 'Cancel'),
                );
              }
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              expect(find.byType(RecipeOptionsWidget), findsNothing);
              await pressGym(tester, attempt);
              final target = option('ReciMe');
              await tester.ensureVisible(target);
              await tester.pumpAndSettle();
              final focus = Focus.of(tester.element(target));
              focus.requestFocus();
              await tester.pumpAndSettle();
              expect(focus.hasFocus, isTrue);
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
              await tester.pumpAndSettle();
              expect(
                find.text(portuguese ? 'Escolher livros' : 'Choose books'),
                findsOneWidget,
              );
              await pressGym(
                tester,
                find.text(portuguese ? 'Cancelar' : 'Cancel'),
              );
              await pressGym(tester, skip);
              expect(
                tester
                    .widget<DishGridWidget>(find.byType(DishGridWidget))
                    .selected,
                const Chicken(),
              );
            },
            variant: TargetPlatformVariant.only(TargetPlatform.iOS),
          );
        }
      }
    }
  }
}
