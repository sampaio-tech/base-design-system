import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_session_widget.dart';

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
    this.session = false,
    this.complete = false,
    this.onTap,
  });
  final Routine routine;
  final String label;
  final bool watch, work, session, complete;
  final List<Color> palette;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Center(
    child: InkWell(
      onTap: onTap,
      child: SizedBox.square(
        dimension: session
            ? (complete ? 219 : 243)
            : watch
            ? 164
            : 252,
        child: CustomPaint(
          painter: _PhaseRingPainter(routine, palette, session),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: .79,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    if (session) ...[
                      if (!complete) ...[
                        BaseIconWidget(
                          BaseIconData.timer,
                          size: 25,
                          color: IntervalAppearance.of(context).muted,
                        ),
                        const SizedBox(height: 8),
                      ],
                      IntervalLabelWidget(
                        clockText(routine.total),
                        complete ? 48 : 55,
                      ),
                      const SizedBox(height: 6),
                      IntervalLabelWidget(
                        label,
                        15,
                        color: IntervalAppearance.of(context).muted,
                        bold: false,
                      ),
                    ] else ...[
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
                              : BaseThemeWidget.of(
                                  context,
                                ).colors.contentPrimary,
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
  const _PhaseRingPainter(this.routine, this.palette, this.session);
  final bool session;
  final Routine routine;
  final List<Color> palette;
  @override
  void paint(Canvas canvas, Size size) {
    final width = session ? 17.0 : size.width * .076;
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final weights =
        [
              routine.warm,
              routine.count * routine.work,
              routine.count * routine.rest + (routine.cycles - 1) * routine.gap,
              routine.cool,
            ]
            .map(
              (v) => v == 0
                  ? 0.0
                  : math.max(session ? 0.0 : .068, v / routine.total),
            )
            .toList();
    final sum = weights.reduce((a, b) => a + b);
    double angle = -math.pi / 2;
    for (final (i, w) in weights.indexed) {
      if (w == 0) continue;
      final arc = 2 * math.pi * w / sum;
      final gap = session ? math.min(.056, arc / 3) : .09;
      canvas.drawArc(
        rect,
        angle + (session ? gap / 2 : 0),
        arc - gap,
        false,
        paint..color = palette[i],
      );
      angle += arc;
    }
  }

  @override
  bool shouldRepaint(_PhaseRingPainter old) =>
      session != old.session ||
      routine != old.routine ||
      palette != old.palette;
}

final class WeekChartWidget extends StatelessWidget {
  const WeekChartWidget(
    this.totals, {
    super.key,
    this.watch = false,
    this.colors,
  });
  final List<Color>? colors;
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
                            : colors?[i] ??
                                  sportColors[[0, 1, 0, 2, 0, 0, 3][i]],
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
  const SetProgressWidget(
    this.segment,
    this.rounds, {
    super.key,
    this.color,
    this.track,
  });
  final Segment segment;
  final int rounds;
  final Color? color, track;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (int i = 0; i < rounds; i++)
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: math.min(2, 32 / rounds)),
            height: track != null
                ? 10
                : color == null
                ? 12
                : 8,
            decoration: BoxDecoration(
              color: i < segment.round
                  ? (color ?? ink)
                  : track ??
                        (color == null
                            ? Colors.black12
                            : const Color(0xff37373b)),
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
    if (preview) {
      const layout = TextStyle(
        fontFamily: 'UberMove-Bold',
        fontFamilyFallback: ['Inter'],
        fontWeight: FontWeight.bold,
        color: ink,
        height: 1.2,
        letterSpacing: -1,
      );
      return AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        curve: Curves.easeOut,
        height: 196,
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
              Text(label, style: layout.copyWith(fontSize: 24)),
            ],
          ),
        ),
      );
    }
    final appearance = IntervalAppearance.of(context);
    final phase = run.paused ? const BetweenCycles() : segment.phase;
    final foreground = appearance.ink;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      constraints: const BoxConstraints(minHeight: 355),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: palette[phase.index],
        borderRadius: BorderRadius.circular(27),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in [
                '${copy.round} ${segment.round}/${run.routine.rounds}',
                '${copy.cycle} ${segment.cycle}/${run.routine.cycles}',
              ])
                Flexible(
                  child: IntervalLabelWidget(item, 17, color: foreground),
                ),
            ],
          ),
          const SizedBox(height: 36),
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PhaseSymbolWidget(phase, size: 31),
                const SizedBox(width: 10),
                Flexible(
                  child: IntervalLabelWidget(
                    label,
                    28,
                    color: foreground,
                    center: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: IntervalLabelWidget(
              clockText(run.left),
              107,
              color: foreground,
            ),
          ),
          const SizedBox(height: 48),
          SetProgressWidget(
            segment,
            run.routine.rounds,
            color: foreground,
            track: foreground.withValues(alpha: .48),
          ),
        ],
      ),
    );
  }
}

