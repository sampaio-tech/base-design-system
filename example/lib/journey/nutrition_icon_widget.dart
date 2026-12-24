import 'package:flutter/material.dart';

final class NutritionIconWidget extends StatelessWidget {
  const NutritionIconWidget(this.symbol, {super.key, required this.size});
  final IconData symbol;
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _NutritionPainter(symbol));
}

final class _NutritionPainter extends CustomPainter {
  const _NutritionPainter(this.symbol);
  final IconData symbol;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36);
    const red = Color(0xffed3745),
        wine = Color(0xffba1637),
        blue = Color(0xff276ef1),
        sky = Color(0xff80c7ff),
        pale = Color(0xffdce7ff),
        ink = Color(0xff1e2d46),
        mint = Color(0xff5cd8a0),
        green = Color(0xff00875a),
        cream = Color(0xfffff0bf),
        gold = Color(0xffffc640),
        orange = Color(0xffff821a),
        brown = Color(0xff9f461c),
        tan = Color(0xffc88b49),
        white = Colors.white;
    void shape(Path path, Color color) =>
        canvas.drawPath(path, Paint()..color = color);
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Paint()..color = color,
        );
    void line(List<Offset> points, Color color, double width) =>
        canvas.drawPath(
          Path()..addPolygon(points, false),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = color
            ..strokeWidth = width
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
    void box(
      double x,
      double y,
      double width,
      double height,
      double radius,
      Color color,
    ) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, height),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
    if (symbol == Icons.camera_alt) {
      box(1, 9, 34, 22, 0, blue);
      shape(
        Path()
          ..moveTo(8, 10)
          ..lineTo(12, 4)
          ..lineTo(24, 4)
          ..lineTo(28, 10),
        blue,
      );
      oval(18, 19, 19, 19, sky);
      oval(18, 19, 12, 12, ink);
      oval(20, 17, 4, 4, white);
    } else if (symbol == Icons.favorite) {
      shape(
        Path()
          ..moveTo(18, 32)
          ..lineTo(5, 19)
          ..cubicTo(-5, 7, 10, -1, 18, 9)
          ..cubicTo(26, -1, 41, 7, 31, 19)
          ..close(),
        red,
      );
      line(
        const [
          Offset(3, 17),
          Offset(10, 17),
          Offset(13, 12),
          Offset(17, 22),
          Offset(20, 17),
          Offset(33, 17),
        ],
        white,
        1.9,
      );
    } else if (symbol == Icons.local_fire_department) {
      shape(
        Path()
          ..moveTo(16, 2)
          ..cubicTo(14, 12, 23, 13, 12, 19)
          ..quadraticBezierTo(9, 16, 11, 11)
          ..cubicTo(-1, 21, 8, 34, 18, 34)
          ..cubicTo(29, 34, 41, 18, 16, 2),
        red,
      );
      shape(
        Path()
          ..moveTo(19, 16)
          ..cubicTo(8, 27, 13, 33, 18, 33)
          ..cubicTo(27, 33, 25, 22, 19, 16),
        gold,
      );
    } else if (symbol == Icons.track_changes) {
      for (final (diameter, tint) in const [
        (29.0, red),
        (20.0, white),
        (11.0, red),
      ]) {
        oval(17, 19, diameter, diameter, tint);
      }
      line(const [Offset(17, 19), Offset(31, 5)], ink, 3.6);
      line(const [Offset(27, 4), Offset(27, 9), Offset(33, 9)], ink, 3);
    } else if (symbol == Icons.star || symbol == Icons.bolt) {
      if (symbol == Icons.star) {
        shape(
          Path()..addPolygon(const [
            Offset(18, 1),
            Offset(23, 12),
            Offset(35, 14),
            Offset(26, 22),
            Offset(29, 34),
            Offset(18, 28),
            Offset(7, 34),
            Offset(10, 22),
            Offset(1, 14),
            Offset(13, 12),
          ], true),
          gold,
        );
        shape(
          Path()..addPolygon(const [
            Offset(10, 22),
            Offset(18, 18),
            Offset(29, 34),
            Offset(18, 28),
            Offset(7, 34),
          ], true),
          orange,
        );
      } else {
        shape(
          Path()..addPolygon(const [
            Offset(21, 1),
            Offset(4, 21),
            Offset(17, 21),
            Offset(13, 35),
            Offset(33, 13),
            Offset(21, 13),
          ], true),
          gold,
        );
        shape(
          Path()..addPolygon(const [
            Offset(21, 13),
            Offset(33, 13),
            Offset(13, 35),
          ], true),
          orange,
        );
      }
    } else if (symbol == Icons.monitor_heart) {
      line(
        const [
          Offset(2, 20),
          Offset(9, 20),
          Offset(13, 6),
          Offset(20, 31),
          Offset(24, 16),
          Offset(27, 20),
          Offset(34, 20),
        ],
        green,
        3.7,
      );
    } else if (symbol == Icons.directions_run) {
      shape(
        Path()
          ..moveTo(3, 9)
          ..lineTo(11, 9)
          ..lineTo(17, 16)
          ..lineTo(24, 11)
          ..lineTo(30, 21)
          ..quadraticBezierTo(35, 21, 35, 27)
          ..lineTo(2, 27)
          ..close(),
        blue,
      );
      box(2, 27, 33, 3, 1.5, sky);
      line(const [Offset(18, 16), Offset(15, 21)], white, 1.8);
      line(const [Offset(23, 18), Offset(20, 23)], white, 1.8);
    } else if (symbol == Icons.rice_bowl) {
      oval(18, 17, 32, 13, sky);
      oval(18, 15, 27, 20, cream);
      oval(10, 13, 3, 2, tan);
      oval(16, 10, 3, 2, tan);
      oval(24, 12, 3, 2, tan);
      box(11, 28, 14, 4, 2, sky);
      shape(
        Path()
          ..moveTo(2, 17)
          ..lineTo(34, 17)
          ..quadraticBezierTo(32, 27, 25, 29)
          ..lineTo(11, 29)
          ..quadraticBezierTo(4, 27, 2, 17),
        blue,
      );
    } else if (symbol == Icons.egg) {
      final egg = Path()
        ..moveTo(3, 17)
        ..cubicTo(5, -3, 21, 4, 29, 10)
        ..cubicTo(37, 14, 33, 32, 25, 30)
        ..cubicTo(16, 27, 13, 34, 6, 28)
        ..quadraticBezierTo(2, 25, 3, 17);
      shape(egg.shift(const Offset(0, 2)), tan);
      shape(egg, cream);
      oval(17, 17, 17, 17, gold);
      oval(14, 15, 5, 3, white);
    } else if (symbol == Icons.apple) {
      oval(12, 21, 17, 19, red);
      oval(24, 21, 17, 19, wine);
      oval(19, 26, 13, 13, const Color(0xff414377));
      shape(
        Path()
          ..moveTo(14, 14)
          ..quadraticBezierTo(4, 14, 6, 4)
          ..quadraticBezierTo(15, 4, 14, 14),
        mint,
      );
      shape(
        Path()
          ..moveTo(17, 13)
          ..quadraticBezierTo(16, 2, 30, 4)
          ..quadraticBezierTo(28, 15, 17, 13),
        green,
      );
    } else if (symbol == Icons.lunch_dining) {
      line(const [Offset(5, 31), Offset(15, 21)], cream, 6);
      shape(
        Path()
          ..moveTo(8, 23)
          ..quadraticBezierTo(11, 3, 24, 4)
          ..cubicTo(40, 5, 37, 24, 16, 29)
          ..close(),
        brown,
      );
      oval(23, 15, 20, 19, orange);
      line(const [Offset(16, 12), Offset(24, 20)], brown, 2.6);
      line(const [Offset(22, 9), Offset(29, 16)], brown, 2.6);
    } else if (symbol == Icons.bakery_dining) {
      shape(
        Path()
          ..moveTo(7, 33)
          ..lineTo(6, 17)
          ..cubicTo(-6, -2, 42, -2, 30, 17)
          ..lineTo(29, 33)
          ..close(),
        brown,
      );
      shape(
        Path()
          ..moveTo(9, 30)
          ..lineTo(8, 16)
          ..cubicTo(0, 2, 36, 2, 28, 16)
          ..lineTo(27, 30)
          ..close(),
        const Color(0xfff3b469),
      );
      oval(14, 15, 4, 2, brown);
      oval(21, 20, 3, 2, brown);
      oval(16, 25, 2, 2, brown);
    } else if (symbol == Icons.grass) {
      line(const [Offset(6, 31), Offset(29, 5)], blue, 5);
      line(const [Offset(16, 8), Offset(20, 18), Offset(28, 20)], blue, 5);
      line(const [Offset(9, 15), Offset(12, 24), Offset(21, 26)], blue, 5);
    } else if (symbol == Icons.local_drink) {
      shape(
        Path()..addPolygon(const [
          Offset(5, 10),
          Offset(31, 10),
          Offset(27, 31),
          Offset(9, 31),
        ], true),
        blue,
      );
      shape(
        Path()
          ..moveTo(8, 22)
          ..lineTo(29, 22)
          ..lineTo(27, 31)
          ..quadraticBezierTo(18, 34, 9, 31),
        sky,
      );
      oval(18, 10, 26, 6, pale);
      oval(18, 17, 9, 7, white);
      line(const [Offset(21, 10), Offset(28, 2)], ink, 3);
    } else if (symbol == Icons.local_cafe) {
      line(
        const [Offset(26, 16), Offset(33, 16), Offset(32, 23), Offset(26, 24)],
        orange,
        2.6,
      );
      shape(
        Path()
          ..moveTo(3, 15)
          ..lineTo(27, 15)
          ..lineTo(27, 21)
          ..cubicTo(27, 37, 3, 37, 3, 21),
        gold,
      );
      oval(15, 15, 24, 7, gold);
      oval(15, 16, 20, 4, brown);
      line(const [Offset(10, 5), Offset(12, 9)], Colors.grey, 2.5);
      line(const [Offset(17, 5), Offset(19, 9)], Colors.grey, 2.5);
    } else if (symbol == Icons.water_drop) {
      shape(
        Path()
          ..moveTo(18, 2)
          ..cubicTo(12, 11, 6, 16, 6, 22)
          ..cubicTo(6, 38, 30, 38, 30, 22)
          ..quadraticBezierTo(30, 16, 18, 2),
        blue,
      );
      line(const [Offset(11, 21), Offset(12, 25), Offset(15, 27)], sky, 2.5);
    } else if (symbol == Icons.check_circle) {
      oval(18, 18, 30, 30, green);
      line(const [Offset(10, 18), Offset(16, 24), Offset(27, 12)], white, 3.3);
    } else if (symbol == Icons.donut_small) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(const Rect.fromLTWH(0, 0, 36, 36))
          ..addOval(
            Rect.fromCenter(
              center: const Offset(18, 18),
              width: 14,
              height: 14,
            ),
          ),
      );

      canvas.drawArc(
        const Rect.fromLTWH(2, 2, 32, 32),
        .13,
        4.46,
        true,
        Paint()..color = blue,
      );
      canvas.drawArc(
        const Rect.fromLTWH(3, 1, 32, 32),
        -1.57,
        1.57,
        true,
        Paint()..color = mint,
      );
      canvas.restore();
    } else if (symbol == Icons.breakfast_dining) {
      for (int i = 2; i >= 0; i--) {
        oval(18, 14 + i * 6, 28, 11, brown);
        oval(18, 11 + i * 6, 28, 11, gold);
      }
      oval(18, 9, 9, 6, red);
    }
  }

  @override
  bool shouldRepaint(_NutritionPainter oldDelegate) =>
      oldDelegate.symbol != symbol;
}
