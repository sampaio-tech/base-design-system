import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:base_design_system_example/journey/breakfast_scene_widget.dart';
import 'package:base_design_system_example/journey/camera_setup_widget.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/meal_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<MemoryImage> sampleImage() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(Colors.green, BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(6, 4);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return MemoryImage(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets(
    'an injected meal replaces only the scene background across camera steps',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final provider = (await tester.runAsync(sampleImage))!;
      for (final step in const <JourneyStep>[
        Welcome(),
        Profile(12),
        Benefits(),
      ]) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            concept: Camera(photograph: provider),
            journey: step,
            locale: const Locale('pt'),
          ),
        );
        final photo = find.byType(BreakfastPhotographWidget);
        expect(photo, findsOneWidget);
        final context = tester.element(photo);
        await tester.runAsync(() => precacheImage(provider, context));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Foto da refeição'), findsOneWidget);
        expect(find.byType(BreakfastPlaceholderWidget), findsNothing);
        final image = tester.widget<RawImage>(
          find.descendant(of: photo, matching: find.byType(RawImage)),
        );
        expect(image.image?.width, 6);
        expect(image.fit, BoxFit.cover);
        if (step is Benefits) {
          expect(find.byType(MealLabelWidget), findsNWidgets(2));
          expect(
            find.descendant(
              of: find.byType(BreakfastSceneWidget),
              matching: find.byType(CustomPaint),
            ),
            findsOneWidget,
          );
        } else {
          expect(find.byType(BreakfastSceneWidget), findsNothing);
          expect(
            find.byType(CameraLabelWidget),
            findsNWidgets(step is Welcome ? 2 : 0),
          );
          expect(find.text('Analisar foto'), findsNothing);
          if (step is Profile) {
            expect(find.byType(MealPortionWidget), findsNWidgets(2));
            expect(
              find.text('Exemplo sem análise automática.'),
              findsOneWidget,
            );
          }
        }
        if (step is Welcome) {
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          expect(photo, findsNothing);
        }
      }
    },
  );

  testWidgets(
    'removing a failed provider restores the default without resizing',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final invalid = MemoryImage(Uint8List.fromList([0, 1, 2]));
      final scene = find.byType(CameraPhotoWidget);
      for (final provider in [null, invalid, null]) {
        await tester.pumpWidget(
          ExampleApplicationWidget(
            concept: Camera(photograph: provider),
            journey: const Welcome(),
          ),
        );
        if (provider != null) {
          final context = tester.element(scene);
          await tester.runAsync(
            () => precacheImage(
              provider,
              context,
              onError: (error, stackTrace) {},
            ),
          );
        }
        await tester.pumpAndSettle();
        expect(
          find.byType(BreakfastPlaceholderWidget),
          provider == null ? findsNothing : findsOneWidget,
        );
        expect(
          find.text('Photo unavailable'),
          provider == null ? findsOneWidget : findsNothing,
        );
        expect(find.byType(BreakfastSceneWidget), findsNothing);
        expect(tester.getSize(scene).width, 350);
        expect(tester.getSize(scene).height, closeTo(315, .01));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
