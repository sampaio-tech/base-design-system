import 'package:base_design_system_example/gym/gym_stage.dart';
import 'package:base_design_system_example/gym/measurement_series.dart';
import 'package:base_design_system_example/gym/report_chart_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'gym_flow_test.dart' show pressGym;
import 'journey_motion_test.dart' show configurePhone;

ReportChartWidget chart(WidgetTester tester) =>
    tester.widget<ReportChartWidget>(find.byType(ReportChartWidget));

Finder get saveButton => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(FilledButton),
);

void main() {
  test(
    'Only finite decimal weights inside the original bounds are recorded',
    () {
      expect(MeasurementSeries.parse('0,1'), .1);
      expect(MeasurementSeries.parse('.5'), .5);
      expect(MeasurementSeries.parse(' 999.99 '), 999.99);
      for (final input in [
        '',
        '0',
        '0.09',
        '-1',
        '1000',
        '7.2,1',
        '1e2',
        'NaN',
        'Infinity',
      ]) {
        expect(MeasurementSeries.parse(input), isNull, reason: input);
      }
      const empty = MeasurementSeries();
      expect(empty.points, isEmpty);
      for (final value in [.09, 1000.0, double.infinity, double.nan]) {
        expect(() => empty.append(value), throwsArgumentError);
      }
    },
  );

  test('Equal and repeated readings stay level across the entire range', () {
    for (final value in [.1, 72.4, 86.25, 999.99]) {
      final single = const MeasurementSeries().append(value);
      final pair = single.append(value);
      expect(single.points, [.5]);
      expect(pair.points, [.5, .5]);
      expect(pair.kilograms, [value, value]);
      expect(() => pair.kilograms.clear(), throwsUnsupportedError);
    }
  });

  test(
    'The scale preserves relative distances without clipping or sorting',
    () {
      final series = const MeasurementSeries()
          .append(80)
          .append(81)
          .append(84)
          .append(82)
          .append(80);
      expect(series.points, [
        closeTo(.1, 1e-9),
        closeTo(.3, 1e-9),
        closeTo(.9, 1e-9),
        closeTo(.5, 1e-9),
        closeTo(.1, 1e-9),
      ]);
    },
  );

  testWidgets(
    'History keeps saves but ignores cancel, back and duplicate submit',
    (tester) async {
      await configurePhone(tester);
      await tester.pumpWidget(
        ExampleApplicationWidget(
          gymStart: const GymProgress().position,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      await pressGym(tester, find.text('Body measurements'));
      await pressGym(tester, find.text('Add measurement'));
      final field = find.byType(TextField);
      await tester.enterText(field, '86.25');
      await tester.pump();
      final submit = tester.widget<FilledButton>(saveButton).onPressed!;
      await tester.tap(saveButton);
      submit();
      await tester.pumpAndSettle();
      expect(chart(tester).values, [.5]);
      for (final cancel in [true, false]) {
        await pressGym(tester, find.byTooltip('Add measurement'));
        await tester.enterText(field, '54');
        await tester.pump();
        if (cancel) {
          await pressGym(
            tester,
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextButton),
            ),
          );
        } else {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
        expect(field, findsNothing);
        expect(chart(tester).values, [.5]);
      }
      for (final input in ['87.25', '85.25']) {
        await pressGym(tester, find.text('Add measurement'));
        await tester.enterText(field, input);
        await tester.pump();
        await pressGym(tester, saveButton);
      }
      await pressGym(tester, find.byType(BackButton));
      await pressGym(tester, find.text('Body measurements'));
      expect(chart(tester).values, [.5, .9, .1]);
      expect(chart(tester).labels, ['#1', '#3']);
      expect(find.text('Min. 85.25 kg · Max. 87.25 kg'), findsOneWidget);
      expect(find.text('85.25 kg'), findsNWidgets(2));
      expect(find.text('86.25 kg'), findsOneWidget);
      expect(find.text('87.25 kg'), findsOneWidget);
    },
  );

  for (final language in ['pt', 'en']) {
    final portuguese = language == 'pt';
    final add = portuguese ? 'Adicionar medida' : 'Add measurement';
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 1.4]) {
        testWidgets(
          'Local measurement plot $language $brightness $scale',
          (tester) async {
            await configurePhone(tester);
            final compact = scale > 1;
            tester.view.physicalSize = compact
                ? const Size(320, 568)
                : const Size(390, 844);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                FakeAccessibilityFeatures(disableAnimations: compact);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            await tester.pumpWidget(
              ExampleApplicationWidget(
                gymStart: const GymMeasurements().position,
                initialBrightness: brightness,
                locale: Locale(language),
              ),
            );
            await tester.pumpAndSettle();
            expect(chart(tester).values, [.86, .91, .96, .97, 1]);
            expect(
              chart(tester).description,
              contains(portuguese ? 'Exemplo' : 'Sample'),
            );
            final header = find.byWidgetPredicate(
              (widget) => widget is IconButton && widget.tooltip == add,
            );
            final footer = find.text(add);
            final bounds = tester.getRect(footer);
            expect(
              tester.getSize(header).shortestSide,
              greaterThanOrEqualTo(48),
            );
            await pressGym(tester, header);
            final field = find.byType(TextField);
            await tester.enterText(field, '1000');
            await tester.pump();
            expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);
            await tester.enterText(field, '72,4');
            await tester.pump();
            expect(tester.getSize(saveButton).height, greaterThanOrEqualTo(48));
            await pressGym(tester, saveButton);
            expect(chart(tester).values, [.5]);
            expect(chart(tester).labels, ['#1']);
            await pressGym(tester, footer);
            await tester.enterText(field, '72.4');
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await tester.pumpAndSettle();
            expect(chart(tester).values, [.5, .5]);
            expect(chart(tester).labels, ['#1', '#2']);
            final summary = portuguese
                ? 'Registro 1: 72,4 kg. Registro 2: 72,4 kg'
                : 'Entry 1: 72.4 kg. Entry 2: 72.4 kg';
            expect(chart(tester).description, endsWith(summary));
            await tester.ensureVisible(find.byType(ReportChartWidget));
            await tester.pumpAndSettle();
            expect(
              find.bySemanticsLabel(RegExp(RegExp.escape(summary))),
              findsOneWidget,
            );
            final second = find.text(portuguese ? 'Registro 2' : 'Entry 2');
            final first = find.text(portuguese ? 'Registro 1' : 'Entry 1');
            expect(
              tester.getTopLeft(second).dy,
              lessThan(tester.getTopLeft(first).dy),
            );
            await tester.ensureVisible(
              find.text(portuguese ? '5 de junho' : 'June 5'),
            );
            await tester.pumpAndSettle();
            expect(tester.getRect(footer), bounds);
            expect(tester.takeException(), isNull);
          },
          variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        );
      }
    }
  }
}
