import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';

final class ReportChartWidget extends StatelessWidget {
  final Color? tint;
  const ReportChartWidget({
    this.tint,
    super.key,
    required this.values,
    required this.labels,
    required this.description,
    this.line = false,
    this.orange = false,
  });
  final List<double> values;
  final List<String> labels;
  final String description;
  final bool line, orange;
  @override
  Widget build(BuildContext context) {
    final color =
        tint ?? (orange ? const Color(0xfffa8035) : const Color(0xff397bff));
    return Column(
      children: [
        Semantics(
          label: description,
          image: true,
          child: SizedBox(
            height: line ? 104 : 96,
            width: double.infinity,
            child: line
                ? CustomPaint(
                    painter: _TrendPainter(
                      values,
                      color,
                      BaseThemeWidget.of(context).colors.borderOpaque,
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final v in values)
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 17,
                              height: v * 96,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: line ? 26 : 6),
        Row(
          mainAxisAlignment: line && labels.length == 1
              ? MainAxisAlignment.center
              : MainAxisAlignment.spaceBetween,
          children: [
            for (final label in labels)
              if (line)
                Flexible(child: JourneyTextWidget(label, 14, 20, muted: true))
              else
                Expanded(child: JourneyTextWidget(label, 13, 20, center: true)),
          ],
        ),
      ],
    );
  }
}

final class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.values, this.color, this.grid);
  final List<double> values;
  final Color color, grid;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = grid;
    for (final y in [0.0, .5, 1.0]) {
      canvas.drawLine(
        Offset(0, y * size.height),
        Offset(size.width, y * size.height),
        pen..strokeWidth = 1,
      );
    }
    if (values.length == 1) {
      canvas.drawCircle(
        Offset(size.width / 2, size.height * (1 - values.single)),
        4,
        pen..color = color,
      );
      return;
    }
    final points = [
      for (final (index, v) in values.indexed)
        Offset(
          9 + (size.width - 18) * index / (values.length - 1),
          size.height * (1 - v),
        ),
    ];
    canvas.drawPath(
      Path()..addPolygon([
        ...points,
        Offset(points.last.dx, size.height),
        Offset(points.first.dx, size.height),
      ], true),
      pen..color = color.withValues(alpha: .09),
    );
    canvas.drawPath(
      Path()..addPolygon(points, false),
      pen
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    for (final point in points) {
      canvas.drawCircle(point, 4, pen..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.grid != grid;
}

final class MuscleMapWidget extends StatelessWidget {
  const MuscleMapWidget({super.key, required this.description});
  final String description;
  @override
  Widget build(BuildContext context) => Semantics(
    label: description,
    image: true,
    child: Container(
      height: 288,
      decoration: BoxDecoration(
        color: BaseThemeWidget.of(context).colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final back in [false, true])
            Flexible(
              child: FittedBox(
                child: CustomPaint(
                  size: const Size(138, 264),
                  painter: _MusclePainter(
                    back,
                    BaseThemeWidget.of(context).colors.backgroundSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

final class _MusclePainter extends CustomPainter {
  const _MusclePainter(this.back, this.outline);
  final Color outline;
  final bool back;
  @override
  void paint(Canvas canvas, Size size) {
    const base = Color(0xffaeb9c4),
        high = Color(0xffef6469),
        medium = Color(0xffff9456),
        low = Color(0xff74d6b0);
    final brush = Paint();
    void region(Color color, List<Offset> points) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(
        path,
        brush
          ..color = color
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        brush
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    canvas.translate(back ? 70 : 68, 0);
    canvas.drawOval(const Rect.fromLTWH(-14, 1, 28, 38), brush..color = base);
    for (final direction in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(direction, 1);
      canvas.drawPath(
        Path()
          ..moveTo(-1, 25)
          ..lineTo(8, 25)
          ..lineTo(9, 40)
          ..lineTo(35, 52)
          ..lineTo(53, 126)
          ..lineTo(61, 146)
          ..lineTo(50, 150)
          ..lineTo(31, 94)
          ..lineTo(19, 120)
          ..lineTo(25, 141)
          ..lineTo(20, 190)
          ..lineTo(17, 247)
          ..lineTo(25, 259)
          ..lineTo(23, 263)
          ..lineTo(6, 262)
          ..lineTo(0, 140)
          ..lineTo(-1, 140)
          ..close(),
        brush
          ..color = base
          ..style = PaintingStyle.fill,
      );
      region(medium, const [
        Offset(19, 45),
        Offset(32, 48),
        Offset(39, 64),
        Offset(27, 69),
      ]);
      region(high, const [
        Offset(27, 69),
        Offset(39, 64),
        Offset(44, 91),
        Offset(35, 96),
      ]);
      region(low, const [
        Offset(35, 96),
        Offset(44, 91),
        Offset(53, 130),
        Offset(46, 134),
      ]);
      if (back) {
        region(medium, const [
          Offset(1, 41),
          Offset(19, 45),
          Offset(27, 69),
          Offset(18, 108),
          Offset(2, 92),
        ]);
        region(low, const [
          Offset(0, 99),
          Offset(18, 109),
          Offset(22, 134),
          Offset(0, 138),
        ]);
      } else {
        region(high, const [
          Offset(2, 54),
          Offset(19, 49),
          Offset(27, 70),
          Offset(18, 82),
          Offset(1, 79),
        ]);
        region(low, const [
          Offset(1, 83),
          Offset(15, 85),
          Offset(13, 122),
          Offset(0, 131),
        ]);
      }
      region(low, const [
        Offset(2, 140),
        Offset(21, 135),
        Offset(24, 159),
        Offset(18, 189),
        Offset(9, 189),
      ]);
      region(low, const [
        Offset(9, 202),
        Offset(19, 198),
        Offset(15, 237),
        Offset(10, 239),
      ]);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MusclePainter oldDelegate) =>
      oldDelegate.back != back || oldDelegate.outline != outline;
}
