import 'dart:io';
import 'dart:ui' as ui;

import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('capture both themes from actual example entry point', (
    tester,
  ) async {
    final outputPath = Platform.environment['BASE_PREVIEW_DIRECTORY'];
    if (outputPath == null) return;
    await tester.runAsync(() async {
      final loader = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final brightness in Brightness.values) {
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ExampleApplicationWidget(
            key: ValueKey(brightness),
            initialBrightness: brightness,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final picture = await render.toImage(pixelRatio: 2);
        final ByteData? bytes = await picture.toByteData(
          format: ui.ImageByteFormat.png,
        );
        picture.dispose();
        await File(
          '$outputPath/${brightness.name}.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      });
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'capture catalog navigation and feedback from actual entry point',
    (tester) async {
      final outputPath = Platform.environment['BASE_PREVIEW_DIRECTORY'];
      if (outputPath == null) return;
      await tester.runAsync(() async {
        final loader = FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
        await loader.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
        await icons.load();
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final brightness in Brightness.values) {
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: ExampleApplicationWidget(
              key: ValueKey(brightness),
              initialBrightness: brightness,
              showCatalog: true,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.scrollUntilVisible(
          find.text('Navigation and feedback'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.ensureVisible(find.text('Navigation and feedback'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final picture = await render.toImage(pixelRatio: 2);
          final bytes = await picture.toByteData(
            format: ui.ImageByteFormat.png,
          );
          picture.dispose();
          await File(
            '$outputPath/catalog-${brightness.name}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
        });
        expect(tester.takeException(), isNull);
      }
    },
  );
}
