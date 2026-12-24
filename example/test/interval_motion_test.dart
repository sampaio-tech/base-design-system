import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/interval/interval_parts_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/interval/watch_preview_widget.dart';
import 'package:base_design_system_example/interval/interval_setup_widget.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> launchInterval(
  WidgetTester tester,
  IntervalStage initial, {
  Brightness brightness = Brightness.dark,
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        intervalStart: initial,
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  IntervalRun current(WidgetTester tester) =>
      tester.widget<ClockFaceWidget>(find.byType(ClockFaceWidget)).run;
  testWidgets(
    'a cancelled edge swipe retains paused time and a complete swipe returns to ready',
    (tester) async {
      final key = await launchInterval(tester, const TimerReady());
      await tester.tap(find.text('Start workout'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(
        tester.getTopLeft(find.byType(ClockFaceWidget)).dx,
        greaterThan(20),
      );
      await frame(tester, key, 'forward');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await pressGym(tester, find.byTooltip('Pause'));
      final elapsed = current(tester).elapsed;
      expect(elapsed, greaterThanOrEqualTo(3));
      await swipe(tester, 95, key);
      expect(current(tester).elapsed, elapsed);
      expect(current(tester).paused, isTrue);
      await swipe(tester, 295, key);
      expect(find.text('Start workout'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'sheet drag cancellation holds the clock until dismissal and an interruption requires explicit resume',
    (tester) async {
      final key = await launchInterval(tester, const TimerWork());
      await pressGym(tester, find.byTooltip('Preferences'));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      final handle = tester.getTopLeft(sheet) + const Offset(196, 7);
      await frame(tester, key, 'sheet');
      final drag = await tester.startGesture(handle);
      await drag.moveBy(const Offset(0, 36));
      await tester.pump(const Duration(milliseconds: 400));
      await drag.up();
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      final frozen = current(tester).elapsed;
      await tester.pump(const Duration(seconds: 5));
      expect(current(tester).elapsed, frozen);
      await tester.dragFrom(handle, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(current(tester).elapsed, greaterThan(frozen));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      final before = current(tester).elapsed;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 4));
      expect(current(tester).paused, isTrue);
      expect(current(tester).elapsed, before);
      await pressGym(tester, find.byTooltip('Resume'));
      await tester.pump(const Duration(seconds: 2));
      expect(current(tester).elapsed, greaterThan(before));
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: ios,
  );
  testWidgets(
    'editing a count accepts only one through thirty two with a compact keyboard',
    (tester) async {
      await launchInterval(
        tester,
        const TimerEditor(),
        brightness: Brightness.light,
      );
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      await pressGym(tester, find.text('Sets per cycle'));
      await tester.enterText(find.byType(TextFormField), '27');
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(196, 7),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(find.text('27'), findsNothing);
      await pressGym(tester, find.text('Sets per cycle'));
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      for (final text in ['0', '33', '-1', '2.5', '32']) {
        await tester.enterText(find.byType(TextFormField), text);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(sheet, text == '32' ? findsNothing : findsOneWidget);
      }
      expect(find.text('32'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets(
    'scrolling compact workout statistics keeps actions and title reachable',
    (tester) async {
      await launchInterval(tester, const TimerPause());
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final header = find.byTooltip('Preferences'),
          footer = find.byTooltip('Resume'),
          body = find.byType(ClockFaceWidget);
      final top = tester.getRect(header),
          bottom = tester.getRect(footer),
          origin = tester.getRect(body);
      await tester.dragFrom(const Offset(165, 280), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(tester.getRect(body).top, lessThan(origin.top));
      expect(footer.hitTestable(), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets('sports selections crossfade and track the final rapid tap', (
    tester,
  ) async {
    await launchInterval(tester, const TimerSports());
    final choice = find.widgetWithText(SportChoiceWidget, 'Boxing');
    await tester.tap(choice);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 45));
    expect(
      find.descendant(of: choice, matching: find.byType(Icon)),
      findsAtLeastNWidgets(2),
    );
    expect(tester.widget<SportChoiceWidget>(choice).selected, isTrue);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(tester.widget<SportChoiceWidget>(choice).selected, isFalse);
  }, variant: ios);
  testWidgets(
    'reduced motion settles the sport indicator without interpolation',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchInterval(tester, const TimerSports());
      final choice = find.widgetWithText(SportChoiceWidget, 'Boxing');
      await tester.tap(choice);
      await tester.pump();
      expect(
        tester
            .widget<AnimatedSwitcher>(
              find.descendant(
                of: choice,
                matching: find.byType(AnimatedSwitcher),
              ),
            )
            .duration,
        Duration.zero,
      );
    },
  );
  testWidgets('Watch preview long press holds time until resume', (
    tester,
  ) async {
    await launchInterval(tester, const WatchWork());
    await tester.longPress(find.text('00:12'));
    await tester.pumpAndSettle();
    IntervalRun watch() =>
        tester.widget<WatchPreviewWidget>(find.byType(WatchPreviewWidget)).run;
    final before = watch().elapsed;
    await tester.pump(const Duration(seconds: 4));
    expect(watch().elapsed, before);
    await pressGym(tester, find.byIcon(Icons.play_arrow_outlined));
    await tester.pump(const Duration(seconds: 2));
    expect(watch().elapsed, greaterThan(before));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
