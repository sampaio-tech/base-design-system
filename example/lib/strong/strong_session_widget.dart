import 'dart:math' as math;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/training_media_widget.dart';
import 'strong_stage.dart';

@immutable
sealed class SessionPalette {
  const SessionPalette();
  static SessionPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const NightSession()
      : const DaySession();
  Color get action;
  Color get foreground;
  Color get surface;
  Color get hint;
  Color get completed;
  Color get check;
  Color get rule;
  Color get award;
}

final class DaySession extends SessionPalette {
  const DaySession();
  @override
  Color get action => const Color(0xff164fd8);
  @override
  Color get foreground => Colors.white;
  @override
  Color get surface => const Color(0xfff1f3f7);
  @override
  Color get hint => const Color(0xffeaf1ff);
  @override
  Color get completed => const Color(0xffe3f8ef);
  @override
  Color get check => const Color(0xff007451);
  @override
  Color get rule => const Color(0xffdfe4ed);
  @override
  Color get award => const Color(0xfffff4d8);
}

final class NightSession extends SessionPalette {
  const NightSession();
  @override
  Color get action => const Color(0xff81acff);
  @override
  Color get foreground => const Color(0xff061632);
  @override
  Color get surface => const Color(0xff1c202a);
  @override
  Color get hint => const Color(0xff122443);
  @override
  Color get completed => const Color(0xff0c3029);
  @override
  Color get check => const Color(0xff54e2b0);
  @override
  Color get rule => const Color(0xff303641);
  @override
  Color get award => const Color(0xff30230e);
}

final class StrongSessionActionWidget extends StatelessWidget {
  const StrongSessionActionWidget({
    super.key,
    required this.stage,
    required this.label,
    required this.onPressed,
  });
  final StrongStage stage;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = SessionPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: palette.rule, height: 1),
        const SizedBox(height: 13),
        FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: palette.action,
            foregroundColor: palette.foreground,
            animationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 100),
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomPaint(
                size: const Size.square(32),
                painter: SessionMark(stage, palette.foreground),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'RecipeAction',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                    height: 1.22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class SessionMark extends CustomPainter {
  const SessionMark(this.stage, this.ink);
  final StrongStage? stage;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);
    final brush = Paint()..strokeCap = StrokeCap.round;
    void line(
      double x,
      double y,
      double endX,
      double endY,
      double width,
      Color color,
    ) {
      brush
        ..strokeWidth = width
        ..color = color;
      canvas.drawLine(Offset(x, y), Offset(endX, endY), brush);
    }

    const navy = Color(0xff182e75);
    const gold = Color(0xffffc238);
    if (stage is StrongWorkout) {
      canvas.drawCircle(
        const Offset(16, 16),
        16,
        brush..color = const Color(0xffdceeff),
      );
      line(3, 16, 29, 16, 4, navy);
      for (final x in [8.0, 24.0]) {
        line(x, 9, x, 23, 6, navy);
        line(x, 9, x, 11, 5, const Color(0xff79cafa));
      }
      canvas.drawCircle(const Offset(25, 8), 7, brush..color = gold);
      line(22, 8, 28, 8, 2, navy);
      line(25, 5, 25, 11, 2, navy);
    } else if (stage is StrongRest) {
      for (final x in [8.0, 17.0]) {
        line(x, 9, x + 7, 16, 3, ink);
        line(x, 23, x + 7, 16, 3, ink);
      }
    } else if (stage is StrongFinish) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(4, 3, 22, 26),
          const Radius.circular(4),
        ),
        brush..color = const Color(0xffe8f8ff),
      );
      line(11, 4, 19, 4, 6, navy);
      line(9, 12, 20, 12, 2, navy);
      line(9, 17, 14, 17, 2, navy);
      canvas.drawCircle(
        const Offset(23, 22),
        9,
        brush..color = const Color(0xff006746),
      );
      line(19, 22, 22, 25, 2, Colors.white);
      line(22, 25, 27, 19, 2, Colors.white);
    } else {
      for (final sign in [-1.0, 1.0]) {
        line(16, 14, 16 + sign * 7, 28, 7, const Color(0xff255cf4));
      }
      canvas.drawCircle(const Offset(16, 13), 13, brush..color = gold);
      canvas.drawCircle(
        const Offset(16, 13),
        10,
        brush..color = const Color(0xffffe79e),
      );
      final star = Path()..moveTo(16, 5);
      for (var index = 1; index < 10; index++) {
        final angle = math.pi * index / 5;
        final radius = index.isEven ? 8 : 4;
        star.lineTo(
          16 + math.sin(angle) * radius,
          13 - math.cos(angle) * radius,
        );
      }
      canvas.drawPath(star..close(), brush..color = const Color(0xffa04a00));
    }
  }

  @override
  bool shouldRepaint(SessionMark oldDelegate) =>
      oldDelegate.stage != stage || oldDelegate.ink != ink;
}

final class StrongMovementWidget extends StatelessWidget {
  const StrongMovementWidget({
    super.key,
    required this.image,
    required this.title,
    required this.detail,
    required this.onTap,
    this.load,
  });
  final ImageProvider<Object>? image;
  final String title, detail;
  final String? load;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            WorkoutPictureWidget(image: image, height: 66, thumbnail: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    children: [
                      Text(detail, style: const TextStyle(fontSize: 15)),
                      if (load case final value?)
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const BaseIconWidget(BaseIconData.chevronRight, size: 26),
          ],
        ),
      ),
    ),
  );
}
