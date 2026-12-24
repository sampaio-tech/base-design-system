import 'dart:io';
import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/training_sets_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_motion_test.dart' show configurePhone, frame, swipe;

Future<GlobalKey> launchGym(
  WidgetTester tester,
  GymStage stage, {
  Brightness brightness = Brightness.dark,
}) async {
  await configurePhone(tester);
  final key = GlobalKey();
  final folder = Platform.environment['GYM_MEDIA'];
  final image = folder == null
      ? null
      : MemoryImage(File('$folder/curl.jpg').readAsBytesSync());
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ExampleApplicationWidget(
        gymStart: stage.position,
        workoutPhotos: WorkoutPhotos(curl: image),
        initialBrightness: brightness,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (image != null) {
    await tester.runAsync(() => precacheImage(image, key.currentContext!));
    await tester.pumpAndSettle();
  }
  return key;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  testWidgets('iOS plan pushes and swipes while maintaining selected goal', (
    tester,
  ) async {
    final key = await launchGym(tester, const GymGoal());
    final goal = find.text('Gain strength');
    await tester.tap(goal);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 55));
    expect(
      tester.getSemantics(goal),
      isSemantics(
        isChecked: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    await frame(tester, key, 'choice');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    final challenge = find.text('Lack of motivation');
    expect(tester.getTopLeft(challenge).dx, inExclusiveRange(62, 402));
    await frame(tester, key, 'forward');
    await tester.pumpAndSettle();
    await swipe(tester, 95, key);
    expect(challenge, findsOneWidget);
    await swipe(tester, 295, key);
    expect(
      tester.getSemantics(goal),
      isSemantics(isChecked: true, isSelected: true),
    );
  }, variant: ios);
  testWidgets(
    'workout pull cancels changes and an edge swipe restores working sets',
    (tester) async {
      final key = await launchGym(
        tester,
        const GymExercise(),
        brightness: Brightness.light,
      );
      await tester.tap(find.text('90 s'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(tester.getSize(sheet).height, inInclusiveRange(420, 470));
      expect(
        tester.getSemantics(find.text('90 s').last),
        isSemantics(isSelected: true),
      );
      await frame(tester, key, 'sheet');
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(200, 8),
        const Offset(0, 370),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('90 s'), findsOneWidget);
      await tester.tap(find.text('Finish set'));
      await tester.pumpAndSettle();
      expect(find.byType(GymTimerWidget), findsOneWidget);
      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Resume')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await swipe(tester, 290, key);
      expect(find.byType(GymSetsWidget), findsOneWidget);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).at(1)).value,
        isTrue,
      );
    },
    variant: ios,
  );
  testWidgets(
    'compact keyboard search preserves app bar and plan controls remain pinned while scrolling',
    (tester) async {
      final key = await launchGym(tester, const GymCatalog());
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final header = find.byType(BaseActionBarWidget);
      final top = tester.getTopLeft(header);
      await tester.enterText(find.byType(TextField), 'curl');
      tester.view.viewInsets = const FakeViewPadding(bottom: 214);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(header), top);
      expect(find.text('Biceps curl'), findsOneWidget);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Biceps curl'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Biceps curl'));
      await tester.pumpAndSettle();
      final footer = find.byType(BaseStepActionsWidget);
      final action = tester.getRect(footer), head = tester.getRect(header);
      final start = tester.getTopLeft(find.text('Working sets'));
      await tester.dragFrom(const Offset(170, 280), const Offset(0, -260));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Working sets')).dy,
        lessThan(start.dy),
      );
      expect(tester.getRect(header), head);
      expect(tester.getRect(footer), action);
      await frame(tester, key, 'compact');
    },
    variant: ios,
  );
}
