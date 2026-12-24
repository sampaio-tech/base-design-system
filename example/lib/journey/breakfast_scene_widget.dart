import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'copy.dart';

final class BreakfastSceneWidget extends StatelessWidget {
  const BreakfastSceneWidget({
    super.key,
    required this.compact,
    required this.plain,
    this.photograph,
  });
  final ImageProvider<Object>? photograph;
  final bool compact, plain;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (photograph case final provider?)
          BreakfastPhotographWidget(photograph: provider)
        else
          CustomPaint(painter: _BreakfastPainter(compact, plain)),
        if (!plain) CustomPaint(painter: _ScanPainter(compact)),
      ],
    ),
  );
}

final class BreakfastPhotographWidget extends StatelessWidget {
  const BreakfastPhotographWidget({super.key, required this.photograph});
  final ImageProvider<Object> photograph;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: JourneyCopy.of(context).mealPhotograph,
    child: Image(
      image: photograph,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, synchronous) =>
          frame != null || synchronous
          ? child
          : const BreakfastPlaceholderWidget(),
      errorBuilder: (context, error, stackTrace) =>
          const BreakfastPlaceholderWidget(),
    ),
  );
}

final class BreakfastPlaceholderWidget extends StatelessWidget {
  const BreakfastPlaceholderWidget({super.key});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Center(child: Icon(Icons.restaurant_outlined, size: 36)),
  );
}

final class _ScanPainter extends CustomPainter {
  const _ScanPainter(this.compact);
  final bool compact;
  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero) + Offset(0, compact ? .5 : 0),
        width: compact ? 182 : 248,
        height: compact ? 133 : 213,
      ),
      const Radius.circular(29),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(frame),
      Paint()..color = const Color(0x33000000),
    );
    canvas.save();
    canvas.clipRRect(frame);
    final stripe = Rect.fromCenter(
      center: frame.center,
      width: frame.width,
      height: 3,
    );
    canvas.drawRect(
      stripe,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xffff4058), Color(0xffffb329), Color(0xff38df9e)],
        ).createShader(stripe),
    );
    canvas.restore();
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ScanPainter oldDelegate) =>
      oldDelegate.compact != compact;
}

