import 'dart:io';
import 'dart:ui' as ui;

import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/showcase/demo_flow_widget.dart';
import 'package:base_design_system_example/showcase/icon_library_widget.dart';
import 'package:base_design_system_example/showcase/showcase_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('capture actual onboarding route screens for review', (
    tester,
  ) async {
    final output = Platform.environment['BASE_PREVIEW_DIRECTORY'];
    if (output == null) return;
    await tester.runAsync(() async {
      final loader = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
      await loader.load();
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sampleIds = [
      'health-onboarding/page-01-panel-01',
      'health-onboarding/page-02-panel-03',
      'health-onboarding/page-04-panel-01',
      'recipe-library/page-02-panel-02',
    ];
    for (final id in sampleIds) {
      final route = ShowcaseRegistry.routes.firstWhere(
        (route) => route.id == id,
      );
      for (final brightness in Brightness.values) {
        final BaseThemeData theme = brightness == Brightness.dark
            ? const BaseDarkThemeData(
                typography: BaseTypography(fontFamily: 'Inter'),
              )
            : const BaseLightThemeData(
                typography: BaseTypography(fontFamily: 'Inter'),
              );
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              key: ValueKey('$id-${brightness.name}'),
              debugShowCheckedModeBanner: false,
              theme: theme.toMaterialTheme(),
              home: BaseThemeWidget(
                data: theme,
                child: DemoFlowWidget(route: route),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await File(
            '$output/${id.replaceAll('/', '-')}-${brightness.name}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
        });
        expect(tester.takeException(), isNull);
      }
    }
  });
  testWidgets('capture the actual icon library in light and dark', (
    tester,
  ) async {
    final output = Platform.environment['BASE_PREVIEW_DIRECTORY'];
    if (output == null) return;
    await tester.runAsync(() async {
      final loader = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
      await loader.load();
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final brightness in Brightness.values) {
      final BaseThemeData theme = brightness == Brightness.dark
          ? const BaseDarkThemeData(
              typography: BaseTypography(fontFamily: 'Inter'),
            )
          : const BaseLightThemeData(
              typography: BaseTypography(fontFamily: 'Inter'),
            );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            key: ValueKey(brightness),
            debugShowCheckedModeBanner: false,
            theme: theme.toMaterialTheme(),
            home: BaseThemeWidget(
              data: theme,
              child: const IconLibraryWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 160));
      });
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        await File(
          '$output/icons-${brightness.name}.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      });
      expect(tester.takeException(), isNull);
    }
  });
}
