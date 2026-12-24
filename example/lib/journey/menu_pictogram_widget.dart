import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'nutrition_icon_widget.dart';

@immutable
sealed class MenuSymbol {
  const MenuSymbol();
}

final class FlameSymbol extends MenuSymbol {
  const FlameSymbol();
}

final class TargetSymbol extends MenuSymbol {
  const TargetSymbol();
}

final class LightningSymbol extends MenuSymbol {
  const LightningSymbol();
}

final class EggSymbol extends MenuSymbol {
  const EggSymbol();
}

final class ChickenSymbol extends MenuSymbol {
  const ChickenSymbol();
}

final class RiceSymbol extends MenuSymbol {
  const RiceSymbol();
}

final class FruitSymbol extends MenuSymbol {
  const FruitSymbol();
}

final class BreadSymbol extends MenuSymbol {
  const BreadSymbol();
}

final class YogurtSymbol extends MenuSymbol {
  const YogurtSymbol();
}

final class CoffeeSymbol extends MenuSymbol {
  const CoffeeSymbol();
}

final class BananaSymbol extends MenuSymbol {
  const BananaSymbol();
}

final class MenuPictogramWidget extends StatelessWidget {
  const MenuPictogramWidget(this.symbol, {super.key});
  final MenuSymbol symbol;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ExcludeSemantics(
      child: symbol is FlameSymbol || symbol is LightningSymbol
          ? NutritionIconWidget(
              symbol is FlameSymbol ? Icons.local_fire_department : Icons.bolt,
              size: 48,
            )
          : CustomPaint(
              size: const Size.square(48),
              painter: _MenuPainter(
                symbol,
                colors.contentPrimary,
                colors.contentSecondary,
              ),
            ),
    );
  }
}

final class _MenuPainter extends CustomPainter {
  const _MenuPainter(this.symbol, this.ink, this.muted);
  final MenuSymbol symbol;
  final Color ink, muted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void dot(double x, double y, double radius, Color color) {
      canvas.drawCircle(Offset(x, y), radius, paint..color = color);
    }