final class _BreakfastPainter extends CustomPainter {
  const _BreakfastPainter(this.compact, this.plain);
  final bool compact, plain;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffd3d4da), Color(0xffeceef2), Color(0xffc7c9cc)],
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    canvas.translate(
      175,
      size.height / 2 +
          (plain
              ? 0
              : compact
              ? 6
              : 0),
    );
    void ellipse(
      double left,
      double top,
      double width,
      double height,
      List<Color> shades,
    ) {
      final bounds = Rect.fromLTWH(left, top, width, height);
      canvas.drawOval(
        bounds,
        Paint()..shader = LinearGradient(colors: shades).createShader(bounds),
      );
    }

    void shadow(double x, double y, double width, double height, double blur) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: width, height: height),
        Paint()
          ..color = const Color(0xa01c0a04)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    shadow(-8, 73, 310, 183, 16);
    ellipse(-170, -33, 338, 187, const [
      Color(0xff331b16),
      Color(0xff955d44),
      Color(0xff512e23),
    ]);
    ellipse(-169, -37, 336, 182, const [
      Color(0xff40231d),
      Color(0xffb39481),
      Color(0xff6c392d),
    ]);
    ellipse(-163, -32, 325, 171, const [
      Color(0xff5b443c),
      Color(0xffd0beb0),
      Color(0xfff7f6f3),
      Color(0xffada6a5),
    ]);
    shadow(-20, 47, 225, 134, 14);
    _strawberry(canvas, -107, 8, 1.22, -.35);
    _strawberry(canvas, 105, 15, 1.28, .17);
    for (int layer = 3; layer >= 0; layer--) {
      final y = layer * 18.0 - 26;
      final x = math.sin(layer * 3.7) * 4;
      shadow(x, y + 17, 164, 81, 5);
      ellipse(x - 86, y - 42, 173, 98, const [
        Color(0xff2a1006),
        Color(0xff743318),
        Color(0xffa24016),
        Color(0xfff0b260),
        Color(0xff92350e),
      ]);
      ellipse(x - 86, y - 43, 173, 94, const [
        Color(0xff361509),
        Color(0xffa25528),
        Color(0xffe0a567),
        Color(0xffffd594),
        Color(0xffad5218),
      ]);
      ellipse(x - 86, y - 46, 173, 91, const [
        Color(0xff461505),
        Color(0xff983709),
        Color(0xffb74a16),
        Color(0xffe09039),
        Color(0xff9a340b),
      ]);
    }
    final syrup = Path()
      ..moveTo(-73, -19)
      ..quadraticBezierTo(-26, 6, 65, -31)
      ..quadraticBezierTo(87, -7, 64, 8)
      ..cubicTo(53, 12, 71, 49, 57, 52)
      ..cubicTo(47, 55, 57, 14, 45, 14)
      ..quadraticBezierTo(18, 26, -16, 18)
      ..cubicTo(-24, 18, -16, 37, -24, 37)
      ..quadraticBezierTo(-30, 33, -30, 16)
      ..quadraticBezierTo(-62, 9, -73, -19);
    canvas.drawPath(
      syrup,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x90471a06), Color(0xa9de6c0e), Color(0xe0842402)],
        ).createShader(syrup.getBounds()),
    );
    canvas.drawPath(
      Path()
        ..moveTo(43, 9)
        ..quadraticBezierTo(61, 8, 59, 26),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xaaffefcc),
    );
    shadow(-9, -31, 140, 54, 5);
    for (final center in const [
      Offset(-52, 77),
      Offset(-38, 94),
      Offset(-18, 84),
      Offset(14, 94),
      Offset(34, 84),
      Offset(57, 95),
      Offset(105, 64),
      Offset(115, 77),
      Offset(120, 53),
      Offset(-115, 51),
      Offset(-71, 96),
    ]) {
      _blueberry(canvas, center);
    }
    _strawberry(canvas, -105, 69, 1.32, -.57);
    _strawberry(canvas, 8, 87, 1, .38);
    _strawberry(canvas, 81, 71, 1.32, -.63);
    _strawberry(canvas, -32, -53, 1.06, .45);
    _strawberry(canvas, -9, -74, 1.25, -.15);
    _strawberry(canvas, 33, -47, .95, -.81);
    _blueberry(canvas, const Offset(30, -66));
    _blueberry(canvas, const Offset(-37, -47));
    _strawberry(canvas, -6, -28, 1, .32);
    _blueberry(canvas, const Offset(47, -46));
    canvas.restore();
  }

  void _blueberry(Canvas canvas, Offset center) {
    final rect = Rect.fromCircle(center: center, radius: 13);
    canvas.drawOval(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.42, -.64),
          radius: .75,
          colors: [
            Color(0xffb1b4ba),
            Color(0xff333742),
            Color(0xff0a0c10),
            Color(0xff060407),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center + const Offset(-2, -5),
      3,
      Paint()..color = const Color(0xff18171b),
    );
  }

  void _strawberry(
    Canvas canvas,
    double x,
    double y,
    double scale,
    double rotation,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);
    canvas.scale(scale);
    final shape = Path()
      ..moveTo(1, 24)
      ..cubicTo(-11, 23, -28, -11, -14, -19)
      ..cubicTo(-7, -24, 17, -23, 19, -9)
      ..cubicTo(21, 5, 7, 24, 1, 24);
    canvas.drawPath(
      shape,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.54, -.47),
          radius: .93,
          colors: [
            Color(0xffff8060),
            Color(0xffd6041d),
            Color(0xff870017),
            Color(0xff30010b),
          ],
        ).createShader(shape.getBounds()),
    );
    final glint = Paint()..color = const Color(0x99ffbc6d);
    for (int row = 0; row < 6; row++) {
      final width = row < 3 ? 3 : 5 - row;
      for (int column = -width; column <= width; column++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(column * 4.6 + row % 2, -13 + row * 5.8),
            width: 1.1,
            height: 2.2,
          ),
          glint,
        );
      }
    }
    for (int index = -2; index <= 2; index++) {
      canvas.save();
      canvas.translate(0, -17);
      canvas.rotate(index * .68);
      canvas.drawPath(
        Path()
          ..moveTo(0, 1)
          ..quadraticBezierTo(-6, -6, 0, -14)
          ..quadraticBezierTo(6, -6, 0, 1),
        Paint()
          ..color = index.isEven
              ? const Color(0xff41500a)
              : const Color(0xff829128),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BreakfastPainter oldDelegate) =>
      oldDelegate.compact != compact || oldDelegate.plain != plain;
}