final class RunSummaryWidget extends StatelessWidget {
  const RunSummaryWidget(this.run, this.palette, {super.key});
  final IntervalRun run;
  final List<Color> palette;

  @override
  Widget build(BuildContext context) {
    final copy = IntervalCopy.of(context);
    final next = run.next;
    final phase = run.paused ? run.current.phase : next?.phase;
    final upcoming = run.paused
        ? '${copy.controls.last} ${copy.phases[run.current.phase.index].toLowerCase()}'
        : next == null
        ? copy.last
        : copy.phases[next.phase.index];
    return Column(
      children: [
        const SizedBox(height: 28),
        IntervalTotalsWidget([
          (clockText(run.elapsed), copy.elapsed),
          (clockText(run.routine.total - run.elapsed), copy.remaining),
        ]),
        const SizedBox(height: 25),
        const Divider(height: 1),
        const SizedBox(height: 17),
        Row(
          children: [
            Flexible(
              child: IntervalLabelWidget(
                copy.next,
                16,
                color: IntervalAppearance.of(context).muted,
                bold: false,
              ),
            ),
            const SizedBox(width: 12),
            if (phase != null) ...[
              CircleAvatar(
                radius: 16,
                backgroundColor: palette[phase.index],
                child: PhaseSymbolWidget(phase, size: 20),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(flex: 2, child: IntervalLabelWidget(upcoming, 16)),
            if (!run.paused && next != null)
              IntervalLabelWidget(clockText(next.duration), 18),
          ],
        ),
        const SizedBox(height: 12),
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
    final copy = IntervalCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final label = run.paused ? copy.controls.last : copy.pause;
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;
    final size = compact ? 48.0 : 60.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final previous in [true, false]) ...[
              if (!previous)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
                    child: Tooltip(
                      message: label,
                      excludeFromSemantics: true,
                      child: BasePressButtonWidget(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 72),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: colors.contentPrimary,
                          foregroundColor: colors.backgroundPrimary,
                        ),
                        onPressed: () => onChange(run.toggle()),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BaseIconWidget(
                              run.paused
                                  ? BaseIconData.play
                                  : BaseIconData.pause,
                              size: compact ? 22 : 28,
                              color: colors.backgroundPrimary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: IntervalLabelWidget(
                                  label,
                                  20,
                                  color: colors.backgroundPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              IconButton.filled(
                tooltip: copy.controls[previous ? 0 : 1],
                style: IconButton.styleFrom(
                  backgroundColor: IntervalAppearance.of(context).surface,
                  fixedSize: Size.square(size),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () =>
                    onChange(previous ? run.previous() : run.skip()),
                icon: BaseIconWidget(
                  previous ? BaseIconData.previous : BaseIconData.following,
                  size: 37,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: onPlaylist,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.music_note_outlined,
                color: IntervalAppearance.of(context).muted,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: IntervalLabelWidget(
                  copy.playlist,
                  15,
                  color: IntervalAppearance.of(context).muted,
                  bold: false,
                ),
              ),
              const SizedBox(width: 6),
              BaseIconWidget(
                BaseIconData.following,
                color: IntervalAppearance.of(context).muted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
