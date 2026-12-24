import 'breakfast_scene_widget.dart';
import 'nutrition_icon_widget.dart';
import 'concept_widget.dart';
import 'package:flutter/material.dart';
import 'copy.dart';

final class MealWidget extends StatelessWidget {
  const MealWidget({
    super.key,
    required this.compact,
    this.yogurt = false,
    this.plain = false,
    this.planning = false,
  });
  final bool plain, planning;
  final bool yogurt;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final concept = Concept.of(context);
    final (left, right) = switch (concept) {
      MacroSecret() => (
        copy.breakfast,
        yogurt
            ? '150 kcal'
            : compact
            ? 'Macros'
            : copy.macros,
      ),
      Fitness() =>
        planning
            ? (
                copy.portuguese ? 'Planejar' : 'Plan',
                copy.portuguese ? 'Um passo' : 'One step',
              )
            : compact
            ? (
                copy.portuguese ? '4 dias' : '4 days',
                copy.portuguese ? 'Minha meta' : 'My goal',
              )
            : (
                copy.portuguese ? 'Minha meta' : 'My goal',
                copy.portuguese ? 'Dia 1' : 'Day 1',
              ),
      Camera() =>
        compact
            ? (
                copy.portuguese ? 'Analisar' : 'Analyze',
                copy.portuguese ? 'Frutas' : 'Fruit',
              )
            : (
                copy.portuguese ? 'Analisar foto' : 'Analyze photo',
                copy.portuguese ? 'Panquecas' : 'Pancakes',
              ),
      Menu() => ('07h30', copy.portuguese ? 'Almoço' : 'Lunch'),
    };
    final height = compact ? 174.0 : 315.0;
    return AspectRatio(
      aspectRatio: 350 / height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: FittedBox(
          child: SizedBox(
            width: 350,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: concept is Camera
                      ? BreakfastSceneWidget(
                          compact: compact,
                          plain: plain,
                          photograph: concept.photograph,
                        )
                      : CustomPaint(
                          painter: _PlatePainter(
                            compact,
                            yogurt,
                            concept,
                            planning,
                          ),
                        ),
                ),
                if (!plain)
                  Positioned(
                    left: 14,
                    top: concept is Camera
                        ? (compact ? 15 : 26)
                        : (compact ? 14 : 26),
                    child: MealLabelWidget(
                      label: left,
                      compact: compact,
                      breakfast: true,
                    ),
                  ),
                if (!plain)
                  Positioned(
                    right: 14,
                    bottom: concept is Camera
                        ? (compact ? 14 : 24)
                        : (compact ? 15 : 25),
                    child: MealLabelWidget(
                      label: right,
                      compact: compact,
                      breakfast: false,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class MealLabelWidget extends StatelessWidget {
  const MealLabelWidget({
    super.key,
    required this.label,
    required this.compact,
    required this.breakfast,
  });
  final String label;
  final bool compact, breakfast;
  @override
  Widget build(BuildContext context) {
    final camera = Concept.of(context) is Camera;
    return Transform.rotate(
      angle: breakfast ? -.14 : .1,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: camera && !compact ? 10 : 9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: camera
              ? const [
                  BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 16,
                    offset: Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            if (camera && breakfast)
              NutritionIconWidget(Icons.camera_alt, size: compact ? 21 : 23)
            else
              NutritionIconWidget(switch (Concept.of(context)) {
                Fitness() =>
                  breakfast != compact ? Icons.star : Icons.check_circle,
                Camera() => compact ? Icons.apple : Icons.breakfast_dining,
                Menu() => breakfast ? Icons.local_cafe : Icons.lunch_dining,
                MacroSecret() =>
                  breakfast
                      ? Icons.local_cafe
                      : label == '150 kcal'
                      ? Icons.local_fire_department
                      : Icons.donut_small,
              }, size: compact ? 21 : 23),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: const ['Inter'],
                fontWeight: FontWeight.w500,
                fontSize: compact ? 14 : 16,
                letterSpacing: camera ? -.18 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.compact, this.yogurt, this.concept, this.planning);
  final bool planning;
  final Concept concept;
  final bool yogurt;
  final bool compact;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    void oval(int color, double x, double y, double width, double height) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: width, height: height),
        paint..color = Color(color),
      );
    }

    final premiumPlate = concept is MacroSecret && compact && !yogurt;
    final fitness = concept is Fitness, menu = concept is Menu;
    canvas.drawColor(
      Color(
        fitness
            ? 0xffc0efda
            : menu
            ? 0xffffe3c3
            : 0xffd6e6ff,
      ),
      BlendMode.src,
    );
    oval(
      fitness
          ? 0xff97d8b9
          : menu
          ? 0xffffcb99
          : 0xffafcdff,
      385,
      premiumPlate
          ? -114
          : compact
          ? -108
          : 25,
      300,
      300,
    );
    oval(
      fitness
          ? 0xff51b184
          : menu
          ? 0xfff6a65d
          : 0xff6ba0f7,
      44,
      compact ? 170 : 310,
      302,
      302,
    );
    canvas.translate(175, size.height / 2);
    if (compact) canvas.scale(premiumPlate ? 0.635 : 0.64);
    oval(0x22000000, 3, 13, 222, 222);
    oval(0xfff5f5f5, 0, 0, 222, 222);
    oval(0xffffffff, 0, 0, 194, 194);
    canvas.drawRect(
      premiumPlate
          ? const Rect.fromLTWH(57.5, 19.5, 300, 150)
          : const Rect.fromLTWH(-4, 66, 300, 150),
      paint..color = const Color(0x11000000),
    );
    if (premiumPlate) {
      canvas.translate(2, 3);
      canvas.scale(1.06);
    }
    canvas.rotate(-.16);
    if (fitness && !planning) {
      for (int i = 0; i < 3; i++) {
        oval(
          i == 1 ? 0xffffffff : 0xffee3545,
          0,
          0,
          124 - 36.0 * i,
          124 - 36.0 * i,
        );
      }
      canvas.drawLine(
        Offset.zero,
        const Offset(51, -47),
        Paint()
          ..color = const Color(0xff1f2e47)
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        Path()
          ..moveTo(45, -55)
          ..lineTo(45, -40)
          ..lineTo(61, -40),
        Paint()
          ..color = const Color(0xff1f2e47)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    if (menu || planning) {
      oval(0xffffefc9, 0, -5, 123, 114);
      for (final point in const [
        Offset(12, -30),
        Offset(-24, -20),
        Offset(35, -12),
      ]) {
        oval(0xffc6984d, point.dx, point.dy, 15, 7);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-31, 48, 62, 14),
          const Radius.circular(5),
        ),
        paint..color = const Color(0xff80c7ff),
      );
      canvas.drawArc(
        const Rect.fromLTWH(-66, -63, 132, 120),
        0,
        3.14,
        true,
        paint..color = const Color(0xff276ef1),
      );
      return;
    }
    if (yogurt) {
      canvas.drawPath(
        Path()
          ..moveTo(-54, -33)
          ..lineTo(54, -33)
          ..lineTo(37, 55)
          ..quadraticBezierTo(0, 68, -37, 55),
        paint..color = const Color(0xff7bcdff),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-54, -33)
          ..lineTo(54, -33)
          ..lineTo(44, 24)
          ..lineTo(-44, 24),
        paint..color = const Color(0xff276ef1),
      );
      oval(0xffffffff, 0, -2, 38, 30);
      oval(0xffd6e6ff, 0, -34, 108, 24);
      canvas.drawLine(
        const Offset(16, -32),
        const Offset(40, -65),
        Paint()
          ..color = const Color(0xff1f2e47)
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    for (int i = 2; i >= 0; i--) {
      oval(0xffae501e, 0, 22.0 * i - 13, 124, 46);
      oval(0xffffbb52, 0, 22.0 * i - 24, 124, 46);
    }
    canvas.drawPath(
      Path()
        ..moveTo(-44, -30)
        ..lineTo(-23, -49)
        ..lineTo(35, -32)
        ..lineTo(31, 9)
        ..quadraticBezierTo(14, 17, 16, -19)
        ..lineTo(-15, -17)
        ..lineTo(-17, 0)
        ..quadraticBezierTo(-24, 11, -31, -1)
        ..lineTo(-32, -12)
        ..close(),
      paint..color = const Color(0xffce6c2e),
    );
    oval(0xffe43d44, -10, -42, 43, 38);
    oval(0xff008858, -23, -54, 31, 16);
    oval(0xff1f2e47, 19, -46, 31, 31);
  }

  @override
  bool shouldRepaint(_PlatePainter oldDelegate) =>
      oldDelegate.planning != planning ||
      oldDelegate.compact != compact ||
      oldDelegate.concept != concept ||
      oldDelegate.yogurt != yogurt;
}
