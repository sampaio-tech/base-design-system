import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show configureGym, pressGym;

Future<void> launch(WidgetTester tester, HevyMember stage) async {
  configureGym(tester);
  await tester.pumpWidget(ExampleApplicationWidget(hevyStart: stage));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('feed keeps likes and local comments while navigating', (
    tester,
  ) async {
    await launch(tester, const HevyFeed());
    await pressGym(tester, find.byTooltip('Like'));
    expect(find.text('13 likes'), findsOneWidget);
    await pressGym(tester, find.text('3 comments'));
    final submit = find.widgetWithText(FilledButton, 'Post comment');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    await tester.enterText(find.byType(TextField), 'Sample reply');
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Post comment'));
    expect(find.text('Sample reply'), findsOneWidget);
    await pressGym(tester, find.byType(BackButton));
    expect(find.text('4 comments'), findsOneWidget);
    await pressGym(tester, find.text('Discover'));
    await tester.enterText(find.byType(TextField), 'Bruno');
    await tester.pump();
    expect(find.text('Ana Martins'), findsNothing);
    await pressGym(tester, find.text('Bruno Reis'));
    await pressGym(
      tester,
      find.descendant(
        of: find.byType(BaseAdaptiveSheetWidget),
        matching: find.text('Follow'),
      ),
    );
    await pressGym(tester, find.text('View group'));
    await pressGym(tester, find.text('Join'));
    expect(find.text('19 participants'), findsOneWidget);
  });
  testWidgets(
    'routine starts unchecked, rest can pause and saving uses completed work',
    (tester) async {
      await launch(tester, const HevyTrain());
      await pressGym(tester, find.text('Upper A'));
      await pressGym(tester, find.text('Start routine'));
      expect(find.text('0 sets · 0 kg'), findsOneWidget);
      await pressGym(tester, find.byType(Checkbox).first);
      await pressGym(tester, find.text('Pause'));
      await pressGym(tester, find.text('+15 s'));
      final paused = find.textContaining(RegExp(r'^\d\d:\d\d$'));
      final initial = tester.widget<Text>(paused).data;
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(initial!), findsOneWidget);
      await pressGym(tester, find.text('Skip rest'));
      expect(find.text('1 sets · 480 kg'), findsOneWidget);
      await pressGym(tester, find.text('Finish'));
      expect(find.text('480 kg'), findsOneWidget);
      await pressGym(tester, find.text('Save privately'));
      await pressGym(tester, find.text('OK'));
      expect(find.textContaining('16 workouts'), findsOneWidget);
    },
  );
  testWidgets('plan choice persists through review, no external purchase', (
    tester,
  ) async {
    await launch(tester, const HevyQuestions());
    await pressGym(tester, find.text('How do I cancel?'));
    expect(find.textContaining('Manage your subscription'), findsOneWidget);
    await pressGym(tester, find.text('View plans'));
    await pressGym(tester, find.text('Monthly'));
    await pressGym(tester, find.text('Subscribe monthly'));
    expect(find.text('Review monthly plan'), findsOneWidget);
    await pressGym(tester, find.text('Change plan'));
    await pressGym(tester, find.text('Lifetime'));
    await pressGym(tester, find.text('Get lifetime access'));
    await pressGym(tester, find.text('Get lifetime access'));
    expect(find.textContaining('No purchase'), findsOneWidget);
    await pressGym(tester, find.text('OK'));
  });
  testWidgets('new measurements persist locally and validate input', (
    tester,
  ) async {
    await launch(tester, const HevyProfile());
    await pressGym(tester, find.text('Measurements'));
    await pressGym(tester, find.text('New measurement'));
    await tester.enterText(find.byType(TextField), '-1');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), '71.8');
    await tester.pump();
    await pressGym(tester, find.byType(FilledButton).last);
    expect(find.text('71.8 kg'), findsOneWidget);
    await pressGym(tester, find.byType(BackButton));
    await pressGym(tester, find.text('Measurements'));
    expect(find.text('71.8 kg'), findsOneWidget);
  });
  testWidgets('home filter opens a routine and duplicate is retained', (
    tester,
  ) async {
    await launch(tester, const HevyExplore());
    await pressGym(tester, find.text('Home').first);
    expect(find.text('Barbell strength'), findsNothing);
    await tester.tapAt(tester.getCenter(find.text('No equipment')));
    await tester.pumpAndSettle();
    await pressGym(tester, find.text('Duplicate routine'));
    expect(find.text('No equipment (copy)'), findsOneWidget);
  });
}
