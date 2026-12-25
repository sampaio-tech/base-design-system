import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'first_entry_test.dart' show openBreakfast;
import 'journey_index_test.dart' show activate, openIndex;
import 'journey_motion_test.dart' show configurePhone, swipe;

Future<void> turnWheel(WidgetTester tester, int column) async {
  final wheel = find.byType(ListWheelScrollView).at(column);
  await tester.ensureVisible(wheel);
  await tester.pumpAndSettle();
  final gesture = await tester.startGesture(tester.getCenter(wheel));
  await gesture.moveBy(const Offset(0, -22));
  await tester.pump();
  await gesture.moveBy(const Offset(0, -58));
  await tester.pump(const Duration(milliseconds: 300));
  await gesture.moveBy(const Offset(0, -.1));
  await tester.pump(const Duration(milliseconds: 160));
  await gesture.up();
  await tester.pumpAndSettle();
}

void expectMeasurements(WidgetTester tester, int height, int weight) {
  final wheels = tester.widgetList<ListWheelScrollView>(
    find.byType(ListWheelScrollView),
  );
  expect(
    wheels.map(
      (wheel) =>
          (wheel.controller! as FixedExtentScrollController).selectedItem,
    ),
    [height - 60, weight - 20],
  );
}

Future<void> changeBoth(WidgetTester tester) async {
  await turnWheel(tester, 0);
  await turnWheel(tester, 1);
  expectMeasurements(tester, 176, 71);
  await activate(tester, find.text('Imperial'));
  expectMeasurements(tester, 176, 71);
}

void main() {
  testWidgets('Back and Cancel discard both wheels and the unit', (
    tester,
  ) async {
    await openBreakfast(tester, page: 10);
    final row = find.text('175 cm · 70 kg');
    for (final exit in ['Cancel', 'back', 'system']) {
      await activate(tester, row);
      expectMeasurements(tester, 175, 70);
      await changeBoth(tester);
      expect(find.text('69.3 in'), findsOneWidget);
      expect(find.text('156.5 lb'), findsOneWidget);
      if (exit == 'system') {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      } else {
        await activate(
          tester,
          exit == 'back' ? find.byType(BackButton) : find.text('Cancel'),
        );
      }
      expect(row, findsOneWidget);
      expect(find.text('Create profile'), findsOneWidget);
      expect(Focus.of(tester.element(row)).hasFocus, isTrue);
    }
  });

  testWidgets(
    'A cancelled iOS swipe keeps the draft and a full swipe discards it',
    (tester) async {
      await configurePhone(tester);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: const ExampleApplicationWidget(journey: Profile(10)),
        ),
      );
      await tester.pumpAndSettle();
      await activate(tester, find.text('Measurements'));
      await changeBoth(tester);
      await swipe(tester, 52, boundary);
      expectMeasurements(tester, 176, 71);
      expect(find.text('69.3 in'), findsOneWidget);
      await swipe(tester, 300, boundary);
      expect(find.text('175 cm · 70 kg'), findsOneWidget);
      await activate(tester, find.text('Measurements'));
      expectMeasurements(tester, 175, 70);
      expect(find.text('175 cm'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Gallery theme switch preserves the draft and double save returns once',
    (tester) async {
      await openIndex(tester);
      await activate(
        tester,
        find.descendant(
          of: find.byKey(const PageStorageKey('MacroSecret')),
          matching: find.text('All screens'),
        ),
      );
      await activate(
        tester,
        find.byKey(const ValueKey('MacroSecret/screen/9')),
      );
      await activate(tester, find.text('175 cm · 70 kg'));
      await changeBoth(tester);
      await activate(tester, find.byTooltip('Switch theme'));
      expectMeasurements(tester, 176, 71);
      final save = find.text('Save measurements');
      expect(Theme.of(tester.element(save)).brightness, Brightness.dark);
      expect(save.hitTestable(), findsOneWidget);
      final savePosition = tester.getCenter(save);
      await tester.tapAt(savePosition);
      await tester.tapAt(savePosition);
      await tester.pumpAndSettle();
      expect(find.text('Create profile'), findsOneWidget);
      await activate(tester, find.text('69.3 in · 156.5 lb'));
      expectMeasurements(tester, 176, 71);
      await activate(tester, find.text('Metric'));
      await activate(tester, find.text('Cancel'));
      expect(find.text('69.3 in · 156.5 lb'), findsOneWidget);
      await activate(tester, find.text('Measurements'));
      await activate(tester, find.text('Metric'));
      await activate(tester, save);
      expect(find.text('176 cm · 71 kg'), findsOneWidget);
      expect(find.text('Lucas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final portuguese in [true, false]) {
    testWidgets(
      'Compact reduced motion keeps editor controls reachable pt=$portuguese',
      (tester) async {
        await openBreakfast(
          tester,
          page: 10,
          portuguese: portuguese,
          compact: true,
          brightness: portuguese ? Brightness.dark : Brightness.light,
        );
        await activate(tester, find.text('175 cm · 70 kg'));
        final save = find.text(
          portuguese ? 'Salvar medidas' : 'Save measurements',
        );
        final back = find.byType(BackButton);
        final header = tester.getTopLeft(back);
        final footer = tester.getTopLeft(save);
        final firstWheel = find.byType(ListWheelScrollView).first;
        final before = tester.getTopLeft(firstWheel);
        await changeBoth(tester);
        await tester.ensureVisible(firstWheel);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(firstWheel).dy, lessThan(before.dy));
        expect(tester.getTopLeft(back), header);
        expect(tester.getTopLeft(save), footer);
        expect(save.hitTestable(), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp(portuguese ? 'Altura' : 'Height')),
          findsWidgets,
        );
        await activate(tester, save);
        expect(
          find.text(portuguese ? '69,3 in · 156,5 lb' : '69.3 in · 156.5 lb'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets(
    'Locale change reformats the same draft without conversion drift',
    (tester) async {
      await openBreakfast(tester, page: 10);
      await activate(tester, find.text('Measurements'));
      await changeBoth(tester);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          journey: Profile(10),
          locale: Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      expectMeasurements(tester, 176, 71);
      expect(find.text('156,5 lb'), findsOneWidget);
      await activate(tester, find.text('Métrico'));
      await activate(tester, find.text('Imperial'));
      await activate(tester, find.text('Salvar medidas'));
      expect(find.text('69,3 in · 156,5 lb'), findsOneWidget);
    },
  );

  testWidgets(
    'Normal setup continues to preferences and Cal AI remains separate',
    (tester) async {
      await openBreakfast(tester, page: 8);
      expect(find.text('Save measurements'), findsNothing);
      await turnWheel(tester, 0);
      await activate(tester, find.text('Continue'));
      await activate(tester, find.text('Continue'));
      expect(find.text('176 cm · 70 kg'), findsOneWidget);
      await activate(tester, find.text('176 cm · 70 kg'));
      expectMeasurements(tester, 176, 70);
      await turnWheel(tester, 1);
      await activate(tester, find.text('Cancel'));
      expect(find.text('176 cm · 70 kg'), findsOneWidget);
      await tester.pumpWidget(
        const ExampleApplicationWidget(
          key: ValueKey('camera-control'),
          concept: Camera(),
          journey: Profile(5),
        ),
      );
      await tester.pumpAndSettle();
      expectMeasurements(tester, 175, 70);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Save measurements'), findsNothing);
    },
  );
}
