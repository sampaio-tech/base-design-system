import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'interval_session_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_parts_widget.dart';

const _surface = Color(0xff1d1d1f),
    _button = Color(0xff292929),
    _red = Color(0xffff847f);

final class WatchPreviewWidget extends StatelessWidget {
  const WatchPreviewWidget({
    super.key,
    required this.stage,
    required this.run,
    required this.routines,
    required this.totals,
    required this.open,
    required this.select,
    required this.onChange,
    required this.back,
  });
  final IntervalStage stage;
  final IntervalRun run;
  final List<Routine> routines;
  final List<int> totals;
  final ValueChanged<IntervalStage> open;
  final ValueChanged<int> select;
  final ValueChanged<IntervalRun> onChange;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context), r = run.routine, segment = run.current;
    final title = switch (stage) {
      WatchRoutines() => c.tabs.first,
      WatchControls() => c.paused,
      WatchDone() => c.done,
      WatchTimes() => c.summary,
      WatchWeek() => c.week,
      WatchClock() when !run.paused => 'Timer',
      _ => r.name,
    };
    final phase = run.paused ? const BetweenCycles() : segment.phase;
    final color = const DarkIntervalAppearance().phases[phase.index];
    final pulse = switch (segment.phase) {
      Warmup() => 96,
      Recovery() => 138,
      Cooldown() => 119,
      _ => run.paused ? 136 : 142,
    };
    final summary = stage is WatchTimes;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Semantics(
            label: c.preview,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 316,
                height: 376,
                child: Material(
                  color: Colors.black,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Colors.white38, width: 2),
                    borderRadius: BorderRadius.circular(76),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: Colors.white,
                      fontSize: 18,
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.1,
                      child: SingleChildScrollView(
                        key: ValueKey(stage),
                        padding: const EdgeInsets.fromLTRB(20, 5, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton(
                                onPressed: back,
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  minimumSize: const Size(48, 48),
                                ),
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            if (stage is WatchRoutines || summary)
                              for (final (i, index)
                                  in (summary ? [0, 1, 2] : [0, 1, 3]).indexed)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Material(
                                    color: _surface,
                                    borderRadius: BorderRadius.circular(20),
                                    child: InkWell(
                                      onTap: () => summary
                                          ? open(const WatchWeek())
                                          : select(index),
                                      child: Container(
                                        height: 75,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 6,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: summary
                                                    ? phaseColors[i + 1]
                                                    : sportColors[index],
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: AlignmentDirectional
                                                    .centerStart,
                                                child: Text(
                                                  summary
                                                      ? [
                                                          c.phases[1],
                                                          c.phases[2],
                                                          c.other,
                                                        ][i]
                                                      : routines[index].name,
                                                  style: const TextStyle(
                                                    fontSize: 19,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Text(
                                              clockText(
                                                summary
                                                    ? [
                                                        r.count * r.work,
                                                        r.count * r.rest,
                                                        r.total -
                                                            r.count *
                                                                (r.work +
                                                                    r.rest),
                                                      ][i]
                                                    : routines[index].total,
                                              ),
                                            ),
                                            if (!summary)
                                              const Icon(
                                                Icons.chevron_right,
                                                color: Colors.white54,
                                                size: 20,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            if (stage is WatchReady || stage is WatchDone) ...[
                              const SizedBox(height: 6),
                              if (stage is WatchDone)
                                InkWell(
                                  onTap: () => open(const WatchTimes()),
                                  child: Column(
                                    children: [
                                      const CircleAvatar(
                                        radius: 24,
                                        backgroundColor: Color(0xff58f1b2),
                                        child: BaseIconWidget(
                                          BaseIconData.check,
                                          size: 36,
                                          color: Colors.black,
                                        ),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: IntervalLabelWidget(
                                          clockText(r.total),
                                          64,
                                          color: Colors.white,
                                        ),
                                      ),
                                      IntervalLabelWidget(
                                        r.name,
                                        20,
                                        color: Colors.white70,
                                        center: true,
                                      ),
                                    ],
                                  ),
                                )
                              else
                                PhaseRingWidget(
                                  r,
                                  '${r.cycles} ${c.cycles.toLowerCase()} · ${r.rounds} ${c.rounds.toLowerCase()}',
                                  watch: true,
                                  onTap: () => open(const WatchWarm()),
                                ),
                              SizedBox(height: stage is WatchDone ? 17 : 14),
                              if (stage is WatchReady)
                                WatchButtonWidget(
                                  c.start,
                                  phaseColorsGreen,
                                  () => open(const WatchWarm()),
                                )
                              else
                                InkWell(
                                  onTap: () => open(const WatchTimes()),
                                  child: IntervalStatsWidget(
                                    ['${r.count}', '132'],
                                    [c.rounds, c.samplePulse],
                                    watch: true,
                                  ),
                                ),
                            ],
                            if (stage is WatchClock) ...[
                              const SizedBox(height: 5),
                              InkWell(
                                onTap: () => run.paused
                                    ? open(const WatchControls())
                                    : onChange(run.toggle()),
                                onLongPress: () => open(const WatchControls()),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const BaseIconWidget(
                                          BaseIconData.heart,
                                          size: 22,
                                          color: _red,
                                        ),
                                        const SizedBox(width: 10),
                                        Flexible(
                                          flex: 2,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '$pulse · ${c.samplePulse}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            r.name,
                                            textAlign: TextAlign.end,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: IntervalLabelWidget(
                                        clockText(run.left),
                                        85,
                                        color: color,
                                      ),
                                    ),
                                    Semantics(
                                      liveRegion: true,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          PhaseSymbolWidget(
                                            phase,
                                            color: color,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: IntervalLabelWidget(
                                              run.paused
                                                  ? c.paused
                                                  : c.phases[segment
                                                        .phase
                                                        .index],
                                              23,
                                              color: color,
                                              center: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SetProgressWidget(
                                      segment,
                                      r.rounds,
                                      color: color,
                                    ),
                                    const SizedBox(height: 12),
                                    IntervalStatsWidget(
                                      [
                                        '${segment.round}/${r.rounds}',
                                        '${segment.cycle}/${r.cycles}',
                                      ],
                                      [c.round, c.cycle],
                                      watch: true,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (stage is WatchControls)
                              for (final pair in [
                                [0, 1],
                                [2, 3],
                              ])
                                Row(
                                  children: [
                                    for (final i in pair)
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                i.isOdd ? 5 : 0,
                                                2,
                                                i.isOdd ? 0 : 5,
                                                14,
                                              ),
                                          child: Column(
                                            children: [
                                              BasePressButtonWidget(
                                                style: FilledButton.styleFrom(
                                                  backgroundColor: [
                                                    _button,
                                                    _button,
                                                    _red,
                                                    phaseColorsGreen,
                                                  ][i],
                                                  foregroundColor: i < 2
                                                      ? Colors.white
                                                      : Colors.black,
                                                  minimumSize: const Size(
                                                    double.infinity,
                                                    60,
                                                  ),
                                                ),
                                                onPressed: () => switch (i) {
                                                  0 => onChange(run.previous()),
                                                  1 => onChange(run.skip()),
                                                  2 => open(const WatchEnd()),
                                                  _ => onChange(
                                                    run.seek(
                                                      run.elapsed,
                                                      hold: false,
                                                    ),
                                                  ),
                                                },
                                                child: Icon(
                                                  [
                                                    Icons.chevron_left,
                                                    Icons.chevron_right,
                                                    Icons.stop_outlined,
                                                    Icons.play_arrow_outlined,
                                                  ][i],
                                                  semanticLabel: c.controls[i],
                                                  size: 34,
                                                ),
                                              ),
                                              const SizedBox(height: 18),
                                              ExcludeSemantics(
                                                child: Text(
                                                  c.controls[i],
                                                  style: const TextStyle(
                                                    fontSize: 19,
                                                    height: 1.16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                            if (stage is WatchEnd) ...[
                              const SizedBox(height: 13),
                              Text(
                                c.end,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                c.progress(
                                  clockText(run.elapsed),
                                  clockText(r.total),
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.white60,
                                ),
                              ),
                              const SizedBox(height: 12),
                              WatchButtonWidget(
                                c.controls[2],
                                _red,
                                () => open(const WatchRoutines()),
                              ),
                              const SizedBox(height: 13),
                              WatchButtonWidget(
                                c.resume,
                                _button,
                                () => onChange(
                                  run.seek(run.elapsed, hold: false),
                                ),
                              ),
                            ],
                            if (stage is WatchWeek) ...[
                              WeekChartWidget(totals, watch: true),
                              const SizedBox(height: 13),
                              IntervalStatsWidget(
                                [
                                  clockText(totals.reduce((a, b) => a + b)),
                                  '${totals.where((n) => n > 0).length}',
                                ],
                                [c.duration, c.tabs.first],
                                watch: true,
                              ),
                              const SizedBox(height: 12),
                              WatchButtonWidget(
                                c.close,
                                _button,
                                () => open(const WatchRoutines()),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class WatchButtonWidget extends StatelessWidget {
  const WatchButtonWidget(this.label, this.color, this.action, {super.key});
  final String label;
  final Color color;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => BasePressButtonWidget(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: color == _button ? Colors.white : Colors.black,
      minimumSize: const Size(0, 60),
    ),
    onPressed: action,
    child: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
    ),
  );
}
