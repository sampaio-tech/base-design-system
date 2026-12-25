import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_media_widget.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/server_life/income_report_widget.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

Finder menuText(String label) => find.descendant(
  of: find.byType(OrganizationWidget),
  matching: find.text(label),
);

Rect checkText(WidgetTester tester, String label, double scale) {
  final finder = menuText(label);
  final text = tester.widget<Text>(finder);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  final background = BaseThemeWidget.of(
    tester.element(finder),
  ).colors.backgroundPrimary.computeLuminance();
  final foreground = text.style!.color!.computeLuminance();
  final contrast = (foreground + .05) / (background + .05);
  expect(contrast < 1 ? 1 / contrast : contrast, greaterThanOrEqualTo(4.5));
  expect(text.style!.fontWeight, FontWeight.w500);
  expect(text.style!.fontSize, 16);
  expect(text.style!.height, 22 / 16);
  expect(paragraph.textScaler.scale(16), closeTo(16 * scale, .01));
  expect(paragraph.text.toPlainText(), label);
  for (final word in RegExp(r'\S+').allMatches(label)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    expect(boxes, isNotEmpty, reason: label);
    for (final box in boxes) {
      expect(box.top, closeTo(boxes.first.top, .01), reason: label);
      expect(box.right, lessThanOrEqualTo(paragraph.size.width + .1));
      expect(box.bottom, lessThanOrEqualTo(paragraph.size.height + .1));
    }
  }
  return tester.getRect(finder);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final payment = portuguese ? 'Pagamentos' : 'Payments';
    final checked = portuguese ? 'Conferido' : 'Checked';
    testWidgets('Unset reminder value remains readable in $language', (
      tester,
    ) async {
      await configurePhone(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        ExampleApplicationWidget(
          serverStart: const ServerCalendar(),
          locale: Locale(language),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text(portuguese ? 'Mais' : 'More'));
      final label = portuguese ? 'Lembretes' : 'Reminders';
      await tester.ensureVisible(menuText(label));
      await tester.pumpAndSettle();
      final first = checkText(tester, label, 1.4);
      final second = checkText(
        tester,
        portuguese ? 'Não definido' : 'Not set',
        1.4,
      );
      expect(first.overlaps(second), isFalse);
      if (portuguese) expect(second.top, greaterThanOrEqualTo(first.bottom));
    }, variant: ios);

    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets('More rows $language $brightness scale $scale', (
          tester,
        ) async {
          await configurePhone(tester);
          final compact = scale > 1;
          tester.view.physicalSize = compact
              ? const Size(320, 568)
              : const Size(390, 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: compact);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              serverStart: const ServerMore(),
              initialBrightness: brightness,
              locale: Locale(language),
            ),
          );
          await tester.pumpAndSettle();
          final header = find.byType(BaseActionBarWidget);
          final dock = find.byType(TrainingTabsWidget);
          final top = tester.getRect(header), bottom = tester.getRect(dock);
          final labels = [
            'Bistrô Central',
            portuguese ? 'Escala' : 'Schedule',
            payment,
            portuguese ? 'Despesas' : 'Expenses',
            portuguese ? 'Campos de registro' : 'Tracking fields',
            portuguese ? 'Lembretes' : 'Reminders',
            'ServerLife Premium',
          ];
          for (final label in labels) {
            final title = menuText(label);
            await tester.ensureVisible(title);
            await tester.pumpAndSettle();
            expect(title.hitTestable(), findsOneWidget);
            final row = find
                .ancestor(of: title, matching: find.byType(InkWell))
                .first;
            final target = tester.getRect(row);
            final icon = tester.getRect(
              find.descendant(of: row, matching: find.byType(GymIconWidget)),
            );
            final arrow = tester.getRect(
              find.descendant(
                of: row,
                matching: find.byIcon(Icons.chevron_right),
              ),
            );
            final text = checkText(tester, label, scale);
            expect(target.height, greaterThanOrEqualTo(48));
            expect(target.width, greaterThanOrEqualTo(48));
            expect(icon.left, closeTo(target.left, .1));
            expect(icon.center.dy, closeTo(arrow.center.dy, .1));
            expect(arrow.right, closeTo(target.right, .1));
            expect(text.left, closeTo(icon.right + 12, .1));
            expect(text.right, lessThanOrEqualTo(arrow.left - 9.9));
            expect(tester.getRect(header), top);
            expect(tester.getRect(dock), bottom);
          }
          checkText(tester, portuguese ? 'Garçom' : 'Server', scale);
          checkText(tester, '23:15', scale);
          final title = menuText(payment);
          await tester.ensureVisible(title);
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(title),
            isSemantics(label: payment, hasTapAction: true),
          );
          await pressGym(tester, title);
          final confirm = find.text(
            portuguese ? 'Marcar como conferido' : 'Mark as checked',
          );
          await pressGym(tester, confirm);
          await pressGym(tester, find.byType(BackButton));
          await tester.ensureVisible(title);
          await tester.pumpAndSettle();
          final first = checkText(tester, payment, scale);
          final second = checkText(tester, checked, scale);
          expect(first.overlaps(second), isFalse);
          if (compact && portuguese) {
            expect(second.top, greaterThanOrEqualTo(first.bottom));
          }
          if (!compact) expect(first.top, closeTo(second.top, .1));
          final focus = Focus.of(tester.element(title));
          focus.requestFocus();
          await tester.pumpAndSettle();
          expect(focus.hasFocus, isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(find.text(checked), findsOneWidget);
          await pressGym(tester, find.byType(BackButton));
          expect(menuText(checked), findsOneWidget);
          if (compact) {
            await pressGym(
              tester,
              menuText(portuguese ? 'Lembretes' : 'Reminders'),
            );
            await pressGym(tester, find.byType(Switch));
            await pressGym(
              tester,
              find.text(
                portuguese ? 'Desativar lembretes' : 'Disable reminders',
              ),
            );
            checkText(tester, portuguese ? 'Desligado' : 'Off', scale);
            expect(menuText(checked), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        }, variant: ios);
      }
    }
  }
}