    void box(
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
        paint..color = color,
      );
    }

    void line(
      double x,
      double y,
      double endX,
      double endY,
      double width,
      Color color,
    ) {
      canvas.drawLine(
        Offset(x, y),
        Offset(endX, endY),
        paint
          ..strokeWidth = width
          ..color = color,
      );
    }

    if (symbol is TargetSymbol) {
      const red = Color(0xfffa5147);
      dot(0, 0, 16, red);
      dot(0, 0, 11, Colors.white);
      dot(0, 0, 6, red);
      dot(0, 0, 2, Colors.white);
      line(0, 0, 16, -16, 3, ink);
      canvas.drawPath(
        Path()..addPolygon(const [
          Offset(9, -10),
          Offset(10, -16),
          Offset(16, -21),
          Offset(16, -16),
          Offset(21, -16),
          Offset(15, -10),
        ], true),
        paint,
      );
    } else if (symbol is EggSymbol) {
      const edge = Color(0xffffdd8f);
      const center = Color(0xfffff6d7);
      dot(-6, 1, 15, edge);
      dot(8, -3, 13, edge);
      dot(3, 5, 13, edge);
      dot(-6, 0, 13, center);
      dot(7, -3, 11, center);
      dot(3, 4, 11, center);
      dot(-1, 0, 9, const Color(0xffff9700));
      dot(-3, -3, 3, const Color(0xffffdf4d));
    } else if (symbol is ChickenSymbol) {
      const bone = Color(0xffffda99);
      line(-15, 14, 0, 0, 9, bone);
      dot(-19, 11, 4.5, bone);
      dot(-13, 18, 4.5, bone);
      dot(-2, 2, 11, const Color(0xffaf421e));
      dot(6, -5, 15, const Color(0xffc24c1e));
      dot(5, -7, 13, const Color(0xfff5862d));
      for (final offset in const [-3.0, 3.0]) {
        line(
          offset + 1,
          -10 - offset,
          offset + 9,
          -3 - offset,
          2.6,
          const Color(0xff9b3b15),
        );
      }
    } else if (symbol is RiceSymbol) {
      const rice = Color(0xffffdea0);
      dot(-10, -1, 9, rice);
      dot(0, -5, 10, rice);
      dot(10, -2, 9, rice);
      for (final (x, y) in const [
        (-10.0, -5.0),
        (0.0, -10.0),
        (7.0, -6.0),
        (-3.0, -4.0),
      ]) {
        line(x, y, x + 2, y - 1, 1.8, const Color(0xffbd7b43));
      }
      box(-10, 11, 20, 6, 2, const Color(0xff174595));
      canvas.drawPath(
        Path()
          ..moveTo(-20, 0)
          ..cubicTo(-16, 21, 16, 21, 20, 0),
        paint..color = const Color(0xff3479f2),
      );
      line(-19, 0, 19, 0, 4, const Color(0xff79c8ff));
    } else if (symbol is FruitSymbol) {
      line(-2, -4, 2, -17, 3, const Color(0xff975228));
      box(1, -20, 14, 8, 4, const Color(0xff1eb284));
      dot(-7, 2, 13, const Color(0xfff63252));
      dot(4, 2, 13, const Color(0xfff63252));
      dot(-11, -3, 3, const Color(0xffff947c));
      for (final (x, y) in const [(10.0, 11.0), (16.0, 5.0), (18.0, 13.0)]) {
        dot(x, y, 6, const Color(0xff4946b6));
        dot(x - 1, y - 2, 2, const Color(0xff938bff));
      }
    } else if (symbol is BreadSymbol) {
      const crust = Color(0xffb05021);
      const bread = Color(0xffffca77);
      box(-16, -11, 32, 30, 5, crust);
      box(-20, -17, 40, 19, 9, crust);
      box(-13, -9, 26, 25, 3, bread);
      box(-17, -14, 34, 14, 7, bread);
      for (final (x, y) in const [
        (-8.0, -6.0),
        (4.0, 6.0),
        (7.0, -4.0),
        (-5.0, 9.0),
      ]) {
        dot(x, y, 1.9, const Color(0xffe99140));
      }
    } else if (symbol is YogurtSymbol) {
      line(6, -5, 13, -19, 4, const Color(0xff7e99cf));
      canvas.drawPath(
        Path()..addPolygon(const [
          Offset(-16, -9),
          Offset(16, -9),
          Offset(12, 17),
          Offset(-12, 17),
        ], true),
        paint..color = const Color(0xff6d57de),
      );
      box(-18, -10, 36, 5, 2, const Color(0xffb0b6ff));
      dot(-1, 4, 7, Colors.white);
      dot(-1, 5, 3.8, const Color(0xffe83f73));
    } else if (symbol is CoffeeSymbol) {
      canvas.scale(1.3);
      canvas.drawCircle(
        const Offset(8, 1),
        4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xffba542d),
      );
      box(-10, -5, 18, 13, 6, const Color(0xffec7744));
      box(-10, -5, 18, 4, 2, const Color(0xffffc34a));
      line(-10, 10, 9, 10, 1.8, muted);
      line(-5, -8, -4, -11, 1.4, muted);
      line(0, -8, 1, -11, 1.4, muted);
    } else if (symbol is BananaSymbol) {
      canvas.drawPath(
        Path()
          ..moveTo(-17, 3)
          ..cubicTo(-2, 10, 11, -1, 11, -14)
          ..cubicTo(23, 7, -1, 25, -17, 3),
        paint..color = const Color(0xffffb621),
      );
      line(11, -13, 9, -16, 4, const Color(0xffaa6327));
    }
  }

  @override
  bool shouldRepaint(_MenuPainter oldDelegate) =>
      symbol != oldDelegate.symbol ||
      ink != oldDelegate.ink ||
      muted != oldDelegate.muted;
}
