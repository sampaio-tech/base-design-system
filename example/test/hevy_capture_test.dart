import 'package:base_design_system_example/hevy/hevy_stage.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/hevy/hevy_flow_widget.dart';

MemoryImage? readMedia(String name) {
  final root = Platform.environment['HEVY_MEDIA'];
  if (root == null) return null;
  final file = File('$root/$name.jpg');
  return file.existsSync() ? MemoryImage(file.readAsBytesSync()) : null;
}

void main() {
  final directory = Platform.environment['HEVY_CAPTURE'];
  testWidgets('show each Hevy screen in both themes', (tester) async {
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
      await (FontLoader('RecipeAction')
            ..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf')))
          .load();
      await (FontLoader('Inter')
            ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
            ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    final welcome = Platform.environment['HEVY_WELCOME'];
    final icon = Platform.environment['HEVY_PROVIDER_ICON'];
    final plan = Platform.environment['HEVY_BENCH'];
    final HevyPhotos photos = (
      row: readMedia('row'),
      running: readMedia('running'),
      strength: readMedia('strength'),
      home: readMedia('home'),
      curl: readMedia('curl'),
      providerIcon: icon == null
          ? null
          : MemoryImage(File(icon).readAsBytesSync()),
      welcome: welcome == null
          ? null
          : MemoryImage(File(welcome).readAsBytesSync()),
      bench: plan == null ? null : MemoryImage(File(plan).readAsBytesSync()),
    );
    for (final brightness in Brightness.values) {
      for (int page = 0; page < HevyStage.order.length; page++) {
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ExampleApplicationWidget(
              hevyStart: HevyStage.order[page],
              hevyPhotos: photos,
              initialBrightness: brightness,
              locale: const Locale('pt'),
            ),
          ),
        );
        final context = tester.element(find.byType(HevyFlowWidget));
        for (final provider in [
          photos.welcome,
          photos.providerIcon,
          photos.bench,
          photos.row,
          photos.running,
          photos.strength,
          photos.home,
          photos.curl,
        ].nonNulls) {
          await tester.runAsync(() => precacheImage(provider, context));
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(HevyFlowWidget), findsOneWidget);
        if (directory == null) continue;
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final name =
              '$directory/hevy${page + 1 + (brightness == Brightness.dark ? 21 : 0)}';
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
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
