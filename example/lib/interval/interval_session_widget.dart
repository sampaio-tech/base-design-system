import 'dart:ui' as ui show FontFeature;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'interval_copy.dart';
import 'interval_data.dart';

@immutable
sealed class IntervalAppearance {
  const IntervalAppearance();
  static IntervalAppearance of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const DarkIntervalAppearance()
      : const LightIntervalAppearance();
  Color get ink => const Color(0xff0a171a);
  Color get mint => const Color(0xff58f1b2);
  Color get muted;
  Color get surface;
  List<Color> get phases => const [
    Color(0xffff9a4d),
    Color(0xff58f1b2),
    Color(0xffbeacff),
    Color(0xff71b9ff),
    Color(0xffffda62),
  ];
  List<Color> get ring;
}

final class DarkIntervalAppearance extends IntervalAppearance {
  const DarkIntervalAppearance();
  @override
  Color get muted => const Color(0xffb9c2cc);
  @override
  Color get surface => const Color(0xff24282f);
  @override
  List<Color> get ring => phases;
}

final class LightIntervalAppearance extends IntervalAppearance {
  const LightIntervalAppearance();
  @override
  Color get muted => const Color(0xff505965);
  @override
  Color get surface => const Color(0xffeceff3);
  @override
  List<Color> get ring => const [
    Color(0xffe7761d),
    Color(0xff00976a),
    Color(0xff8460ed),
    Color(0xff2782dc),
    Color(0xffffda62),
  ];
}

final class IntervalLabelWidget extends StatelessWidget {
  const IntervalLabelWidget(
    this.label,
    this.size, {
    super.key,
    this.color,
    this.bold = true,
    this.center = false,
  });
  final String label;
  final double size;
  final Color? color;
  final bool bold, center;

  @override
  Widget build(BuildContext context) => Text(
    label,
    textAlign: center ? TextAlign.center : TextAlign.start,
    style: TextStyle(
      color: color ?? BaseThemeWidget.of(context).colors.contentPrimary,
      fontSize: size,
      height: 1.2,
      fontFamily: bold ? 'RecipeAction' : 'Inter',
      fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
      fontFeatures: const [ui.FontFeature.tabularFigures()],
    ),
  );
}

final class PhaseSymbolWidget extends StatelessWidget {
  const PhaseSymbolWidget(this.phase, {super.key, this.color, this.size = 24});
  final Phase phase;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _PhasePainter(phase, color ?? IntervalAppearance.of(context).ink),
  );
}

final class _PhasePainter extends CustomPainter {
  const _PhasePainter(this.phase, this.color);
  final Phase phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3;
    switch (phase) {
      case Effort():
        canvas.drawPath(
          Path()
            ..moveTo(15, 0)
            ..lineTo(3, 14)
            ..lineTo(11, 14)
            ..lineTo(8, 24)
            ..lineTo(22, 9)
            ..lineTo(14, 9)
            ..close(),
          paint,
        );
      case Recovery():
        paint.style = PaintingStyle.stroke;
        for (final offset in [8.0, 15.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(2, offset)
              ..cubicTo(8, offset - 10, 15, offset + 10, 22, offset),
            paint,
          );
        }
      case Warmup():
        paint.strokeWidth = 4;
        for (final x in [5.0, 12.0, 19.0]) {
          final y = x == 12 ? 4.0 : 10.0;
          canvas.drawLine(Offset(x, y), Offset(x, y + 9), paint);
        }
      case Cooldown():
        paint.style = PaintingStyle.stroke;
        for (final y in [6.0, 13.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(5, y)
              ..lineTo(12, y + 5)
              ..lineTo(19, y),
            paint,
          );
        }
      case BetweenCycles():
        paint.strokeWidth = 4;
        for (final x in [8.0, 16.0]) {
          canvas.drawLine(Offset(x, 5), Offset(x, 19), paint);
        }
    }
  }

  @override
  bool shouldRepaint(_PhasePainter oldDelegate) =>
      phase != oldDelegate.phase || color != oldDelegate.color;
}

final class IntervalTotalsWidget extends StatelessWidget {
  const IntervalTotalsWidget(this.entries, {super.key});
  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, entry) in entries.indexed) ...[
        if (index > 0)
          const SizedBox(height: 45, child: VerticalDivider(width: 1)),
        Expanded(
          child: MergeSemantics(
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: IntervalLabelWidget(
                    entry.$1,
                    entries.length == 2 ? 32 : 26,
                  ),
                ),
                const SizedBox(height: 4),
                IntervalLabelWidget(
                  entry.$2,
                  entries.length == 2 ? 14 : 13,
                  color: IntervalAppearance.of(context).muted,
                  center: true,
                  bold: false,
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

final class IntervalBreakdownWidget extends StatelessWidget {
  const IntervalBreakdownWidget({
    super.key,
    required this.routine,
    required this.palette,
    this.onEdit,
  });
  final Routine routine;
  final List<int> palette;
  final ValueChanged<Phase>? onEdit;

  @override
  Widget build(BuildContext context) {
    final copy = IntervalCopy.of(context);
    final appearance = IntervalAppearance.of(context);
    final work = routine.count * routine.work;
    final recovery = routine.count * routine.rest;
    final rows = <(Phase, String, int)>[
      if (onEdit == null) ...[
        (const Effort(), copy.phases[1], work),
        (const Recovery(), copy.phases[2], recovery),
        (
          const Warmup(),
          routine.gap == 0 ? copy.combined : copy.other,
          routine.total - work - recovery,
        ),
      ] else
        for (final phase in Phase.order)
          if (routine.seconds(phase) > 0)
            (phase, copy.phases[phase.index], routine.seconds(phase)),
    ];
    return Column(
      children: [
        for (final (index, (phase, label, seconds)) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, indent: 50),
          MergeSemantics(
            child: InkWell(
              onTap: onEdit == null ? null : () => onEdit!(phase),
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: appearance.phases[palette[phase.index]],
                      child: PhaseSymbolWidget(phase),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: IntervalLabelWidget(label, 16, bold: false),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * .27,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: IntervalLabelWidget(clockText(seconds), 18),
                      ),
                    ),
                    if (onEdit != null) ...[
                      const SizedBox(width: 7),
                      const BaseIconWidget(BaseIconData.following, size: 26),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

final class IntervalActionWidget extends StatelessWidget {
  const IntervalActionWidget({
    super.key,
    required this.label,
    required this.onPressed,
    required this.completed,
    this.onShare,
    this.editing = false,
  });
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onShare;
  final bool completed, editing;

  @override
  Widget build(BuildContext context) {
    final appearance = IntervalAppearance.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 15),
        BasePressButtonWidget(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 58),
            backgroundColor: appearance.mint,
            foregroundColor: appearance.ink,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          onPressed: onPressed,
          child: Row(
            children: [
              const SizedBox(width: 32),
              Expanded(
                child: IntervalLabelWidget(
                  label,
                  18,
                  center: true,
                  color: appearance.ink,
                ),
              ),
              BaseIconWidget(
                editing
                    ? BaseIconData.edit
                    : completed
                    ? BaseIconData.check
                    : BaseIconData.triangleRight,
                size: editing ? 24 : 32,
                color: appearance.ink,
              ),
            ],
          ),
        ),
        if (onShare != null)
          TextButton.icon(
            onPressed: onShare,
            icon: const BaseIconWidget(BaseIconData.share, size: 21),
            label: IntervalLabelWidget(
              IntervalCopy.of(context).share,
              16,
              bold: false,
            ),
          ),
      ],
    );
  }
}
