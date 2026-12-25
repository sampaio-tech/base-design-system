import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/training_media_widget.dart';
import 'package:base_design_system_example/hevy/community_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/hevy/member_parts_widget.dart';
import 'package:base_design_system_example/hevy/member_report_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'gym_motion_test.dart' show launchGym;
import 'hevy_motion_test.dart' show launchHevy;
import 'health_flow_test.dart' show prepareHealth;

void expectRestStatus(WidgetTester tester, String title, {bool live = false}) {
  expect(find.text(title), findsOneWidget);
  final status = tester.getSemantics(find.byType(MemberRestStatusWidget));
  expect(status.label, startsWith('$title.'));
  expect(status.flagsCollection.isLiveRegion, live);
  expect(find.byType(PublicationWidget), findsNothing);
  expect(find.byType(WorkoutLedgerWidget), findsNothing);
}

void expectUnchangedWorkout(WidgetTester tester) {
  final ledger = tester.widget<WorkoutLedgerWidget>(
    find.byType(WorkoutLedgerWidget),
  );
  expect(ledger.workout.completed, hasLength(5));
  expect(ledger.workout.entries[1].sets[2].done, isFalse);
  expect(find.byType(PublicationWidget), findsNothing);
  expect(find.byType(MemberRestStatusWidget), findsNothing);
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  testWidgets(
    'rest ends once per period and never advances the set on its own',
    (tester) async {
      await launchHevy(tester, const HevyRest());
      expect(find.text('01:00'), findsOneWidget);
      expect(find.byIcon(Icons.mic), findsNothing);
      expectRestStatus(tester, 'Rest in progress');
      await tester.pump(const Duration(seconds: 45));
      expect(find.text('00:15'), findsOneWidget);
      await tester.tap(find.text('Pause'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('00:15'), findsOneWidget);
      expectRestStatus(tester, 'Rest paused');
      await tester.tap(find.text('Resume'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 14));
      expect(find.text('00:01'), findsOneWidget);
      expectRestStatus(tester, 'Rest in progress');
      expect(
        tester.getSemantics(find.text('00:01')).flagsCollection.isLiveRegion,
        isFalse,
      );
      await tester.pump(const Duration(seconds: 1));
      expectRestStatus(tester, 'Rest complete', live: true);
      await tester.pump();
      expectRestStatus(tester, 'Rest complete');
      await tester.pump(const Duration(seconds: 12));
      expectRestStatus(tester, 'Rest complete');
      expect(find.text('00:00'), findsOneWidget);
      expect(find.textContaining('Set 3 of 3'), findsOneWidget);
      await tester.tap(find.text('Restart'));
      await tester.pump();
      expect(find.text('01:30'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('01:29'), findsOneWidget);
      expectRestStatus(tester, 'Rest in progress');
      await tester.pump(const Duration(seconds: 89));
      expectRestStatus(tester, 'Rest complete', live: true);
      await tester.pump();
      expectRestStatus(tester, 'Rest complete');
      await pressGym(tester, find.byType(WorkoutRowWidget));
      expectUnchangedWorkout(tester);
    },
    variant: ios,
  );

  testWidgets(
    'cancel preserves paused time and subtracting to zero is idempotent',
    (tester) async {
      await launchHevy(tester, const HevyRest());
      await tester.pump(const Duration(seconds: 45));
      await pressGym(tester, find.text('Pause'));
      await pressGym(tester, find.byTooltip('Edit'));
      await tester.enterText(find.byType(TextField), '45');
      await pressGym(
        tester,
        find.textContaining(RegExp(r'^cancel$', caseSensitive: false)),
      );
      expect(find.text('00:15'), findsOneWidget);
      expectRestStatus(tester, 'Rest paused');
      await tester.tap(find.text('−15 s'));
      await tester.pump();
      expectRestStatus(tester, 'Rest complete', live: true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('−15 s'));
      await tester.pump();
      expect(find.text('00:00'), findsOneWidget);
      expectRestStatus(tester, 'Rest complete');
      await pressGym(tester, find.text('+15 s'));
      await tester.pump(const Duration(seconds: 20));
      expect(find.text('00:15'), findsOneWidget);
      expectRestStatus(tester, 'Rest paused');
      await pressGym(tester, find.text('Skip rest'));
      expectUnchangedWorkout(tester);
    },
    variant: ios,
  );

  for (final language in ['pt', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'compact rest supports $language and $brightness with reduced motion',
        (tester) async {
          await prepareHealth(tester);
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await tester.pumpWidget(
            ExampleApplicationWidget(
              hevyStart: const HevyRest(),
              locale: Locale(language),
              initialBrightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          final portuguese = language == 'pt';
          final skip = find.text(portuguese ? 'Pular descanso' : 'Skip rest');
          final bottom = tester.getRect(skip);
          final header = find.byType(BaseActionBarWidget);
          final top = tester.getRect(header);
          expect(
            tester.getSemantics(find.text(portuguese ? 'Pausar' : 'Pause')),
            isSemantics(hasTapAction: true),
          );
          await pressGym(tester, find.text(portuguese ? 'Pausar' : 'Pause'));
          final status = find.byType(MemberRestStatusWidget);
          await tester.ensureVisible(status);
          await tester.pumpAndSettle();
          expectRestStatus(
            tester,
            portuguese ? 'Descanso pausado' : 'Rest paused',
          );
          expect(tester.getBottomLeft(status).dy, lessThan(bottom.top));
          expect(
            tester.getSemantics(find.text(portuguese ? 'Retomar' : 'Resume')),
            isSemantics(hasTapAction: true),
          );
          await pressGym(tester, find.text(portuguese ? 'Retomar' : 'Resume'));
          await tester.pump(const Duration(seconds: 60));
          await tester.ensureVisible(status);
          await tester.pumpAndSettle();
          expectRestStatus(
            tester,
            portuguese ? 'Descanso concluído' : 'Rest complete',
          );
          expect(
            find.text(portuguese ? 'Reiniciar' : 'Restart'),
            findsOneWidget,
          );
          expect(tester.getRect(skip), bottom);
          expect(tester.getRect(header), top);
          expect(
            tester.getSemantics(
              find.text(portuguese ? 'Reiniciar' : 'Restart'),
            ),
            isSemantics(hasTapAction: true),
          );
          expect(tester.getSemantics(skip), isSemantics(hasTapAction: true));
          await pressGym(tester, skip);
          expectUnchangedWorkout(tester);
        },
        variant: ios,
      );
    }
  }

  testWidgets('Gym WP retains its existing zero control without Hevy status', (
    tester,
  ) async {
    await launchGym(tester, const GymRest());
    await tester.pump(const Duration(seconds: 90));
    expect(find.text('00:00'), findsOneWidget);
    expect(find.byType(MemberRestStatusWidget), findsNothing);
    expect(find.text('Restart'), findsNothing);
    await pressGym(tester, find.text('Resume'));
    expect(find.text('01:30'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: ios);
}
