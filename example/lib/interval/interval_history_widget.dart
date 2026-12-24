import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../journey/journey_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_parts_widget.dart';

final class WorkoutLog {
  const WorkoutLog(this.day, this.routine, this.sport);
  final int day, sport;
  final Routine routine;
}

final class WeekStats {
  WeekStats(List<WorkoutLog> items) : items = List.unmodifiable(items);
  final List<WorkoutLog> items;
  List<int> get days => [
    for (int d = 1; d <= 7; d++)
      items
          .where((item) => item.day == d)
          .fold<int>(0, (sum, item) => sum + item.routine.total),
  ];
  int get total => days.reduce((a, b) => a + b);
  int get sports => items.map((item) => item.sport).toSet().length;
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
    required this.day,
    required this.setDay,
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
  final int day, size, content;
  final ValueChanged<int> select, setDay, setSize, setContent;
  final ValueChanged<WorkoutLog> onLog, remove;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final home = stage is TimerHome;
    final count = '${stats.items.length}', total = clockText(stats.total);
    final date = DateTime(2026, 6, day);
    final local = MaterialLocalizations.of(context);
    final full = local
        .formatFullDate(date)
        .split(', 2026')
        .first
        .split(' de 2026')
        .first;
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
                      c.thisWeek,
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
            child: WeekChartWidget(stats.days),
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
                (entry) => preferred.contains(entry.$1),
              ),
              ...routines.indexed.where(
                (entry) => !preferred.contains(entry.$1),
              ),
            ])
              IntervalRowWidget(
                item.name,
                color: sportColors[i % 5],
                value: clockText(item.total),
                arrow: !editing,
                trailing: editing ? const Icon(Icons.edit_outlined) : null,
                onTap: () => select(i),
              ),
          ] else
            JourneyTextWidget(c.activities, 22, 30, bold: true, tracking: -.9),
        ],
        if (stage is TimerHistory) ...[
          Row(
            children: [
              Expanded(
                child: JourneyTextWidget(
                  c.month,
                  22,
                  30,
                  bold: true,
                  tracking: -.9,
                ),
              ),
              for (final direction in [-1, 1])
                IconButton(
                  tooltip: direction < 0 ? c.controls.first : c.controls[1],
                  onPressed: () => setDay((day - 1 + direction) % 30 + 1),
                  icon: Icon(
                    direction < 0 ? Icons.chevron_left : Icons.chevron_right,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (int row = -1; row < 5; row++)
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: CalendarCellWidget(
                      day: row * 7 + i + 1,
                      weekday: c.weekday[i],
                      selected: day == row * 7 + i + 1,
                      onSelect: setDay,
                      items: stats.items,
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
          for (final item in stats.items)
            if (stage is TimerWeek || item.day == day)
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
                  detail: stage is TimerHistory ? '09:30' : null,
                  color: sportColors[item.sport],
                  value: clockText(item.routine.total),
                  arrow: true,
                  onTap: () => onLog(item),
                ),
              ),
        if (stage is TimerHistory && day <= 7)
          IntervalRowWidget(
            c.weekly,
            icon: Icons.bar_chart,
            detail: '$count ${c.tabs.first.toLowerCase()}',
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
                                ? c.choices.first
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
                      WeekChartWidget(stats.days),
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
                              '$count ${c.tabs.first.toLowerCase()}',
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
    required this.day,
    required this.weekday,
    required this.selected,
    required this.onSelect,
    required this.items,
  });
  final int day;
  final String weekday;
  final bool selected;
  final ValueChanged<int> onSelect;
  final List<WorkoutLog> items;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final item = items.where((item) => item.day == day).firstOrNull;
    return SizedBox(
      height: 47,
      child: day < 1
          ? Center(child: JourneyTextWidget(weekday, 14, 20))
          : day > 30
          ? null
          : Semantics(
              selected: selected,
              button: true,
              child: InkWell(
                onTap: () => onSelect(day),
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
                          '$day',
                          style: TextStyle(
                            fontSize: 16,
                            color: selected
                                ? colors.contentInverse
                                : colors.contentPrimary,
                          ),
                        ),
                        if (item != null)
                          Positioned(
                            bottom: 2,
                            child: CircleAvatar(
                              radius: 3,
                              backgroundColor: sportColors[item.sport],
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
