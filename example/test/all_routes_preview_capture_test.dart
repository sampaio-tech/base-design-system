import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:base_design_system/base_design_system.dart';
import 'package:base_design_system_example/showcase/demo_flow_widget.dart';
import 'package:base_design_system_example/showcase/showcase_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'capture every published route from the actual Flutter widget tree',
    (tester) async {
      final destination =
          Platform.environment['BASE_ALL_ROUTES_PREVIEW_DIRECTORY'];
      if (destination == null) return;
      final records = <Map<String, Object?>>[];
      await tester.runAsync(() async {
        final loader = FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
        await loader.load();
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 48, bottom: 24);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      expect(ShowcaseRegistry.routes.length, 30);
      for (final route in ShowcaseRegistry.routes) {
        for (final brightness in Brightness.values) {
          final BaseThemeData theme = brightness == Brightness.dark
              ? const BaseDarkThemeData(
                  typography: BaseTypography(fontFamily: 'Inter'),
                )
              : const BaseLightThemeData(
                  typography: BaseTypography(fontFamily: 'Inter'),
                );
          final boundary = GlobalKey();
          final name =
              '${route.id.replaceAll('/', '--')}-${brightness.name}.png';
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: MaterialApp(
                key: ValueKey('${route.id}-${brightness.name}'),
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
            await Future<void>.delayed(const Duration(milliseconds: 110));
          });
          await tester.pumpAndSettle();
          expect(find.text(route.step.title), findsOneWidget, reason: route.id);
          expect(
            tester.takeException(),
            isNull,
            reason: '${route.id} ${brightness.name}',
          );
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final picture = await render.toImage(pixelRatio: 2);
            expect(picture.width, 780);
            expect(picture.height, 1688);
            final bytes = await picture.toByteData(
              format: ui.ImageByteFormat.png,
            );
            picture.dispose();
            await File(
              '$destination/$name',
            ).writeAsBytes(bytes!.buffer.asUint8List());
          });
          final titleFinder = find.text(route.step.title);
          final actionFinder = find.ancestor(
            of: find.text(route.step.primaryLabel),
            matching: find.byType(BaseButtonWidget),
          );
          final titleStyle = tester.widget<Text>(titleFinder).style;
          final cards = find.byType(BaseOptionCardWidget);
          records.add({
            'titleRect': rectValues(tester.getRect(titleFinder)),
            'titleFontSize': titleStyle?.fontSize ?? 0,
            'titleFontWeight': titleStyle?.fontWeight?.value ?? 0,
            'headerRect':
                find.byType(BaseStepIndicatorWidget).evaluate().isEmpty
                ? null
                : rectValues(
                    tester.getRect(find.byType(BaseStepIndicatorWidget)),
                  ),
            'primaryActionRect': rectValues(tester.getRect(actionFinder)),
            'optionRects': [
              for (var index = 0; index < cards.evaluate().length; index++)
                rectValues(tester.getRect(cards.at(index))),
            ],
            'id': route.id,
            'title': route.step.title,
            'family': route.flow.title,
            'index': route.index + 1,
            'theme': brightness.name,
            'file': name,
            'logicalWidth': 390,
            'logicalHeight': 844,
            'pixelWidth': 780,
            'pixelHeight': 1688,
          });
        }
      }
      expect(records.length, 60);
      await tester.runAsync(() async {
        await File(
          '$destination/capture_manifest.json',
        ).writeAsString(const JsonEncoder.withIndent('  ').convert(records));
      });
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}

Map<String, double> rectValues(Rect rect) => {
  'left': rect.left,
  'top': rect.top,
  'width': rect.width,
  'height': rect.height,
};
