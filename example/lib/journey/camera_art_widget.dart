import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

final class CameraArtWidget extends StatelessWidget {
  const CameraArtWidget.camera({super.key, this.size = 38})
    : painter = const _Lens();
  const CameraArtWidget.welcome({super.key, this.size = 40})
    : painter = const _Lens(highlight: true);
  const CameraArtWidget.controls({super.key, this.size = 64})
    : painter = const _Controls();
  const CameraArtWidget.clipboard({super.key, this.size = 38})
    : painter = const _Clipboard();
  const CameraArtWidget.exercise({super.key, this.size = 38})
    : painter = const _Exercise();
  const CameraArtWidget.note({super.key, this.size = 38})
    : painter = const _Note();

  final CustomPainter painter;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: painter,
        child: painter is _Clipboard
            ? const Center(
                child: BaseIconWidget(
                  BaseIconData.check,
                  size: 28,
                  color: Color(0xff006d61),
                ),
              )
            : null,
      ),
    ),
  );
}

sealed class _Spot extends CustomPainter {
  const _Spot();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 38);
    draw(canvas);
    canvas.restore();
  }

  void draw(Canvas canvas);

  void box(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
    double radius,
    Color color,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, height),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  void dot(Canvas canvas, double x, double y, double radius, Color color) {
    canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Spot oldDelegate) => false;
}

final class _Lens extends _Spot {
  const _Lens({this.highlight = false});
  final bool highlight;

  @override
  bool shouldRepaint(_Lens oldDelegate) => oldDelegate.highlight != highlight;

  @override
  void draw(Canvas canvas) {
    if (highlight) {
      canvas.drawPath(
        Path()
          ..moveTo(12, -14)
          ..lineTo(15, -15)
          ..lineTo(16, -19)
          ..lineTo(17, -15)
          ..lineTo(19, -14)
          ..lineTo(17, -13)
          ..lineTo(16, -11)
          ..lineTo(15, -13)
          ..close(),
        Paint()..color = const Color(0xff9361ff),
      );
    }
    box(canvas, -9, -14, 17, 10, 3, const Color(0xffae91ff));
    box(canvas, -17, -10, 34, 24, 6, const Color(0xff7441e8));
    dot(canvas, 0, 2, 9, Colors.white);
    dot(canvas, 0, 2, 6, const Color(0xff191329));
    dot(canvas, 2, 0, 2, const Color(0xff94ecff));
    dot(canvas, 12, -5, 1.8, const Color(0xffffcf73));
  }
}

final class _Controls extends _Spot {
  const _Controls();

  @override
  void draw(Canvas canvas) {
    canvas.scale(38 / 64);
    for (final (x, height, y, color) in const [
      (-16.0, 35.0, -8.0, Color(0xff7649e4)),
      (0.0, 60.0, 9.0, Color(0xff11ac91)),
      (16.0, 45.0, -4.0, Color(0xffff854e)),
    ]) {
      box(
        canvas,
        x - 2.5,
        -height / 2,
        5,
        height,
        2.5,
        const Color(0x558f86af),
      );
      dot(canvas, x, y, 7, color);
    }
  }
}

final class _Clipboard extends _Spot {
  const _Clipboard();

  @override
  void draw(Canvas canvas) {
    box(canvas, -13, -15, 26, 31, 5, const Color(0xff11ab90));
    box(canvas, -9, -11, 18, 23, 2, Colors.white);
    box(canvas, -6, -17, 12, 7, 3, const Color(0xff006d61));
  }
}

final class _Exercise extends _Spot {
  const _Exercise();

  @override
  void draw(Canvas canvas) {
    box(canvas, -17, -2, 34, 5, 2.5, const Color(0xffff9c41));
    for (final sign in const [-1.0, 1.0]) {
      box(canvas, sign * 11 - 3, -13, 6, 26, 3, const Color(0xffff663d));
      box(canvas, sign * 16 - 2, -8, 4, 16, 2, const Color(0xffffb849));
    }
  }
}

final class _Note extends _Spot {
  const _Note();

  @override
  void draw(Canvas canvas) {
    box(canvas, -15, -13, 25, 30, 4, const Color(0xff5888ff));
    for (final y in const [-5.0, 1.0, 7.0]) {
      box(canvas, -9, y - 1, 11, 2, 1, Colors.white);
    }
    canvas.drawLine(
      const Offset(2, 7),
      const Offset(14, -10),
      Paint()
        ..color = const Color(0xffffc458)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }
}

final class CameraFramePainter extends CustomPainter {
  const CameraFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final center = size.center(Offset.zero);
    for (final x in const [-1.0, 1.0]) {
      for (final y in const [-1.0, 1.0]) {
        final point =
            center + Offset(x * size.width * .38, y * size.height * .327);
        canvas.drawLine(point, point - Offset(x * 24, 0), paint);
        canvas.drawLine(point, point - Offset(0, y * 24), paint);
      }
    }
  }

  @override
  bool shouldRepaint(CameraFramePainter oldDelegate) => false;
}
