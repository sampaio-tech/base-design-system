import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';

const phaseColors = [
  Color(0xffffab61),
  Color(0xff70e4a2),
  Color(0xffb5a1ff),
  Color(0xff81bdff),
  Color(0xffffd86a),
];
const sportColors = [
  phaseColorsGreen,
  Color(0xffffab61),
  Color(0xffb5a1ff),
  Color(0xff81bdff),
  Color(0xffff847f),
];
const phaseColorsGreen = Color(0xff70e4a2);
const ink = Color(0xff0f0f0f);

final class IntervalRowWidget extends StatelessWidget {
  const IntervalRowWidget(
    this.title, {
    super.key,
    this.value,
    this.detail,
    this.icon,
    this.color,
    this.onTap,
    this.arrow = false,
    this.trailing,
    this.height = 59.3,
  });
  final String title;
  final String? value, detail;
  final Color? color;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool arrow;
  final Widget? trailing;
  final double height;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: BoxConstraints(minHeight: height),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: BaseThemeWidget.of(context).colors.borderOpaque,
            width: .7,
          ),
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            if (icon == Icons.nightlight)
              const Icon(Icons.nightlight, color: Color(0xff7546ed), size: 30)
            else if (icon == Icons.show_chart)
              const GymIconWidget(Icons.monitor_heart, size: 30)
            else
              GymIconWidget(icon!, size: 30),
            const SizedBox(width: 12),
          ],
          if (color != null) ...[
            Container(
              width: 6,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyTextWidget(title, 16, 22, tracking: -.3),
                if (detail != null)
                  JourneyTextWidget(detail!, 14, 20, muted: true),
              ],
            ),
          ),
          if (value != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * .4,
              ),
              child: JourneyTextWidget(value!, 16, 22, tracking: -.35),
            ),
          if (arrow)
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 10),
              child: Icon(Icons.chevron_right, size: 18),
            ),
          ?trailing,
        ],
      ),
    ),
  );
}

