import 'package:base_design_system_example/health/health_data.dart';
import 'package:base_design_system_example/health/health_flow_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'health_flow_test.dart' show prepareHealth, openHealth, pressHealth;
import 'health_registration_test.dart' show sessionOf;

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  test(
    'Active days are unique, immutable and grouped by local calendar week',
    () {
      final initial = HealthSession.seed();
      final history = initial.activity;
      expect(history.monday, DateTime(2025, 6, 2));
      expect(history.selected, DateTime(2025, 6, 7));
      expect(history.progress, 5);
      expect(history.earned, isFalse);
      final saturday = history.confirm(HealthWorkout.outdoor);
      expect(history.progress, 5);
      expect(saturday.progress, 6);
      expect(saturday.confirm(HealthWorkout.featured.first), same(saturday));
      final sunday = saturday.select(DateTime(2025, 6, 8, 23, 59));
      final completed = sunday.confirm(HealthWorkout.featured.last);
      expect(completed.progress, 7);
      expect(completed.unlocked, isTrue);
      expect(completed.earned, isTrue);
      expect(completed.shift(-1).progress, 0);
      expect(completed.shift(1).progress, 0);
      final next = completed.select(DateTime(2025, 6, 9));
      expect(next.unlocked, isFalse);
      expect(next.earned, isTrue);
      final logged = next.confirm(HealthWorkout.outdoor);
      expect(logged.progress, 1);
      expect(logged.shift(-1).progress, 7);
      expect(logged.completed.clear, throwsUnsupportedError);
      final updated = initial.withActivity(logged);
      expect(updated.journal, same(initial.journal));
      expect(updated.total.calories, 570);
      expect(updated.select(DateTime(2024, 12, 31)).activity, same(logged));
      expect(updated.save(initial.journal).activity, same(logged));
      expect(HealthSession.seed().activity.progress, 5);
    },
  );

  test('Action labels and highlighted date have sufficient contrast', () {
    for (final dark in [false, true]) {
      final palette = HealthPalette(dark);
      for (final (foreground, background) in [
        (palette.action, palette.onAction),
        (palette.ink, palette.surface),
      ]) {
        final a = foreground.computeLuminance() + .05;
        final b = background.computeLuminance() + .05;
        expect(a > b ? a / b : b / a, greaterThan(4.5));
      }
    }
  });

  testWidgets(
    'Home opens both tabs and only confirmed days unlock the weekly medal',
    (tester) async {
      await prepareHealth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(showFlows: true, locale: Locale('pt')),
      );
      await tester.pumpAndSettle();
      await openHealth(tester, 'saude padrao inicio', '/1');
      await pressHealth(tester, 'tab/1');
      expect(find.byType(HealthLibraryWidget), findsOneWidget);
      await pressHealth(tester, 'start-workout');
      expect(sessionOf(tester).activity.progress, 5);
      await pressGym(tester, find.text('Cancelar'));
      await pressHealth(tester, 'activity-back');
      await pressHealth(tester, 'tab/2');
      expect(find.byType(HealthMedalWidget), findsNWidgets(6));
      await pressHealth(tester, 'open-challenge');
      expect(find.text('5 de 7 dias'), findsOneWidget);
      await pressHealth(tester, 'choose-activity');
      await pressGym(tester, find.text('Corrida leve'));
      final confirm = find.byKey(const ValueKey('health/confirm-activity'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      expect(confirm.hitTestable(), findsOneWidget);
      final confirmPosition = tester.getCenter(confirm);
      await tester.tapAt(confirmPosition);
      await tester.tapAt(confirmPosition);
      await tester.pumpAndSettle();
      expect(find.text('6 de 7 dias'), findsOneWidget);
      expect(sessionOf(tester).activity.completed.length, 6);
      await pressHealth(tester, 'presentation');
      await pressGym(tester, find.byTooltip('Alternar tema'));
      expect(
        tester
            .widget<HealthChallengeWidget>(find.byType(HealthChallengeWidget))
            .vivid,
        isTrue,
      );
      expect(sessionOf(tester).activity.progress, 6);
      await pressHealth(tester, 'activity-option');
      expect(sessionOf(tester).activity.favorite, isTrue);
      await pressHealth(tester, 'activity-day/6');
      await pressHealth(tester, 'choose-activity');
      await pressHealth(tester, 'start-workout');
      await pressHealth(tester, 'confirm-activity');
      expect(find.text('7 de 7 dias'), findsOneWidget);
      expect(find.text('Medalha conquistada'), findsOneWidget);
      await pressHealth(tester, 'activity-next');
      expect(find.text('0 de 7 dias'), findsOneWidget);
      await pressHealth(tester, 'activity-previous');
      expect(find.text('7 de 7 dias'), findsOneWidget);
      await pressHealth(tester, 'activity-back');
      expect(find.byType(HealthMedalWidget), findsNWidgets(7));
      expect(sessionOf(tester).activity.favorite, isTrue);
      expect(sessionOf(tester).total.calories, 570);
      await pressGym(tester, find.byTooltip('Reiniciar tela de entrada'));
      expect(sessionOf(tester).activity.progress, 5);
      expect(sessionOf(tester).activity.earned, isFalse);
    },
    variant: ios,
  );

  testWidgets('Filters, search and cancel preserve the chosen workout list', (
    tester,
  ) async {
    await prepareHealth(tester);
    await tester.pumpWidget(
      const ExampleApplicationWidget(
        healthStart: (presentation: HealthStandard(), stage: HealthLibrary()),
        locale: Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Strength'));
    expect(find.text('Easy run'), findsNothing);
    await pressGym(tester, find.text('Clear filters'));
    await pressHealth(tester, 'activity-option');
    await tester.enterText(
      find.byKey(const ValueKey('health/workout-search')),
      'RECUPERACAO',
    );
    await tester.pumpAndSettle();
    expect(find.text('Easy run'), findsNothing);
    await pressGym(tester, find.text('Active recovery'));
    await pressGym(tester, find.text('Cancel'));
    expect(find.text('Active recovery'), findsOneWidget);
    expect(find.text('Easy run'), findsNothing);
    expect(sessionOf(tester).activity.progress, 5);
  }, variant: ios);

  testWidgets(
    'Reduced motion and large type retain date semantics and fixed action',
    (tester) async {
      await prepareHealth(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          healthStart: (presentation: HealthIcons(), stage: HealthChallenge()),
          initialBrightness: Brightness.dark,
          locale: Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      final semantics = tester.ensureSemantics();
      try {
        final action = find.byKey(const ValueKey('health/choose-activity'));
        final bounds = tester.getRect(action);
        expect(bounds.height, greaterThanOrEqualTo(48));
        await pressHealth(tester, 'activity-day/6');
        expect(sessionOf(tester).activity.selected, DateTime(2025, 6, 8));
        expect(tester.getRect(action), bounds);
        expect(find.bySemanticsLabel(RegExp('.*No entry')), findsWidgets);
        await pressHealth(tester, 'choose-activity');
        await pressHealth(tester, 'start-workout');
        await pressGym(tester, find.text('Cancel'));
        expect(sessionOf(tester).activity.progress, 5);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
    variant: ios,
  );
}
