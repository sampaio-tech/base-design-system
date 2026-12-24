import 'dart:io';
import 'dart:ui' as ui;
import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/main.dart' as app;
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/profile_widget.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> frame(WidgetTester tester, GlobalKey key, String name) async {
  final folder = Platform.environment['MOTION_CAPTURE'];
  if (folder == null) return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$folder/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> configurePhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(top: 62, bottom: 34);
  addTearDown(() {
    tester.view.reset();
  });
  await tester.runAsync(() async {
    for (final family in [
      'UberMove-Bold',
      'UberMoveText-Regular',
      'UberMoveText-Medium',
      'UberMoveText-Bold',
    ]) {
      final weight = family.endsWith('Bold') ? 'Bold' : 'Regular';
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'))).load();
    }
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
}

Future<void> swipe(WidgetTester tester, double distance, GlobalKey key) async {
  final drag = await tester.startGesture(const Offset(3, 350));
  await drag.moveBy(const Offset(25, 0));
  await tester.pump();
  await drag.moveBy(Offset(distance, 0));
  await tester.pump(const Duration(milliseconds: 80));
  if (distance < 150) await frame(tester, key, 'swipe');
  await tester.pump(const Duration(milliseconds: 300));
  await drag.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'compact large text editor scrolls above keyboard and saves',
    (tester) async {
      await configurePhone(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const app.ExampleApplicationWidget(journey: Profile(10)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lucas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lucas'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 264);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      final field = find.byType(TextFormField);
      await tester.enterText(field, 'Ari');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('OK'));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('OK')).dy, lessThan(304));
      await tester.tap(find.text('OK'));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Ari'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('benefit pictograms share one localized label with their text', (
    tester,
  ) async {
    await configurePhone(tester);
    for (final (concept, label) in const [
      (Fitness(), 'Plano de refeições'),
      (Camera(), 'Análise por foto'),
    ]) {
      await tester.pumpWidget(
        app.ExampleApplicationWidget(
          key: ValueKey(label),
          journey: const Benefits(),
          concept: concept,
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });

  testWidgets(
    'iOS goal announces the checked and selected radio after every change',
    (tester) async {
      await configurePhone(tester);

      await tester.pumpWidget(
        const app.ExampleApplicationWidget(
          journey: Profile(6),
          locale: Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      final first = find.bySemanticsLabel('Perder peso');
      final second = find.bySemanticsLabel('Manter o peso');
      for (final target in [first, second]) {
        expect(
          tester.getSemantics(target),
          isSemantics(
            isChecked: false,
            isSelected: false,
            isInMutuallyExclusiveGroup: true,
            hasTapAction: true,
          ),
        );
        await tester.tap(target);
        await tester.pump();
        expect(
          tester.getSemantics(target),
          isSemantics(
            isChecked: true,
            isSelected: true,
            isInMutuallyExclusiveGroup: true,
            hasTapAction: true,
          ),
        );
        await tester.pumpAndSettle();
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
  testWidgets(
    'short iOS editor respects keyboard, exposes actions and dismisses by pulling',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const app.ExampleApplicationWidget(
            journey: Profile(10),
            locale: Locale('pt'),
            initialBrightness: Brightness.dark,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lucas'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BaseAdaptiveSheetWidget);
      expect(tester.getSize(sheet).height, inInclusiveRange(285, 335));
      await frame(tester, key, 'editor');
      await tester.enterText(find.byType(TextFormField), 'Ari');
      tester.view.viewInsets = const FakeViewPadding(bottom: 343);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('Cancelar')).dy, lessThan(531));
      expect(tester.getTopLeft(sheet).dy, greaterThanOrEqualTo(62));
      await frame(tester, key, 'inset');
      tester.view.resetViewInsets();
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getTopLeft(sheet) + const Offset(201, 7),
        const Offset(0, 250),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('Lucas'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS gallery pushes, cancels and completes an interactive return',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const app.ExampleApplicationWidget(
            showFlows: true,
            locale: Locale('pt'),
            initialBrightness: Brightness.dark,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('MacroSecret/start/0')));
      await tester.pumpAndSettle();
      await frame(tester, key, 'welcome');
      final button = find.byType(FilledButton);
      final touch = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await frame(tester, key, 'press');
      await touch.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      final field = find.byType(TextField);
      final x = tester.getTopLeft(field).dx;
      expect(x, inExclusiveRange(20, 402));
      await frame(tester, key, 'push');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await frame(tester, key, 'name');
      await tester.enterText(field, 'Ari');
      await tester.pumpAndSettle();
      await swipe(tester, 110, key);
      expect(find.text('Ari'), findsOneWidget);
      await swipe(tester, 300, key);
      expect(field, findsNothing);
      expect(find.text('Começar'), findsOneWidget);
      await tester.tap(find.text('Já tenho uma conta'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 170));
      await frame(tester, key, 'opening');
      await tester.pumpAndSettle();
      expect(find.byType(JourneyNoticeWidget), findsOneWidget);
      await frame(tester, key, 'sheet');
      final top = tester.getTopLeft(find.byType(BaseAdaptiveSheetWidget)).dy;
      await tester.timedDragFrom(
        Offset(200, top + 14),
        const Offset(0, 70),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(find.byType(JourneyNoticeWidget), findsOneWidget);
      await tester.timedDragFrom(
        Offset(200, top + 14),
        const Offset(0, 600),
        const Duration(milliseconds: 480),
      );
      await tester.pumpAndSettle();
      expect(find.byType(JourneyNoticeWidget), findsNothing);
      expect(find.text('Começar'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
  testWidgets(
    'profile gesture stays within its stack and preserves choices',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const app.ExampleApplicationWidget(
            journey: Profile(6),
            locale: Locale('pt'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final option = find.byType(OptionWidget).first;
      await tester.tap(option);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await frame(tester, key, 'option');
      await tester.pumpAndSettle();
      expect(tester.widget<OptionWidget>(option).selected, isTrue);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await swipe(tester, 300, key);
      expect(tester.widget<OptionWidget>(option).selected, isTrue);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.widget<OptionWidget>(option).selected, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
  testWidgets(
    'preferences change in place and keep both bars pinned',
    (tester) async {
      await configurePhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const app.ExampleApplicationWidget(
            journey: Profile(9),
            locale: Locale('pt'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final toggle = find.byType(Switch).first;
      final old = tester.widget<Switch>(toggle).value;
      await frame(tester, key, 'preferences');
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      await frame(tester, key, 'toggle');
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggle).value, !old);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await frame(tester, key, 'small');
      final action = find.byType(FilledButton);
      final back = find.byType(BackButton);
      final start = tester.getRect(action), head = tester.getRect(back);
      final y = tester.getTopLeft(toggle).dy;
      await tester.dragFrom(const Offset(140, 320), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(toggle).dy, lessThan(y));
      expect(tester.getRect(action), start);
      expect(tester.getRect(back), head);
      await frame(tester, key, 'compact');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS edit sheet discards cancelled changes and saves submitted text',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        const app.ExampleApplicationWidget(journey: Profile(10)),
      );
      await tester.pumpAndSettle();
      final name = find.text('Lucas');
      await tester.tap(name);
      await tester.pumpAndSettle();
      final field = find.byType(TextFormField);
      await tester.enterText(field, 'Ari');
      await tester.tap(
        find.text(
          MaterialLocalizations.of(tester.element(field)).cancelButtonLabel,
        ),
      );
      await tester.pumpAndSettle();
      expect(name, findsOneWidget);
      await tester.tap(name);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Ari');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Ari'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
  testWidgets(
    'launches the Portuguese flows entry and returns to the gallery',
    (tester) async {
      await configurePhone(tester);
      await tester.runAsync(app.main);
      await tester.pumpAndSettle();
      final welcome = find.byKey(const ValueKey('MacroSecret/start/0'));
      await tester.tap(welcome);
      await tester.pumpAndSettle();
      expect(find.text('Começar'), findsOneWidget);
      await swipe(tester, 300, GlobalKey());
      expect(welcome.hitTestable(), findsOneWidget);
    },
    skip:
        !const bool.fromEnvironment('FLOWS') ||
        !const bool.fromEnvironment('PORTUGUESE'),
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