final class IntervalStatsWidget extends StatelessWidget {
  const IntervalStatsWidget(
    this.values,
    this.labels, {
    super.key,
    this.watch = false,
  });
  final List<String> values, labels;
  final bool watch;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, value) in values.indexed) ...[
        if (i > 0)
          SizedBox(
            height: 48,
            child: VerticalDivider(
              width: 1,
              color: watch
                  ? Colors.white24
                  : BaseThemeWidget.of(context).colors.borderOpaque,
            ),
          ),
        Expanded(
          child: Column(
            children: [
              if (watch) ...[
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    color: Colors.white60,
                    height: 1.5,
                  ),
                ),
              ] else ...[
                JourneyTextWidget(
                  value,
                  24,
                  30,
                  bold: true,
                  center: true,
                  tracking: -1,
                ),
                JourneyTextWidget(labels[i], 14, 20, muted: true, center: true),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

final class PhaseRingWidget extends StatelessWidget {
  const PhaseRingWidget(
    this.routine,
    this.label, {
    super.key,
    this.watch = false,
    this.work = false,
    this.palette = phaseColors,
    this.onTap,
  });
  final Routine routine;
  final String label;
  final bool watch, work;
  final List<Color> palette;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Center(
    child: InkWell(
      onTap: onTap,
      child: SizedBox.square(
        dimension: watch ? 164 : 252,
        child: CustomPaint(
          painter: _PhaseRingPainter(routine, palette),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: .79,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(
                      clockText(work ? routine.work : routine.total),
                      style: TextStyle(
                        fontFamily: 'UberMove-Bold',
                        fontFamilyFallback: const ['Inter'],
                        fontWeight: FontWeight.bold,
                        fontSize: watch ? 40 : 60,
                        letterSpacing: watch ? -1.8 : -2.8,
                        height: 1.12,
                        color: watch
                            ? Colors.white
                            : BaseThemeWidget.of(context).colors.contentPrimary,
                      ),
                    ),
                    if (watch)
                      Text(
                        label,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      )
                    else
                      JourneyTextWidget(label, 16, 24, muted: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

final class _PhaseRingPainter extends CustomPainter {
  const _PhaseRingPainter(this.routine, this.palette);
  final Routine routine;
  final List<Color> palette;
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * .076;
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final weights = [
      routine.warm,
      routine.count * routine.work,
      routine.count * routine.rest + (routine.cycles - 1) * routine.gap,
      routine.cool,
    ].map((v) => v == 0 ? 0.0 : math.max(.068, v / routine.total)).toList();
    final sum = weights.reduce((a, b) => a + b);
    double angle = -math.pi / 2;
    for (final (i, w) in weights.indexed) {
      if (w == 0) continue;
      final arc = 2 * math.pi * w / sum;
      canvas.drawArc(rect, angle, arc - .09, false, paint..color = palette[i]);
      angle += arc;
    }
  }

  @override
  bool shouldRepaint(_PhaseRingPainter old) =>
      routine != old.routine || palette != old.palette;
}

final class WeekChartWidget extends StatelessWidget {
  const WeekChartWidget(this.totals, {super.key, this.watch = false});
  final List<int> totals;
  final bool watch;
  @override
  Widget build(BuildContext context) {
    final max = totals.reduce(math.max).clamp(1, 1 << 30);
    return SizedBox(
      height: 116,
      child: Row(
        children: [
          for (final (i, n) in totals.indexed)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Container(
                      width: 17,
                      height: n == 0 ? 4 : 90 * n / max,
                      decoration: BoxDecoration(
                        color: n == 0
                            ? (watch
                                  ? Colors.white24
                                  : BaseThemeWidget.of(
                                      context,
                                    ).colors.borderOpaque)
                            : sportColors[[0, 1, 0, 2, 0, 0, 3][i]],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    IntervalCopy.of(context).weekday[i],
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: watch
                          ? Colors.white
                          : BaseThemeWidget.of(context).colors.contentPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

final class SetProgressWidget extends StatelessWidget {
  const SetProgressWidget(this.segment, this.rounds, {super.key, this.color});
  final Segment segment;
  final int rounds;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (int i = 0; i < rounds; i++)
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: math.min(2, 32 / rounds)),
            height: color == null ? 12 : 8,
            decoration: BoxDecoration(
              color: i < segment.round
                  ? (color ?? ink)
                  : (color == null ? Colors.black12 : const Color(0xff37373b)),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
    ],
  );
}

final class ClockFaceWidget extends StatelessWidget {
  const ClockFaceWidget(
    this.run,
    this.palette, {
    super.key,
    this.preview = false,
  });
  final IntervalRun run;
  final List<Color> palette;
  final bool preview;
  @override
  Widget build(BuildContext context) {
    final copy = IntervalCopy.of(context), segment = run.current;
    final label = run.paused ? copy.paused : copy.phases[segment.phase.index];
    final layout = TextStyle(
      fontFamily: 'UberMove-Bold',
      fontFamilyFallback: const ['Inter'],
      fontWeight: FontWeight.bold,
      color: ink,
      fontSize: 28,
      height: 1.2,
      letterSpacing: -1,
    );
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : BaseMotion.short.duration,
      curve: Curves.easeOut,
      height: preview ? 196 : 322,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: palette[run.paused ? 4 : segment.phase.index],
        borderRadius: BorderRadius.circular(26),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!preview) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final item in [
                      '${copy.round} ${segment.round}/${run.routine.rounds}',
                      '${copy.cycle} ${segment.cycle}/${run.routine.cycles}',
                    ])
                      Flexible(
                        child: Text(
                          item,
                          style: layout.copyWith(
                            fontSize: 16,
                            height: 1.25,
                            letterSpacing: -.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 38),
              FittedBox(child: Text(label, style: layout)),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                clockText(run.left),
                style: layout.copyWith(
                  fontSize: 96,
                  letterSpacing: -3.9,
                  height: 1.19,
                ),
              ),
            ),
            if (preview)
              Text(label, style: layout.copyWith(fontSize: 24))
            else ...[
              const SizedBox(height: 30),
              SetProgressWidget(segment, run.routine.rounds),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }
}

final class RunSummaryWidget extends StatelessWidget {
  const RunSummaryWidget(this.run, {super.key});
  final IntervalRun run;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context);
    final next = run.next;
    final upcoming = run.paused
        ? '${c.controls.last} ${c.phases[run.current.phase.index].toLowerCase()}'
        : next == null
        ? c.last
        : '${c.phases[next.phase.index]} · ${clockText(next.duration)}';
    return Column(
      children: [
        const SizedBox(height: 20),
        IntervalStatsWidget(
          [clockText(run.elapsed), clockText(run.routine.total - run.elapsed)],
          [c.elapsed, c.remaining],
        ),
        const SizedBox(height: 19),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: JourneyTextWidget(
                c.next,
                24,
                30,
                bold: true,
                tracking: -.9,
              ),
            ),
            Flexible(child: JourneyTextWidget(upcoming, 14, 20, muted: true)),
          ],
        ),
        const SizedBox(height: 29),
      ],
    );
  }
}

final class RunControlsWidget extends StatelessWidget {
  const RunControlsWidget(
    this.run, {
    super.key,
    required this.onChange,
    required this.onPlaylist,
  });
  final IntervalRun run;
  final ValueChanged<IntervalRun> onChange;
  final VoidCallback onPlaylist;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final i in [0, 1, 2])
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 340 ? 10 : 14,
                ),
                child: IconButton.filled(
                  tooltip: [
                    c.controls.first,
                    run.paused ? c.controls.last : c.pause,
                    c.controls[1],
                  ][i],
                  style: IconButton.styleFrom(
                    backgroundColor: i == 1
                        ? colors.contentPrimary
                        : colors.backgroundSecondary,
                    foregroundColor: i == 1
                        ? colors.backgroundPrimary
                        : colors.contentPrimary,
                    fixedSize: Size.square(i == 1 ? 88 : 56),
                  ),
                  onPressed: () =>
                      onChange([run.previous, run.toggle, run.skip][i]()),
                  icon: i == 1 && !run.paused
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final _ in [0, 1])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Container(
                                  width: 3,
                                  height: 26,
                                  color: colors.backgroundPrimary,
                                ),
                              ),
                          ],
                        )
                      : Icon(
                          [
                            Icons.chevron_left,
                            run.paused
                                ? Icons.play_arrow_outlined
                                : Icons.pause,
                            Icons.chevron_right,
                          ][i],
                          size: i == 1 ? 42 : 24,
                        ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onPlaylist,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.music_note_outlined),
                const SizedBox(width: 16),
                Flexible(child: JourneyTextWidget(c.playlist, 16, 22)),
                const SizedBox(width: 12),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
