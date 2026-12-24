import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/hevy/community_controls_widget.dart';
import 'package:base_design_system_example/hevy/community_widget.dart';
import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'package:base_design_system_example/hevy/member_activity.dart';
import 'package:base_design_system_example/hevy/member_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'hevy_motion_test.dart' show launchHevy;
import 'journey_motion_test.dart' show frame, swipe;

void main() {
  final platform = TargetPlatformVariant.only(TargetPlatform.iOS);
  final photo = find.byKey(const ValueKey('hevy-post-photo'));
  final field = find.byKey(const ValueKey('hevy-draft'));
  final sheet = find.byType(BaseAdaptiveSheetWidget);
  final send = find.descendant(
    of: find.byType(CommentComposerWidget),
    matching: find.byType(FilledButton),
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'One local reply and the like survive reopening in ${brightness.name}',
      (tester) async {
        final key = await launchHevy(
          tester,
          const HevyFeed(),
          brightness: brightness,
        );
        expect(find.text('12 likes'), findsOneWidget);
        await pressGym(tester, find.byTooltip('Like'));
        expect(find.text('13 likes'), findsOneWidget);
        await pressGym(tester, photo);
        expect(find.byType(CommunityPersonWidget), findsNWidgets(3));
        expect(tester.widget<FilledButton>(send).onPressed, isNull);
        await tester.enterText(field, '   ');
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(send).onPressed, isNull);
        await tester.enterText(field, '  Great work!  ');
        await tester.pumpAndSettle();
        await frame(tester, key, 'hevy-draft-${brightness.name}');
        final submit = tester.widget<FilledButton>(send).onPressed!;
        submit();
        submit();
        await tester.pumpAndSettle();
        expect(find.text('Great work!'), findsOneWidget);
        expect(tester.widget<FilledButton>(send).onPressed, isNull);
        await pressGym(tester, find.byType(BackButton));
        expect(find.text('4 comments'), findsOneWidget);
        expect(find.text('13 likes'), findsOneWidget);
        await pressGym(tester, find.text('4 comments'));
        expect(find.byType(CommunityPersonWidget), findsNWidgets(4));
        expect(find.text('Great work!'), findsOneWidget);
        expect(tester.widget<TextField>(field).controller!.text, isEmpty);
        await pressGym(tester, find.byTooltip('Like'));
        await pressGym(tester, find.byType(BackButton));
        expect(find.text('12 likes'), findsOneWidget);
      },
      variant: platform,
    );
  }

  testWidgets(
    'Cancelled back, completed back and reopening keep a private draft',
    (tester) async {
      final key = await launchHevy(tester, const HevyFeed());
      await pressGym(tester, photo);
      await tester.enterText(field, 'Draft only');
      await tester.pumpAndSettle();
      await swipe(tester, 95, key);
      expect(tester.widget<TextField>(field).controller!.text, 'Draft only');
      await swipe(tester, 295, key);
      expect(find.text('3 comments'), findsOneWidget);
      await pressGym(tester, photo);
      expect(tester.widget<TextField>(field).controller!.text, 'Draft only');
    },
    variant: platform,
  );

  testWidgets(
    'Search, cancel, follow, dismiss and join change only confirmed choices',
    (tester) async {
      await launchHevy(tester, const HevyDiscover());
      final search = find.byType(TextField);
      await tester.enterText(search, '  BRuNo ');
      await tester.pumpAndSettle();
      expect(find.text('Ana Martins'), findsNothing);
      await pressGym(tester, find.text('Bruno Reis'));
      await pressGym(
        tester,
        find.descendant(of: sheet, matching: find.byType(TextButton)),
      );
      expect(find.text('Following'), findsNothing);
      await pressGym(tester, find.text('Follow'));
      await pressGym(
        tester,
        find.descendant(of: sheet, matching: find.text('Follow')),
      );
      expect(find.text('Following'), findsOneWidget);
      await pressGym(tester, find.text('View group'));
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(190, 8),
        const Offset(0, 320),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('18 participants'), findsOneWidget);
      await pressGym(tester, find.text('View group'));
      await pressGym(tester, find.text('Join'));
      expect(find.text('19 participants'), findsOneWidget);
      await pressGym(tester, find.text('View group'));
      await pressGym(
        tester,
        find.descendant(of: sheet, matching: find.byType(TextButton)),
      );
      expect(find.text('19 participants'), findsOneWidget);
    },
    variant: platform,
  );

  testWidgets(
    'Compact keyboard keeps the draft and accessible send above the inset',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchHevy(tester, const HevyComments());
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Draft');
      final controller = tester.widget<TextField>(field).controller!;
      controller.selection = const TextSelection.collapsed(offset: 2);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      final header = find.byType(BaseActionBarWidget);
      final top = tester.getRect(header);
      final bottom = tester.getRect(send);
      expect(bottom.bottom, lessThanOrEqualTo(358));
      expect(bottom.height, greaterThanOrEqualTo(48));
      expect(
        tester.widget<FilledButton>(send).style!.animationDuration,
        Duration.zero,
      );
      expect(
        tester.getSemantics(send),
        isSemantics(hasTapAction: true, isEnabled: true),
      );
      expect(controller.selection.baseOffset, 2);
      await tester.ensureVisible(find.byType(CommunityPersonWidget).last);
      await tester.pumpAndSettle();
      expect(tester.getRect(header), top);
      expect(tester.getRect(send), bottom);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(controller.text, 'Draft');
      expect(controller.selection.baseOffset, 2);
      expect(tester.takeException(), isNull);
    },
    variant: platform,
  );

  test(
    'Conversation counts include the opener and preserve localized samples',
    () {
      const copy = PortugueseMemberCopy();
      final entries = workoutConversation(copy, const ['Boa!']);
      expect(entries.map((entry) => entry.text), [
        copy.post,
        copy.question,
        copy.answer,
        'Boa!',
      ]);
      expect(entries.where((entry) => entry.reply).length, 1);
      expect(() => entries.clear(), throwsUnsupportedError);
    },
  );
}
