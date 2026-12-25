import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:base_design_system_example/interval/interval_setup_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'interval_motion_test.dart' show launchInterval;
import 'journey_motion_test.dart' show configurePhone, swipe;

Finder get timerFace => find.byWidgetPredicate(
  (widget) => widget is ClockFaceWidget && !widget.preview,
  skipOffstage: false,
);

ClockFaceWidget timer(WidgetTester tester) =>
    tester.widget<ClockFaceWidget>(timerFace);

IntervalSetupWidget editor(WidgetTester tester) =>
    tester.widget<IntervalSetupWidget>(find.byType(IntervalSetupWidget));

Future<void> openColors(WidgetTester tester, {bool portuguese = false}) async {
  await pressGym(
    tester,
    find.byTooltip(portuguese ? 'Preferências' : 'Preferences'),
  );
  await pressGym(tester, find.text(portuguese ? 'Cores' : 'Colors'));
  expect(editor(tester).stage, isA<TimerColors>());
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const original = [0, 1, 2, 3, 4];
  const changed = [0, 2, 2, 3, 4];

  test('A trial palette leaves its source and pause accent intact', () {
    const defaults = IntervalColorSettings();
    final edited = defaults.rotate(1).select(0);
    expect(defaults.palette, original);
    expect(defaults.appearance, 2);
    expect(edited.palette, changed);
    expect(edited.appearance, 0);
    expect(edited.rotate(4).palette, changed);
    expect(edited.rotate(1).rotate(1).rotate(1).palette, original);
    expect(() => edited.palette.clear(), throwsUnsupportedError);
  });

  testWidgets(
    'An edge swipe reveals only committed colors and preserves a paused session',
    (tester) async {
      final key = await launchInterval(tester, const TimerPause());
      final frozen = timer(tester).run;
      expect(frozen.paused, isTrue);
      await openColors(tester);
      await pressGym(tester, find.text('Green'));
      await pressGym(tester, find.text('Light'));
      expect(editor(tester).palette, changed);
      expect(editor(tester).appearance, 0);
      expect(
        Theme.of(tester.element(find.byType(IntervalSetupWidget))).brightness,
        Brightness.light,
      );
      final drag = await tester.startGesture(const Offset(3, 350));
      await drag.moveBy(const Offset(25, 0));
      await tester.pump();
      await drag.moveBy(const Offset(95, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getTopLeft(find.byType(IntervalSetupWidget)).dx,
        greaterThan(50),
      );
      expect(Theme.of(tester.element(timerFace)).brightness, Brightness.dark);
      expect(timer(tester).palette[1], const Color(0xff58f1b2));
      expect(timer(tester).palette[4], const Color(0xffffda62));
      await drag.up();
      await tester.pumpAndSettle();
      expect(editor(tester).palette, changed);
      expect(editor(tester).appearance, 0);
      await swipe(tester, 295, key);
      expect(timer(tester).run, same(frozen));
      await openColors(tester);
      expect(editor(tester).palette, original);
      expect(editor(tester).appearance, 2);
      await pressGym(tester, find.text('Orange'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(timer(tester).run, same(frozen));
      expect(timer(tester).palette.first, const Color(0xffff9a4d));
    },
    variant: ios,
  );

  testWidgets(
    'Header save commits once and restarts only the existing running clock',
    (tester) async {
      await launchInterval(tester, const TimerWork());
      await openColors(tester);
      final frozen = timer(tester).run;
      expect(frozen.paused, isFalse);
      await tester.pump(const Duration(seconds: 5));
      await pressGym(tester, find.text('Green'));
      await pressGym(tester, find.text('Light'));
      final stale = editor(tester);
      final save = find.text('Save');
      final focus = Focus.of(tester.element(save));
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(timer(tester).run, same(frozen));
      expect(Theme.of(tester.element(timerFace)).brightness, Brightness.light);
      expect(timer(tester).palette[1], const Color(0xffbeacff));
      await tester.pump(const Duration(seconds: 2));
      expect(timer(tester).run.elapsed, frozen.elapsed + 2);
      await openColors(tester);
      stale.rotate(0);
      stale.setAppearance(1);
      await tester.pumpAndSettle();
      expect(editor(tester).palette, changed);
      expect(editor(tester).appearance, 0);
      await pressGym(tester, find.text('System'));
      await pressGym(tester, find.text('Save colors'));
      expect(Theme.of(tester.element(timerFace)).brightness, Brightness.dark);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: ios,
  );

  for (final language in ['en', 'pt']) {
    final pt = language == 'pt';
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark;
      final opposite = dark ? Brightness.light : Brightness.dark;
      final choice = dark ? (pt ? 'Claro' : 'Light') : (pt ? 'Escuro' : 'Dark');
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Save and cancel phase colors $language $brightness $scale',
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
                intervalStart: const TimerPause(),
                locale: Locale(language),
                initialBrightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final session = timer(tester).run;
            await openColors(tester, portuguese: pt);
            final save = find.text(pt ? 'Salvar cores' : 'Save colors');
            final footer = tester.getRect(save);
            final header = tester.getRect(find.byType(BackButton));
            expect(editor(tester).palette, original);
            await pressGym(tester, find.text(pt ? 'Verde' : 'Green'));
            final preview = tester.widget<ClockFaceWidget>(
              find.byType(ClockFaceWidget),
            );
            expect(preview.preview, isTrue);
            expect(preview.palette[1], const Color(0xffb5a1ff));
            await pressGym(tester, find.text(choice));
            for (final (label, selected) in [
              (choice, true),
              (
                dark ? (pt ? 'Escuro' : 'Dark') : (pt ? 'Claro' : 'Light'),
                false,
              ),
              (pt ? 'Sistema' : 'System', false),
            ]) {
              final option = find.text(label);
              final group = find.ancestor(
                of: option,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Semantics &&
                      widget.properties.inMutuallyExclusiveGroup == true,
                ),
              );
              expect(group, findsOneWidget);
              final parent = tester.getSemantics(group);
              final child = tester.getSemantics(option);
              expect(
                parent,
                isSemantics(
                  isSelected: selected,
                  isInMutuallyExclusiveGroup: true,
                ),
              );
              expect(child.parent, same(parent));
              expect(
                child,
                isSemantics(label: label, isButton: true, hasTapAction: true),
              );
              expect(child.rect.height, greaterThanOrEqualTo(48));
            }
            expect(
              Theme.of(
                tester.element(find.byType(IntervalSetupWidget)),
              ).brightness,
              opposite,
            );
            expect(tester.getRect(save), footer);
            expect(tester.getRect(find.byType(BackButton)), header);
            final oldSave = tester
                .widget<BaseStepActionsWidget>(
                  find.byType(BaseStepActionsWidget),
                )
                .onPressed!;
            await tester.tap(save);
            oldSave();
            await tester.pumpAndSettle();
            expect(timer(tester).palette[1], const Color(0xffbeacff));
            expect(timer(tester).run, same(session));
            await openColors(tester, portuguese: pt);
            expect(editor(tester).palette, changed);
            expect(editor(tester).appearance, dark ? 0 : 1);
            await pressGym(tester, find.text(pt ? 'Laranja' : 'Orange'));
            await pressGym(tester, find.text(pt ? 'Azul' : 'Blue'));
            await pressGym(tester, find.text(pt ? 'Sistema' : 'System'));
            oldSave();
            await tester.pumpAndSettle();
            expect(editor(tester).palette, [1, 2, 2, 0, 4]);
            await pressGym(tester, find.byType(BackButton));
            expect(Theme.of(tester.element(timerFace)).brightness, opposite);
            expect(timer(tester).run, same(session));
            await openColors(tester, portuguese: pt);
            expect(editor(tester).palette, changed);
            expect(editor(tester).appearance, dark ? 0 : 1);
            await pressGym(tester, find.byType(BackButton));
            await tester.pump(const Duration(seconds: 3));
            expect(timer(tester).run, same(session));
            expect(tester.takeException(), isNull);
          },
          variant: ios,
        );
      }
    }
  }
}
