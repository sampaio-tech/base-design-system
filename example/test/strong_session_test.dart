import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/strong/strong_session_widget.dart';
import 'package:base_design_system_example/strong/strong_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'strong_motion_test.dart' show launchStrong;

Future<void> changeNumber(
  WidgetTester tester,
  Finder target,
  String value,
) async {
  await pressGym(tester, target);
  await tester.enterText(find.byType(TextFormField), value);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  final platform = TargetPlatformVariant.only(TargetPlatform.iOS);
  for (final brightness in Brightness.values) {
    testWidgets(
      'Edited sets survive a paused interval and save once in ${brightness.name}',
      (tester) async {
        await launchStrong(
          tester,
          const StrongRoutine(),
          brightness: brightness,
        );
        await pressGym(tester, find.text('Start workout'));
        await changeNumber(tester, find.text('60').first, '65');
        await changeNumber(tester, find.text('8').first, '9');
        await pressGym(tester, find.byType(Checkbox).first);
        await pressGym(tester, find.text('Pause'));
        await pressGym(tester, find.text('−15 s'));
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('01:15'), findsOneWidget);
        await pressGym(tester, find.text('+15 s'));
        expect(find.text('01:30'), findsOneWidget);
        await pressGym(tester, find.text('Skip rest'));
        expect(find.text('65'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
        expect(
          tester.widget<Checkbox>(find.byType(Checkbox).first).value,
          isTrue,
        );
        await pressGym(tester, find.text('Finish'));
        expect(find.text('585 kg'), findsOneWidget);
        expect(find.text('+5 kg'), findsNothing);
        final save = find.text('Save workout');
        await tester.tap(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.text('585 kg'), findsOneWidget);
        await pressGym(tester, find.byTooltip('Calendar'));
        final history = tester.widget<Text>(
          find.textContaining('Upper A · 585 kg'),
        );
        expect('Upper A · 585 kg'.allMatches(history.data!).length, 1);
        expect(tester.takeException(), isNull);
      },
      variant: platform,
    );
  }

  testWidgets(
    'Rest ends silently and remains at zero until the user resumes',
    (tester) async {
      await launchStrong(tester, const StrongRest());
      await tester.pump(const Duration(seconds: 62));
      await tester.pumpAndSettle();
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('Rest complete'), findsOneWidget);
      await pressGym(tester, find.text('Resume'));
      expect(find.text('01:30'), findsOneWidget);
      await pressGym(tester, find.text('Skip rest'));
      expect(find.text('5 sets'), findsOneWidget);
      expect(find.text('2,240 kg'), findsOneWidget);
    },
    variant: platform,
  );

  testWidgets(
    'Compact scaled ledger keeps controls fixed with reduced motion',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchStrong(tester, const StrongWorkout());
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final header = find.byType(BaseActionBarWidget);
      final footer = find.byType(StrongSessionActionWidget);
      final top = tester.getRect(header);
      final bottom = tester.getRect(footer);
      final last = find.byType(Checkbox).last;
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(tester.getRect(header), top);
      expect(tester.getRect(footer), bottom);
      expect(tester.getSize(last).height, greaterThanOrEqualTo(48));
      final button = tester.widget<FilledButton>(
        find.descendant(of: footer, matching: find.byType(FilledButton)),
      );
      expect(button.style!.animationDuration, Duration.zero);
      expect(tester.takeException(), isNull);
    },
    variant: platform,
  );
}
