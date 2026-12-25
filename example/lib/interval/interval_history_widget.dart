import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../journey/journey_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_parts_widget.dart';

sealed class WorkoutLog {
  const WorkoutLog(this.date, this.routine);

  final DateTime date;
  final Routine routine;
  WorkoutLog renamed(String name);

  String description(IntervalCopy copy, {bool includeDate = false}) {
    final sport = routine.sport;
    return [
      if (this is WorkoutSample) copy.sampleRecords,
      if (includeDate) '${copy.shortDate(date)}/${date.year}',
      if (this is LocalWorkout || date.day == 7)
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
      if (this is LocalWorkout || includeDate)
        sport == null ? copy.unclassified : copy.sports[sport],
    ].join(' · ');
  }
}

final class WorkoutSample extends WorkoutLog {
  WorkoutSample(int day, Routine routine)
    : super(
        day == 7 ? DateTime(2026, 6, 7, 9, 30) : DateTime(2026, 6, day),
        routine,
      );

  @override
  WorkoutSample renamed(String name) =>
      WorkoutSample(date.day, routine.edit(name: name));
}

final class LocalWorkout extends WorkoutLog {
  const LocalWorkout(super.date, super.routine);

  @override
  LocalWorkout renamed(String name) =>
      LocalWorkout(date, routine.edit(name: name));
}

final class WeekStats {
  WeekStats(List<WorkoutLog> history, this.date, {required this.samples})
    : records = List.unmodifiable(
        history.where((entry) => (entry is WorkoutSample) == samples),
      );

  final DateTime date;
  final bool samples;
  final List<WorkoutLog> records;

  DateTime get monday =>
      DateTime(date.year, date.month, date.day - date.weekday + 1);
  DateTime get sunday =>
      DateTime(date.year, date.month, date.day - date.weekday + 7);

  String range(IntervalCopy copy) =>
      samples && date.day <= 7 && date.month == 6 && date.year == 2026
      ? copy.dates
      : '${copy.shortDate(monday)} – ${copy.shortDate(sunday)}';

  List<WorkoutLog> entriesOn(DateTime date) => [
    for (final entry in records)
      if (DateUtils.isSameDay(entry.date, date)) entry,
  ];

  late final List<WorkoutLog> items = List.unmodifiable(
    records.where(
      (entry) =>
          !entry.date.isBefore(monday) &&
          !DateUtils.dateOnly(entry.date).isAfter(sunday),
    ),
  );

  List<int> get days => [
    for (int day = 1; day <= 7; day++)
      items
          .where((item) => item.date.weekday == day)
          .fold<int>(0, (sum, item) => sum + item.routine.total),
  ];
  int get total => days.reduce((a, b) => a + b);
  int get sports =>
      items.map((item) => item.routine.sport).whereType<int>().toSet().length;

  List<Color> chartColors(Color neutral) => [
    for (int day = 1; day <= 7; day++)
      dayColor(items.where((entry) => entry.date.weekday == day), neutral),
  ];

  static Color dayColor(Iterable<WorkoutLog> entries, Color neutral) {
    final sports = entries.map((entry) => entry.routine.sport).toSet();
    final sport = sports.length == 1 ? sports.single : null;
    return sport == null ? neutral : sportColors[sport];
  }
}

final class IntervalHistoryWidget extends StatelessWidget {
  const IntervalHistoryWidget({
    super.key,
    required this.stage,
    required this.stats,
    required this.preferred,
    required this.routines,
    required this.editing,
    required this.onEdit,
    required this.open,
    required this.select,
    required this.setDate,
    required this.switchSource,
    required this.size,
    required this.content,
    required this.setSize,
    required this.setContent,
    required this.onLog,
    required this.remove,
  });
  final IntervalStage stage;
  final WeekStats stats;
  final Set<int> preferred;
  final List<Routine> routines;
  final bool editing;
  final VoidCallback onEdit;
  final ValueChanged<IntervalStage> open;
  final int size, content;
  final ValueChanged<int> select, setSize, setContent;
  final ValueChanged<DateTime> setDate;
  final VoidCallback? switchSource;
  final ValueChanged<WorkoutLog> onLog, remove;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final home = stage is TimerHome;
    final count = '${stats.items.length}', total = clockText(stats.total);
    final date = stats.date;
    final local = MaterialLocalizations.of(context);
    final month = local.formatMonthYear(date);
    final full = local.formatFullDate(date);
    final offset = DateTime(date.year, date.month).weekday - 1;
    final length = DateUtils.getDaysInMonth(date.year, date.month);
    final source = stats.samples ? c.sampleRecords : c.localRecords;
    final visible = stage is TimerHistory ? stats.entriesOn(date) : stats.items;
    final chart = stats.chartColors(colors.contentSecondary);

