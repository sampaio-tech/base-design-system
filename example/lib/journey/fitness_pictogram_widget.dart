import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'nutrition_icon_widget.dart';

final class FitnessPictogramWidget extends StatelessWidget {
  const FitnessPictogramWidget({
    super.key,
    required this.symbol,
    required this.size,
  });

  final IconData symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ExcludeSemantics(
      child: switch (symbol) {
        Icons.flag ||
        Icons.stairs ||
        Icons.calendar_month ||
        Icons.description ||
        Icons.schedule ||
        Icons.check_circle ||
        Icons.track_changes ||
        Icons.apple ||
        Icons.rice_bowl => CustomPaint(
          size: Size.square(size),
          painter: _FitnessPainter(
            symbol,
            colors.contentPrimary,
            colors.accent,
          ),
        ),
        _ => NutritionIconWidget(symbol, size: size),
      },
    );
  }
}

final class _FitnessPainter extends CustomPainter {
  const _FitnessPainter(this.symbol, this.ink, this.accent);
  final IconData symbol;
  final Color ink, accent;

  @override
  void paint(Canvas canvas, Size size) {
    const navy = Color(0xff101831);
    const white = Colors.white;
    const red = Color(0xfff5374b);
    const blue = Color(0xff3274f6);
    const sky = Color(0xff95cfff);
    final large =
        symbol == Icons.flag ||
        symbol == Icons.stairs ||
        symbol == Icons.calendar_month;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / (large ? 72 : 36));
    final paint = Paint()..strokeCap = StrokeCap.round;
    void dot(double x, double y, double radius, Color color) =>
        canvas.drawCircle(Offset(x, y), radius, paint..color = color);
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
      paint..color = color,
    );
    void line(
      double x,
      double y,
      double endX,
      double endY,
      double width,
      Color color,
    ) => canvas.drawLine(
      Offset(x, y),
      Offset(endX, endY),
      paint
        ..color = color
        ..strokeWidth = width,
    );
    void fill(Path path, Color color) =>
        canvas.drawPath(path, paint..color = color);
    switch (symbol) {
      case Icons.flag:
        box(-27, 18, 57, 8, 4, const Color(0xff0aaa73));
        box(-16, 10, 33, 10, 4, const Color(0xff77e3ad));
        line(-8, 14, -8, -27, 4, ink);
        fill(
          Path()
            ..moveTo(-6, -26)
            ..lineTo(26, -18)
            ..lineTo(-6, -6)
            ..close(),
          const Color(0xffff6245),
        );
        dot(-8, -28, 3, ink);
        line(-25, 11, -28, 5, 2.8, accent);
        line(-16, 11, -19, 1, 2.8, accent);
      case Icons.stairs:
        box(-27, 12, 17, 12, 3, const Color(0xff65e1af));
        box(-11, -5, 17, 29, 3, const Color(0xff07b482));
        box(5, -21, 17, 45, 3, const Color(0xff00724e));
        line(-26, -5, -6, -25, 3.5, ink);
        line(-6, -25, -16, -25, 3.5, ink);
        line(-6, -25, -6, -15, 3.5, ink);
        dot(14, -23, 8, const Color(0xffffc34a));
      case Icons.calendar_month:
        box(-24, -20, 49, 45, 8, const Color(0xff62dda7));
        box(-24, -20, 49, 14, 5, const Color(0xff04ad77));
        line(-12, -26, -12, -16, 4, ink);
        line(12, -26, 12, -16, 4, ink);
        for (final x in const [-14.0, -4.0, 6.0]) {
          dot(x, 2, 2.5, navy);
          if (x < 0) dot(x, 13, 2.5, navy);
        }
        dot(17, 17, 13, const Color(0xff285ce4));
        line(12, 17, 16, 21, 2.5, white);
        line(16, 21, 22, 13, 2.5, white);
      case Icons.track_changes:
        dot(0, 0, 16, red);
        dot(0, 0, 11, white);
        dot(0, 0, 6, red);
        dot(0, 0, 2, white);
        line(0, 0, 16, -16, 3, ink);
        fill(
          Path()
            ..moveTo(9, -10)
            ..lineTo(10, -15)
            ..lineTo(16, -18)
            ..lineTo(16, -15)
            ..lineTo(18, -15)
            ..lineTo(15, -10)
            ..close(),
          ink,
        );
      case Icons.description:
        box(-13, -15, 26, 31, 5, blue);
        box(-9, -11, 22, 24, 3, const Color(0xffd9edff));
        box(-9, -15, 22, 25, 3, sky);
        line(-4, -7, 7, -7, 2, navy);
        line(-4, -1, 7, -1, 2, navy);
        fill(
          Path()
            ..moveTo(2, 4)
            ..lineTo(9, 4)
            ..lineTo(9, 16)
            ..lineTo(5, 12)
            ..lineTo(2, 16)
            ..close(),
          red,
        );
      case Icons.schedule:
        dot(0, 0, 16, const Color(0xff8966ed));
        dot(0, 0, 12, const Color(0xfff6f0ff));
        line(0, 0, 0, -8, 2.4, navy);
        line(0, 0, 6, 4, 2.4, navy);
        dot(0, 0, 2.2, const Color(0xff7041d2));
        line(-12, -13, -7, -17, 3.5, const Color(0xffa188ff));
        line(12, -13, 7, -17, 3.5, const Color(0xffa188ff));
      case Icons.check_circle:
        dot(0, 0, 15, const Color(0xff647894));
        line(-6, 0, 6, 0, 3.2, white);
      case Icons.rice_bowl:
        dot(0, -2, 13, const Color(0xffffde84));
        dot(-6, -7, 2.8, red);
        dot(3, -10, 4, const Color(0xff18b580));
        dot(8, -6, 3, const Color(0xff078358));
        box(-7, 11, 14, 4, 2, sky);
        fill(
          Path()
            ..moveTo(-16, -3)
            ..cubicTo(-14, 18, 14, 18, 16, -3)
            ..close(),
          blue,
        );
        line(-16, -3, 16, -3, 3.5, sky);
      case Icons.apple:
        line(0, -2, -2, -14, 2.4, ink);
        fill(
          Path()
            ..moveTo(0, -9)
            ..lineTo(5, -17)
            ..lineTo(14, -18)
            ..lineTo(10, -10)
            ..close(),
          const Color(0xff0db389),
        );
        for (final side in const [-1.0, 1.0]) {
          dot(side * 5, 1, 10, red);
          dot(side * 4, 6, 9, red);
        }
        line(-10, 0, -8, -4, 2.8, const Color(0xffffac98));
    }
  }

  @override
  bool shouldRepaint(_FitnessPainter oldDelegate) =>
      symbol != oldDelegate.symbol ||
      ink != oldDelegate.ink ||
      accent != oldDelegate.accent;
}
