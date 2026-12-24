import 'package:flutter/material.dart';
import '../journey/profile_widget.dart';
import '../journey/journey_widget.dart';
import 'gym_copy.dart';

final class GymMediaWidget extends StatelessWidget {
  const GymMediaWidget({super.key, this.photo, this.welcome = false});
  final ImageProvider<Object>? photo;
  final bool welcome;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 350 / (welcome ? 318 : 162),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(
              color: Color(0xff253249),
              child: Center(
                child: Icon(
                  Icons.fitness_center,
                  size: 64,
                  color: Colors.white70,
                ),
              ),
            ),
            if (photo case final provider?)
              Image(
                image: provider,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            if (welcome) ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: [.62, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 20,
                child: Text(
                  copy.banner,
                  style: const TextStyle(
                    fontFamily: 'UberMove-Bold',
                    fontFamilyFallback: ['Inter'],
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.15,
                    letterSpacing: -.9,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class GymIconWidget extends StatelessWidget {
  const GymIconWidget(this.icon, {super.key, this.size = 36});
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    if (icon == Icons.credit_card) {
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: Container(
            width: size * .91,
            height: size * .66,
            decoration: BoxDecoration(
              color: const Color(0xff276ef1),
              borderRadius: BorderRadius.circular(size * .1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: size * .14),
                Container(color: const Color(0xff172955), height: size * .15),
                Container(
                  margin: EdgeInsets.all(size * .08),
                  width: size * .23,
                  height: size * .12,
                  color: const Color(0xffffdf89),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (icon == Icons.payments) {
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: Container(
            width: size * .9,
            height: size * .66,
            decoration: BoxDecoration(
              color: const Color(0xff007e54),
              borderRadius: BorderRadius.circular(size * .12),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: size * .52,
                decoration: BoxDecoration(
                  color: const Color(0xff4cdd9d),
                  borderRadius: BorderRadius.circular(size * .12),
                ),
                child: Center(
                  child: CircleAvatar(
                    backgroundColor: size > 60
                        ? const Color(0xff007e54)
                        : Colors.white,
                    radius: size * .19,
                    child: Icon(
                      Icons.attach_money,
                      color: size > 60 ? Colors.white : const Color(0xff007e54),
                      size: size * .36,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (icon != Icons.fitness_center && icon != Icons.schedule) {
      return ProfileIconWidget(icon, size: size);
    }
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GymSymbolPainter(icon)),
    );
  }
}

final class _GymSymbolPainter extends CustomPainter {
  const _GymSymbolPainter(this.icon);
  final IconData icon;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 36);
    final paint = Paint();
    if (icon == Icons.schedule) {
      canvas.drawCircle(
        Offset.zero,
        16,
        paint..color = const Color(0xff9975ff),
      );
      canvas.drawCircle(
        Offset.zero,
        12.5,
        paint..color = const Color(0xfff4f0ff),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-1, -9)
          ..lineTo(0, 0)
          ..lineTo(7, 4),
        paint
          ..color = const Color(0xff23164b)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      return;
    }
    canvas.rotate(-.68);
    canvas.drawRect(
      const Rect.fromLTWH(-17, -2, 34, 4),
      paint..color = const Color(0xff142447),
    );
    for (final side in [-1, 1]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(side * 10.5, 0), width: 8, height: 24),
          const Radius.circular(2),
        ),
        paint..color = const Color(0xff276ef1),
      );
    }
  }

  @override
  bool shouldRepaint(_GymSymbolPainter oldDelegate) => oldDelegate.icon != icon;
}

final class GymReminderBannerWidget extends StatelessWidget {
  const GymReminderBannerWidget({super.key, required this.time});
  final String time;
  @override
  Widget build(BuildContext context) => Container(
    height: 145,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      color: const Color(0xffd9e8ff),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(
          child: FractionallySizedBox(
            widthFactor: .57,
            alignment: Alignment.centerLeft,
            child: ColoredBox(color: Color(0xff6999f4)),
          ),
        ),
        const Positioned.fill(
          child: Align(
            alignment: Alignment.bottomRight,
            child: FractionallySizedBox(
              widthFactor: .355,
              heightFactor: .51,
              child: ColoredBox(color: Color(0xffcad9ed)),
            ),
          ),
        ),
        const CircleAvatar(
          radius: 59,
          backgroundColor: Color(0xffe6e6e6),
          child: CircleAvatar(
            radius: 49,
            backgroundColor: Colors.white,
            child: GymIconWidget(Icons.schedule, size: 84),
          ),
        ),
        for (final (icon, label, start) in [
          (Icons.bolt, GymCopy.of(context).training, true),
          (Icons.check_circle, time, false),
        ])
          PositionedDirectional(
            start: start ? 14 : null,
            end: start ? null : 14,
            top: start ? 14 : null,
            bottom: start ? null : 14,
            child: Transform.rotate(
              angle: start ? -.14 : .1,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    GymIconWidget(icon, size: 24),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(color: Colors.black, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

final class GymLineWidget extends StatelessWidget {
  final int titleFlex;
  final bool emphasized;
  final double iconSize;
  const GymLineWidget({
    this.titleFlex = 1,
    this.emphasized = false,
    this.iconSize = 30,
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? detail;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 55),
      child: Row(
        children: [
          GymIconWidget(icon, size: iconSize),
          const SizedBox(width: 12),
          Expanded(
            flex: titleFlex,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyTextWidget(
                  title,
                  16,
                  22,
                  strong: emphasized,
                  tracking: -.25,
                ),
                if (detail case final text?)
                  JourneyTextWidget(text, 14, 20, muted: true, tracking: -.29),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

final class GymAdjustmentsWidget extends StatelessWidget {
  const GymAdjustmentsWidget({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(22),
    painter: _AdjustmentsPainter(
      IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface,
    ),
  );
}

final class _AdjustmentsPainter extends CustomPainter {
  const _AdjustmentsPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final (x, y) in const [(8.0, 6.0), (14.0, 16.0)]) {
      canvas.drawLine(Offset(2, y), Offset(x - 2, y), brush);
      canvas.drawLine(Offset(x + 2, y), Offset(20, y), brush);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 4, height: 4),
        brush,
      );
    }
  }

  @override
  bool shouldRepaint(_AdjustmentsPainter oldDelegate) =>
      oldDelegate.color != color;
}
