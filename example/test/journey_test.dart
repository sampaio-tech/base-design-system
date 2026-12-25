import 'package:base_design_system_example/journey/concept_widget.dart';
import 'dart:io';
import 'package:base_design_system_example/journey/breakfast_scene_widget.dart';
import 'dart:ui' as ui;
import 'package:base_design_system_example/main.dart' as app;
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('entry validates identity, selects plans and explains trial', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final loader = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
      await loader.load();
      await app.main();
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '@bad..name');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), '@ada');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    for (int page = 4; page <= 11; page++) {
      final button = find.byType(FilledButton);
      if (button.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          button,
          300,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    for (final label in [
      'Use yogurt example',
      'Review entry',
      'Save and open diary',
      'View Premium benefits',
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Monthly plan without a free trial.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Annual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annual'));
    await tester.pumpAndSettle();
    for (int index = 0; index < 2; index++) {
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(index == 0 ? 'Compare plans' : 'Review the 7 free days'),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('On day six'), findsOneWidget);
    if (find.byType(FilledButton).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate 7-day trial'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });
  for (final concept in const <Concept>[Fitness(), Camera(), Menu()]) {
    testWidgets('navigate all steps for ${concept.title}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app.ExampleApplicationWidget(
          concept: concept,
          journey: const Welcome(),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();
      for (int page = 1; page <= 12; page++) {
        final button = find.byType(FilledButton);
        if (button.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            button,
            250,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      if (concept is Menu) {
        expect(find.text('Alimente-se Premium'), findsNothing);
        final benefits = find.text('Ver benefícios Premium');
        await tester.ensureVisible(benefits);
        await tester.pumpAndSettle();
        await tester.tap(benefits);
        await tester.pumpAndSettle();
      }
      expect(find.text('${concept.title} Premium'), findsOneWidget);
    });
  }
  for (final group in ['O', 'P']) {
    testWidgets(
      'render $group through example application',
      (tester) async {
        final directory = Platform.environment['JOURNEY_CAPTURE'];
        if (directory == null) return;
        await tester.runAsync(() async {
          for (final family in ['UberMove', 'UberMoveText']) {
            for (final style
                in family == 'UberMove'
                    ? ['Bold']
                    : ['Regular', 'Medium', 'Bold']) {
              final file = File('$directory/$group$family-$style.ttf');
              if (file.existsSync()) {
                final loader = FontLoader('$family-$style')
                  ..addFont(
                    Future.value(ByteData.sublistView(file.readAsBytesSync())),
                  );
                await loader.load();
              } else {
                final fallback = style == 'Bold' ? 'Bold' : 'Regular';
                await (FontLoader('$family-$style')..addFont(
                      rootBundle.load('assets/fonts/Inter-$fallback.ttf'),
                    ))
                    .load();
              }
            }
          }
          await (FontLoader('Inter')
                ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
                ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
              .load();
          await (FontLoader('RecipeAction')..addFont(
                rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'),
              ))
              .load();
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final path = Platform.environment['JOURNEY_PHOTO'];
        final photograph = path == null
            ? null
            : MemoryImage(File(path).readAsBytesSync());
        for (final brightness in Brightness.values) {
          final steps = group == 'O'
              ? const <JourneyStep>[
                  Welcome(),
                  Name(),
                  Username(),
                  Profile(4),
                  Profile(5),
                  Profile(6),
                  Profile(7),
                  Profile(8),
                  Profile(9),
                  Profile(10),
                  Profile(11),
                  Profile(12),
                ]
              : const <JourneyStep>[Benefits(), Comparison(), Trial()];
          for (final (number, concept) in <Concept>[
            MacroSecret(photograph: photograph),
            const Fitness(),
            Camera(photograph: photograph),
            const Menu(),
          ].indexed) {
            for (final (index, step) in steps.indexed) {
              tester.view.viewInsets = FakeViewPadding(
                bottom: concept is MacroSecret && step is Name ? 254 : 0,
              );
              final key = GlobalKey();
              await tester.pumpWidget(
                RepaintBoundary(
                  key: key,
                  child: app.ExampleApplicationWidget(
                    concept: concept,
                    initialBrightness: brightness,
                    locale: const Locale('pt'),
                    journey: step,
                  ),
                ),
              );
              final image = find.byType(BreakfastPhotographWidget);
              if (photograph != null && image.evaluate().isNotEmpty) {
                final context = tester.element(image);
                await tester.runAsync(() => precacheImage(photograph, context));
              }
              await tester.pumpAndSettle();
              expect(find.byType(BreakfastPlaceholderWidget), findsNothing);
              if (photograph == null) {
                expect(image, findsNothing);
                expect(
                  tester
                      .widgetList<BreakfastSceneWidget>(
                        find.byType(BreakfastSceneWidget),
                      )
                      .every((scene) => scene.photograph == null),
                  isTrue,
                );
              } else if (find
                      .byType(BreakfastSceneWidget)
                      .evaluate()
                      .isNotEmpty ||
                  (concept is MacroSecret &&
                      (step is Welcome || step is Benefits))) {
                expect(image, findsOneWidget);
              }
              await tester.runAsync(() async {
                final measurements = StringBuffer();
                for (final element in find.byType(RichText).evaluate()) {
                  final paragraph = element.renderObject as RenderParagraph;
                  final painter = TextPainter(
                    text: paragraph.text,
                    textDirection: paragraph.textDirection,
                    textScaler: paragraph.textScaler,
                    textAlign: paragraph.textAlign,
                  )..layout(maxWidth: paragraph.constraints.maxWidth);
                  final top = paragraph.localToGlobal(Offset.zero).dy;
                  for (final line in painter.computeLineMetrics()) {
                    measurements.writeln(
                      [
                        paragraph.text.toPlainText().replaceAll('\n', ' '),
                        line.lineNumber,
                        top + line.baseline,
                        line.width,
                      ].join('|'),
                    );
                  }
                  painter.dispose();
                }
                for (final element in find.byType(EditableText).evaluate()) {
                  final editable =
                      (element as StatefulElement).state as EditableTextState;
                  final render = editable.renderEditable;
                  final painter = TextPainter(
                    text: render.text,
                    textDirection: render.textDirection,
                  )..layout();
                  final baseline =
                      render.localToGlobal(Offset.zero).dy +
                      painter.computeLineMetrics().first.baseline;
                  measurements.writeln(
                    [
                      render.text?.toPlainText(),
                      0,
                      baseline,
                      painter.width,
                    ].join('|'),
                  );
                  painter.dispose();
                }
                await File(
                  '$directory/$group-${brightness.name}-${number * steps.length + index}.txt',
                ).writeAsString(measurements.toString());
                final boundary =
                    key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                final image = await boundary.toImage();
                final data = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                await File(
                  '$directory/$group-${brightness.name}-${number * steps.length + index}.png',
                ).writeAsBytes(data!.buffer.asUint8List());
                image.dispose();
              });
              expect(tester.takeException(), isNull);
            }
          }
        }
      },
      skip:
          Platform.environment['JOURNEY_CAPTURE'] != null &&
          Platform.environment['JOURNEY_GROUP'] != group,
    );
  }
}
