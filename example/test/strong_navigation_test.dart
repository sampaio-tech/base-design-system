import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

final dock = find.byType(TrainingTabsWidget);

Finder tab(String label) =>
    find.descendant(of: dock, matching: find.text(label));

List<Rect> checkTabs(
  WidgetTester tester,
  List<String> labels,
  int selected,
  double scale,
) {
  final bounds = tester.getRect(dock);
  final targets = <Rect>[];
  for (final (position, label) in labels.indexed) {
    final text = tab(label);
    expect(text.hitTestable(), findsOneWidget, reason: label);
    final target = find
        .ancestor(of: text, matching: find.byType(InkWell))
        .first;
    final area = tester.getRect(target);
    expect(area.width, greaterThanOrEqualTo(48));
    expect(area.height, greaterThanOrEqualTo(48));
    expect(area.left, greaterThanOrEqualTo(bounds.left - .01));
    expect(area.right, lessThanOrEqualTo(bounds.right + .01));
    if (targets.isNotEmpty) {
      expect(area.top, closeTo(targets.first.top, .01));
      expect(area.left, greaterThanOrEqualTo(targets.last.right - .01));
    }
    targets.add(area);
    final icon = find.descendant(
      of: target,
      matching: find.byType(BaseSelectionMotionWidget),
    );
    expect(tester.getCenter(icon).dx, closeTo(tester.getCenter(text).dx, .1));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );
    expect(paragraph.text.toPlainText(), label);
    expect(paragraph.textScaler.scale(11), closeTo(11 * scale, .01));
    expect(tester.widget<Text>(text).style!.fontSize, 11);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: label.length),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .01), reason: label);
      expect(box.right, lessThanOrEqualTo(area.width + .1), reason: label);
    }
    expect(
      tester.getSemantics(text),
      isSemantics(
        label: label,
        isButton: true,
        hasTapAction: true,
        isSelected: selected == position,
      ),
    );
  }
  return targets;
}

void main() {
  for (final language in ['pt', 'en']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets('Strong dock $language $brightness at scale $scale', (
          tester,
        ) async {
          await configurePhone(tester);
          final compact = scale > 1;
          final size = compact ? const Size(320, 568) : const Size(390, 844);
          tester.view.physicalSize = size;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: compact);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              locale: Locale(language),
              initialBrightness: brightness,
              strongStart: const StrongTrain(),
            ),
          );
          await tester.pumpAndSettle();
          final labels = language == 'pt'
              ? ['Perfil', 'Histórico', 'Treinar', 'Exercícios', 'Medidas']
              : [
                  'Profile',
                  'History',
                  'Train',
                  'Exercises',
                  compact ? 'Metrics' : 'Measurements',
                ];
          final initial = checkTabs(tester, labels, 2, scale);
          if (language == 'pt') {
            if (compact) {
              expect(initial[3].width, greaterThan(64));
            } else {
              for (final area in initial) {
                expect(area.width, 78);
              }
            }
          }
          final bounds = tester.getRect(dock);
          await pressGym(tester, tab(labels[3]));
          expect(checkTabs(tester, labels, 3, scale), initial);
          await tester.dragFrom(
            Offset(160, bounds.top - 45),
            const Offset(0, -160),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(dock), bounds);
          await pressGym(tester, find.byType(BackButton));
          expect(checkTabs(tester, labels, 2, scale), initial);
          final focus = Focus.of(tester.element(tab(labels[1])));
          focus.requestFocus();
          await tester.pumpAndSettle();
          expect(focus.hasFocus, isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(checkTabs(tester, labels, 1, scale), initial);
          await pressGym(tester, tab(labels.first));
          expect(checkTabs(tester, labels, 0, scale), initial);
          await pressGym(tester, tab(labels[2]));
          expect(checkTabs(tester, labels, 2, scale), initial);
          await pressGym(tester, tab(labels.last));
          expect(dock, findsNothing);
          await pressGym(tester, find.byType(CloseButton));
          expect(checkTabs(tester, labels, 2, scale), initial);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('Hevy keeps its three equal targets at 320 points', (
    tester,
  ) async {
    await configurePhone(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        locale: Locale('pt'),
        hevyStart: HevyTrain(),
      ),
    );
    await tester.pumpAndSettle();
    final targets = checkTabs(tester, ['Início', 'Treinar', 'Perfil'], 1, 1.4);
    for (final area in targets) {
      expect(area.width, closeTo(320 / 3, .01));
    }
  });
}
