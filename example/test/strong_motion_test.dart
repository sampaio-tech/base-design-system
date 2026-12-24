import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;
import 'gym_flow_test.dart' show pressGym;

Future<GlobalKey> launchStrong(
  WidgetTester tester,
  StrongStage initial, {
  Brightness brightness = Brightness.dark,
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        strongStart: initial,
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  testWidgets(
    'library reaches the last exercise with pinned bars and preserves search across interactive back',
    (tester) async {
      final key = await launchStrong(tester, const StrongLibrary());
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      final head = find.byType(BaseActionBarWidget),
          dock = find.byType(TrainingTabsWidget);
      final top = tester.getRect(head), bottom = tester.getRect(dock);
      final row = find.ancestor(
        of: find.text('Lat pulldown'),
        matching: find.byType(WorkoutRowWidget),
      );
      final previous = tester.getRect(row);
      await tester.dragFrom(const Offset(170, 385), const Offset(0, -345));
      await tester.pumpAndSettle();
      expect(tester.getRect(row).bottom, lessThan(previous.bottom));
      expect(tester.getRect(row).bottom, lessThanOrEqualTo(bottom.top));
      expect(tester.getRect(head), top);
      expect(tester.getRect(dock), bottom);
      await frame(tester, key, 'catalog');
      await tester.dragFrom(const Offset(170, 155), const Offset(0, 320));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(402, 874);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'row');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bent-over row'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      await frame(tester, key, 'forward');
      expect(tester.getTopLeft(find.text('Charts')).dx, greaterThan(302));
      await tester.pumpAndSettle();
      await swipe(tester, 95, key);
      expect(find.text('Charts'), findsOneWidget);
      await swipe(tester, 295, key);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'row',
      );
      expect(find.text('Barbell squat'), findsNothing);
    },
    variant: ios,
  );
  testWidgets('exercise selection animates and survives routine back', (
    tester,
  ) async {
    final key = await launchStrong(
      tester,
      const StrongPicker(),
      brightness: Brightness.light,
    );
    final item = find.text('Biceps curl');
    await tester.tap(item);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await frame(tester, key, 'selection');
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(item),
      isSemantics(isSelected: false, hasTapAction: true),
    );
    await pressGym(tester, find.text('Add 2 exercises'));
    await swipe(tester, 295, key);
    expect(tester.getSemantics(item), isSemantics(isSelected: false));
  }, variant: ios);
  testWidgets(
    'tools and numeric sheets dismiss, reject invalid loads and apply edits at large scale',
    (tester) async {
      final key = await launchStrong(tester, const StrongTrain());
      await pressGym(tester, find.byTooltip('Tools'));
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      await frame(tester, key, 'tools');
      await pressGym(tester, find.text('Calculate plates'));
      await pressGym(tester, find.text('60 kg'));
      await tester.enterText(find.byType(TextFormField), '80');
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(200, 7),
        const Offset(0, 290),
      );
      await tester.pumpAndSettle();
      expect(find.text('Use 60 kg'), findsOneWidget);
      await pressGym(tester, find.text('60 kg'));
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      for (final value in ['-1', '70']) {
        await tester.enterText(find.byType(TextFormField), value);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(sheet, value == '70' ? findsNothing : findsOneWidget);
      }
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Use 70 kg'), findsOneWidget);
    },
    variant: ios,
  );
  testWidgets('rest pause, adjustment and swipe keep checked sets', (
    tester,
  ) async {
    final key = await launchStrong(tester, const StrongRoutine());
    await pressGym(tester, find.text('Start workout'));
    await pressGym(tester, find.byType(Checkbox).first);
    await pressGym(tester, find.text('Pause'));
    await pressGym(tester, find.text('+15 s'));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('01:45'), findsOneWidget);
    await pressGym(tester, find.text('Resume'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('01:43'), findsOneWidget);
    await swipe(tester, 295, key);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
    await pressGym(tester, find.text('Finish'));
    await pressGym(tester, find.text('Save workout'));
    expect(find.text('480 kg'), findsOneWidget);
  }, variant: ios);
  testWidgets('reduced motion keeps review position and plan selection', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await launchStrong(tester, const StrongComparison());
    await pressGym(tester, find.text('Monthly'));
    expect(
      tester.getSemantics(find.text('Monthly')),
      isSemantics(isSelected: true),
    );
    await tester.tap(find.text('Subscribe monthly'));
    await tester.pump();
    await tester.pump();
    final review = find.text('Review monthly plan');
    final first = tester.getRect(review);
    await tester.pumpAndSettle();
    expect(tester.getRect(review), first);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Subscribe monthly'), findsOneWidget);
  }, variant: ios);

  testWidgets('tutorial sheet can be pulled down to return to training', (
    tester,
  ) async {
    await launchStrong(tester, const StrongTrain());
    await pressGym(tester, find.text('Start empty workout'));
    final sheet = find.byType(BottomSheet);
    await tester.dragFrom(
      tester.getTopLeft(sheet) + const Offset(190, 7),
      const Offset(0, 280),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start empty workout'), findsOneWidget);
    expect(sheet, findsNothing);
  }, variant: ios);

  for (final reduced in [false, true]) {
    testWidgets(
      'Portuguese gallery handle accepts short and full drags with reduced motion $reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await configurePhone(tester);
        if (reduced) {
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: const ExampleApplicationWidget(
              showFlows: true,
              strongStart: StrongTutorial(),
              locale: Locale('pt'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final handle = find.byKey(const ValueKey('strong/tutorial/handle'));
        final start = tester.getCenter(handle);
        final drag = await tester.startGesture(start);
        await drag.moveBy(const Offset(0, 24));
        await tester.pump();
        await drag.moveBy(const Offset(0, 55));
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.getCenter(handle).dy, greaterThan(start.dy + 30));
        await frame(tester, key, reduced ? 'handle-large' : 'handle');
        await tester.pump(const Duration(milliseconds: 320));
        await drag.up();
        await tester.pumpAndSettle();
        expect(tester.getCenter(handle), start);
        await tester.timedDragFrom(
          start,
          Offset(0, reduced ? 310 : 248),
          const Duration(milliseconds: 500),
        );
        await tester.pumpAndSettle();
        expect(handle, findsNothing);
      },
      variant: ios,
    );
  }
}
