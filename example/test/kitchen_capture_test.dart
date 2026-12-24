import 'package:base_design_system_example/kitchen/kitchen_data.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/kitchen/kitchen_flow_widget.dart';

void main() {
  final directory = Platform.environment['KITCHEN_CAPTURE'];
  testWidgets('show each Kitchen screen in both themes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    final root = Platform.environment['KITCHEN_MEDIA'];
    final photos = [
      for (final dish in Dish.all)
        if (root != null)
          MemoryImage(File('$root/${dish.asset}.jpg').readAsBytesSync()),
    ];
    for (final edition in KitchenEdition.values) {
      for (final brightness in Brightness.values) {
        for (int page = 0; page < KitchenStage.order.length; page++) {
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: ExampleApplicationWidget(
                kitchenPhotos: photos.isEmpty
                    ? null
                    : (dish) => photos[dish.index],
                kitchenStart: KitchenStage.order[page],
                kitchenEdition: edition,

                initialBrightness: brightness,
                locale: const Locale('pt'),
              ),
            ),
          );
          final context = tester.element(find.byType(KitchenFlowWidget));
          await tester.runAsync(() async {
            for (final photo in photos) {
              await precacheImage(photo, context);
            }
          });
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(KitchenFlowWidget), findsOneWidget);
          if (directory == null) continue;
          await tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final name =
                '$directory/${edition.key}${page + 1 + (brightness == Brightness.dark ? 27 : 0)}';
            File('$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
            image.dispose();
            final lines = StringBuffer();
            for (final element in find.byType(RichText).evaluate()) {
              final paragraph = element.renderObject as RenderParagraph;
              final painter = TextPainter(
                text: paragraph.text,
                textDirection: paragraph.textDirection,
                textScaler: paragraph.textScaler,
              )..layout(maxWidth: paragraph.constraints.maxWidth);
              for (final line in painter.computeLineMetrics()) {
                lines.writeln(
                  '${paragraph.text.toPlainText().replaceAll('\n', ' ')}|${paragraph.localToGlobal(Offset.zero).dy + line.baseline}|${line.width}',
                );
              }
              painter.dispose();
            }
            File('$name.txt').writeAsStringSync(lines.toString());
          });
        }
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