    void changeMonth(int direction) {
      final next = DateTime(date.year, date.month + direction);
      final last = DateUtils.getDaysInMonth(next.year, next.month);
      setDate(DateTime(next.year, next.month, date.day.clamp(1, last)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (home || stage is TimerWeek) ...[
          if (home) const SizedBox(height: 8),
          if (home)
            InkWell(
              onTap: () => open(const TimerWeek()),
              child: Row(
                children: [
                  Expanded(
                    child: JourneyTextWidget(
                      stats.samples ? c.sampleWeek : stats.range(c),
                      22,
                      30,
                      bold: true,
                      tracking: -.85,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          SizedBox(height: home ? 22 : 11),
          InkWell(
            onTap: () => open(home ? const TimerWeek() : const TimerWidgets()),
            child: WeekChartWidget(stats.days, colors: chart),
          ),
          const SizedBox(height: 18),
          IntervalStatsWidget(
            home
                ? [total, count, '${stats.sports}']
                : [
                    count,
                    '${stats.sports}',
                    '${stats.days.where((v) => v == 0).length}',
                  ],
            home
                ? [c.time, c.tabs.first, c.types]
                : [c.tabs.first, c.types, c.daysOff],
          ),
          SizedBox(height: 20),
          if (home) ...[
            Row(
              children: [
                Expanded(
                  child: JourneyTextWidget(
                    c.my,
                    22,
                    29,
                    bold: true,
                    tracking: -.9,
                  ),
                ),
                TextButton(
                  onPressed: onEdit,
                  child: Text(
                    editing ? c.finish : c.edit,
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      color: colors.contentPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            for (final (i, item) in [
              ...routines.indexed.where(
                (entry) => preferred.contains(entry.$2.sport),
              ),
              ...routines.indexed.where(
                (entry) => !preferred.contains(entry.$2.sport),
              ),
            ])
              IntervalRowWidget(
                item.name,
                color: item.sport == null
                    ? colors.contentSecondary
                    : sportColors[item.sport!],
                value: clockText(item.total),
                arrow: !editing,
                trailing: editing ? const Icon(Icons.edit_outlined) : null,
                onTap: () => select(i),
              ),
          ] else
            JourneyTextWidget(
              '${c.activities} · $source',
              22,
              30,
              bold: true,
              tracking: -.9,
            ),
        ],
        if (stage is TimerHistory) ...[
          Row(
            children: [
              Expanded(
                child: JourneyTextWidget(
                  month[0].toUpperCase() + month.substring(1),
                  22,
                  30,
                  bold: true,
                  tracking: -.9,
                ),
              ),
              for (final direction in [-1, 1])
                IconButton(
                  tooltip: direction < 0 ? c.previousMonth : c.nextMonth,
                  onPressed: () => changeMonth(direction),
                  icon: Icon(
                    direction < 0 ? Icons.chevron_left : Icons.chevron_right,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (switchSource != null)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                JourneyTextWidget(source, 16, 22, bold: true),
                TextButton(
                  onPressed: switchSource,
                  child: Text(stats.samples ? c.localRecords : c.sampleRecords),
                ),
              ],
            ),
          for (int row = -1; row < (offset + length + 6) ~/ 7; row++)
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: row < 0
                        ? SizedBox(
                            height: 47,
                            child: Center(
                              child: JourneyTextWidget(c.weekday[i], 14, 20),
                            ),
                          )
                        : CalendarCellWidget(
                            date: DateTime(
                              date.year,
                              date.month,
                              row * 7 + i + 1 - offset,
                            ),
                            stats: stats,
                            onSelect: setDate,
                          ),
                  ),
              ],
            ),
          const SizedBox(height: 19),
          JourneyTextWidget(
            full[0].toUpperCase() + full.substring(1),
            22,
            30,
            bold: true,
            tracking: -.9,
          ),
        ],
        if (stage is TimerHistory || stage is TimerWeek)
          const SizedBox(height: 11),
        if (stage is TimerHistory || stage is TimerWeek)
          for (final item in visible)
            InkWell(
              onLongPress: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(item.routine.name),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(local.cancelButtonLabel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(c.remove),
                      ),
                    ],
                  ),
                );
                if (result == true && context.mounted) remove(item);
              },
              child: IntervalRowWidget(
                item.routine.name,
                detail: stage is TimerHistory || !stats.samples
                    ? item.description(c, includeDate: stage is TimerWeek)
                    : null,
                color: WeekStats.dayColor([item], colors.contentSecondary),
                value: clockText(item.routine.total),
                arrow: true,
                onTap: () => onLog(item),
              ),
            ),
        if (stage is TimerHistory)
          IntervalRowWidget(
            c.weekly,
            icon: Icons.bar_chart,
            detail: c.workoutCount(stats.items.length),
            value: total,
            arrow: true,
            onTap: () => open(const TimerWeek()),
          ),
        if (stage is TimerWidgets) ...[
          JourneyTextWidget(c.size, 16, 23, muted: true),
          const SizedBox(height: 15),
          TrainingSegmentsWidget(
            labels: c.sizes,
            index: size,
            onSelect: setSize,
          ),
          const SizedBox(height: 14),
          Align(
            child: FractionallySizedBox(
              widthFactor: size == 0 ? .65 : 1,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: JourneyTextWidget(
                            content == 0
                                ? (stats.samples
                                      ? c.choices.first
                                      : stats.range(c))
                                : routines.first.name,
                            24,
                            32,
                            bold: true,
                            tracking: -1,
                          ),
                        ),
                        const Icon(Icons.timer_outlined),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (content == 0) ...[
                      WeekChartWidget(stats.days, colors: chart),
                      Row(
                        children: [
                          Expanded(
                            child: JourneyTextWidget(
                              total,
                              24,
                              32,
                              bold: true,
                              tracking: -1,
                            ),
                          ),
                          Flexible(
                            child: JourneyTextWidget(
                              c.workoutCount(stats.items.length),
                              14,
                              20,
                            ),
                          ),
                        ],
                      ),
                    ] else
                      SizedBox(
                        height: 148,
                        child: FittedBox(
                          child: PhaseRingWidget(routines.first, c.time),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          JourneyTextWidget(c.show, 22, 30, bold: true, tracking: -.9),
          const SizedBox(height: 10),
          for (final (i, item) in c.choices.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BaseOptionCardWidget(
                label: item,
                selected: content == i,
                style: const BaseSoftRadioOptionCardStyle(),
                leading: GymIconWidget(
                  i == 0 ? Icons.bar_chart : Icons.bolt,
                  size: 32,
                ),
                onPressed: () => setContent(i),
              ),
            ),
        ],
      ],
    );
  }
}

final class CalendarCellWidget extends StatelessWidget {
  const CalendarCellWidget({
    super.key,
    required this.date,
    required this.stats,
    required this.onSelect,
  });

  final DateTime date;
  final WeekStats stats;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    if (!DateUtils.isSameMonth(date, stats.date)) {
      return const SizedBox(height: 47);
    }
    final selected = DateUtils.isSameDay(date, stats.date);
    final colors = BaseThemeWidget.of(context).colors;
    final items = stats.entriesOn(date);
    final copy = IntervalCopy.of(context);
    final label = MaterialLocalizations.of(context).formatFullDate(date);
    return SizedBox(
      height: 47,
      child: Semantics(
        label: '$label · ${copy.workoutCount(items.length)}',
        selected: selected,
        button: true,
        excludeSemantics: true,
        onTap: () => onSelect(date),
        child: InkWell(
          onTap: () => onSelect(date),
          child: Center(
            child: Container(
              width: 46,
              height: 39,
              decoration: BoxDecoration(
                color: selected ? colors.contentPrimary : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 16,
                      color: selected
                          ? colors.contentInverse
                          : colors.contentPrimary,
                    ),
                  ),
                  if (items.isNotEmpty)
                    Positioned(
                      bottom: 2,
                      child: CircleAvatar(
                        radius: 3,
                        backgroundColor: WeekStats.dayColor(
                          items,
                          selected
                              ? colors.contentInverse
                              : colors.contentSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
