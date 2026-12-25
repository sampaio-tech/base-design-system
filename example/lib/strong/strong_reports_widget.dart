import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import '../hevy/member_parts_widget.dart';
import 'strong_copy.dart';
import 'strong_stage.dart';
import 'strong_session_widget.dart';
import '../gym/report_chart_widget.dart';
import 'strong_tools_widget.dart';

final class StrongDetailsWidget extends StatelessWidget {
  const StrongDetailsWidget({
    super.key,
    required this.move,
    required this.catalog,
    required this.segment,
    required this.onSelect,
    required this.estimate,
    this.completed,
  });
  final Movement move;
  final ExerciseCatalog catalog;
  final int segment;
  final ValueChanged<int> onSelect;
  final ValueChanged<StrengthTarget> estimate;
  final LoggedMovement? completed;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), member = MemberCopy.of(context);
    final target = StrengthTarget(
      weight: move.weight,
      repetitions: move.repetitions,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (segment == 0) ...[
          WorkoutPictureWidget(image: catalog.image(move), height: 225),
          const SizedBox(height: 14),
        ],
        TrainingSegmentsWidget(
          labels: copy.details,
          index: segment,
          onSelect: onSelect,
        ),
        if (segment == 0) ...[
          const SizedBox(height: 18),
          JourneyTextWidget(
            move == Movement.curl ? copy.curl : copy.names[move.index],
            22,
            30,
            bold: true,
          ),
          const SizedBox(height: 10),
          JourneyTextWidget(
            '${copy.muscles[move.index]} · ${copy.equipment[catalog.equipment(move)]}',
            16,
            23,
            muted: true,
          ),
          const SizedBox(height: 18),
          JourneyTextWidget(copy.how, 22, 30, bold: true),
          const SizedBox(height: 10),
          if (move == Movement.curl)
            for (final line in copy.steps) ...[
              JourneyTextWidget(line, 16, 23, muted: true, tracking: -.2),
              const SizedBox(height: 23),
            ]
          else
            JourneyTextWidget(move.detail(member, 'kg'), 16, 23, muted: true),
        ] else if (segment == 1)
          for (final date in copy.dates)
            GymLineWidget(
              icon: Icons.fitness_center,
              title: date,
              detail: move.detail(member, 'kg'),
            )
        else if (completed case final entry?) ...[
          const SizedBox(height: 14),
          JourneyTextWidget(copy.localHistory, 22, 30, bold: true),
          for (final (index, set)
              in entry.sets.where((item) => item.done).indexed)
            StrongSetEstimateWidget(
              number: index + 1,
              target: StrengthTarget(
                weight: set.weight,
                repetitions: set.repetitions,
              ),
              estimate: estimate,
            ),
        ] else if (!target.canEstimate) ...[
          const SizedBox(height: 14),
          JourneyTextWidget(copy.unavailableEstimate, 16, 23),
        ] else ...[
          const SizedBox(height: 14),
          JourneyTextWidget(member.records.first, 14, 20, muted: true),
          JourneyTextWidget(
            '${move.weight} kg × ${move.repetitions}',
            44,
            52,
            bold: true,
            tracking: -2,
          ),
          JourneyTextWidget(member.date, 14, 20, muted: true),
          const SizedBox(height: 28),
          ReportChartWidget(
            values: const [.2, .4, .4, .6, .8, .8, 1],
            labels: member.dates,
            description: member.load,
            line: true,
          ),
          const SizedBox(height: 30),
          JourneyTextWidget(member.summary.last, 22, 30, bold: true),
          const SizedBox(height: 10),
          for (final (i, title) in [
            member.load,
            copy.volume,
            member.records.last,
          ].indexed) ...[
            if (i > 0) const Divider(height: 1),
            GymLineWidget(
              icon: const [Icons.star, Icons.bar_chart, Icons.bolt][i],
              title: title,
              trailing: Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: JourneyTextWidget(
                    '${grouped([move.weight, move.weight * move.repetitions * 3, target.maximum][i], member)} kg',
                    16,
                    22,
                  ),
                ),
              ),
              onTap: i == 2 ? () => estimate(target) : null,
            ),
          ],
        ],
      ],
    );
  }
}

final class StrongSetEstimateWidget extends StatelessWidget {
  const StrongSetEstimateWidget({
    super.key,
    required this.number,
    required this.target,
    required this.estimate,
  });
  final int number;
  final StrengthTarget target;
  final ValueChanged<StrengthTarget> estimate;

  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    return GymLineWidget(
      icon: Icons.bolt,
      title:
          '${copy.loggedSet} $number · ${target.weight} kg × ${target.repetitions}',
      detail: target.canEstimate
          ? '${MemberCopy.of(context).records.last} · ${target.maximum} kg'
          : copy.unavailableEstimate,
      onTap: target.canEstimate ? () => estimate(target) : null,
    );
  }
}

final class StrongReportWidget extends StatelessWidget {
  const StrongReportWidget({
    super.key,
    required this.result,
    required this.saved,
    required this.showSummary,
    required this.history,
    required this.catalog,
    required this.select,
    required this.sample,
  });
  final StrongResult result;
  final List<StrongCompletion> saved;
  final void Function(String, String) showSummary;
  final bool history, sample;
  final ExerciseCatalog catalog;
  final ValueChanged<LoggedMovement> select;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), member = MemberCopy.of(context);
    final entries = result.workout.entries
        .where((entry) => entry.sets.any((set) => set.done))
        .toList();
    String detail(LoggedMovement entry) => sample
        ? entry.move.detail(member, 'kg')
        : entry.sets
              .where((set) => set.done)
              .map((set) => '${set.repetitions} × ${set.weight} kg')
              .join(' · ');
    String summary(int index) =>
        '${index == 1 ? 5 : 3} ${member.exercises.toLowerCase()} · ${index == 1 ? 48 : 40} min';
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(
          result.workout.name + (history ? ' · ${copy.dates.first}' : ''),
          history ? 24 : 32,
          history ? 30 : 40,
          bold: true,
        ),
        SizedBox(height: history ? 16 : 32),
        MemberStatisticsWidget(
          values: [
            '${result.minutes} min',
            '${grouped(result.volume, member)} kg',
            '${result.workout.completed.length}',
          ],
          labels: [member.duration, 'Volume', member.sets],
        ),
        const SizedBox(height: 19),
        if (!history) ...[
          const SizedBox(height: 24),
          Text(
            member.exercises,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
        ],
        for (final (i, entry) in entries.indexed) ...[
          if (i > 0) const Divider(height: 1),
          if (history)
            WorkoutRowWidget(
              image: catalog.image(entry.move),
              title: copy.names[entry.move.index],
              detail: detail(entry),
              onTap: () => select(entry),
            )
          else
            StrongMovementWidget(
              image: catalog.image(entry.move),
              title: copy.names[entry.move.index],
              detail: detail(entry),
              onTap: () => select(entry),
            ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (history) ...[
          if (saved.isNotEmpty) ...[
            JourneyTextWidget(copy.localHistory, 22, 30, bold: true),
            for (final record in saved)
              StrongSavedWorkoutWidget(key: ObjectKey(record), record: record),
            const SizedBox(height: 20),
          ],
          JourneyTextWidget(
            '${copy.june} · ${copy.examples}',
            22,
            30,
            bold: true,
          ),
          const SizedBox(height: 13),
          StrongPanelWidget(child: body),
          const SizedBox(height: 14),
          for (final i in [1, 2]) ...[
            if (i == 2) const Divider(height: 1),
            GymLineWidget(
              icon: Icons.fitness_center,
              title: copy.routines[i == 1 ? 1 : 0],
              detail: summary(i),
              trailing: Row(
                children: [
                  JourneyTextWidget(copy.dates[i], 16, 20),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              onTap: () => showSummary(
                '${copy.routines[i == 1 ? 1 : 0]} · ${copy.dates[i]}',
                '${copy.examples} · ${summary(i)}\n${copy.summaryOnly}',
              ),
            ),
          ],
        ] else ...[
          body,
          if (sample) ...[
            const SizedBox(height: 19),
            const StrongBenchRecordWidget(),
          ],
        ],
      ],
    );
  }
}

final class StrongSavedWorkoutWidget extends StatelessWidget {
  const StrongSavedWorkoutWidget({super.key, required this.record});
  final StrongCompletion record;

  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    final member = MemberCopy.of(context);
    final workout = record.workout;
    final seconds = record.duration.inSeconds.remainder(60);
    return ExpansionTile(
      key: PageStorageKey<StrongCompletion>(record),
      tilePadding: const EdgeInsets.symmetric(vertical: 6),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      title: JourneyTextWidget(workout.name, 18, 24, bold: true),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyTextWidget(copy.completedAt(record.finishedAt), 15, 21),
          Wrap(
            spacing: 12,
            children: [
              JourneyTextWidget('${record.minutes} min $seconds s', 15, 21),
              JourneyTextWidget('${grouped(record.volume, member)} kg', 15, 21),
              JourneyTextWidget(
                '${member.sets} · ${workout.completed.length}',
                15,
                21,
              ),
            ],
          ),
        ],
      ),
      children: [
        for (final entry in workout.entries)
          GymLineWidget(
            icon: Icons.fitness_center,
            title: copy.names[entry.move.index],
            detail: entry.sets
                .map((item) => '${item.repetitions} × ${item.weight} kg')
                .join(' · '),
          ),
      ],
    );
  }
}

final class StrongProfileWidget extends StatelessWidget {
  const StrongProfileWidget({
    super.key,
    required this.count,
    required this.history,
    required this.chart,
    required this.measures,
  });
  final int count;
  final VoidCallback history, chart, measures;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), member = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberPersonWidget(
          name: 'Lucas Costa',
          detail: count == 0
              ? '15 ${copy.weeks}'
              : '${copy.localHistory} · $count',
          onTap: history,
        ),
        const SizedBox(height: 14),
        JourneyTextWidget(copy.weekly, 22, 30, bold: true),
        const SizedBox(height: 5),
        ReportChartWidget(
          values: const [.5, .75, .75, .5, 1, .75],
          labels: member.weeks,
          description: copy.weekly,
        ),
        const SizedBox(height: 16),
        JourneyTextWidget('${copy.names.first} · kg', 22, 30, bold: true),
        const SizedBox(height: 24),
        InkWell(
          onTap: chart,
          child: ReportChartWidget(
            values: const [.2, .4, .4, .6, .8, .8, 1],
            labels: member.dates,
            description: member.load,
            line: true,
          ),
        ),
        const SizedBox(height: 8),
        GymLineWidget(
          icon: Icons.bar_chart,
          title: copy.measure,
          trailing: const Icon(Icons.chevron_right, size: 18),
          onTap: measures,
        ),
      ],
    );
  }
}

final class StrongBenchRecordWidget extends StatelessWidget {
  const StrongBenchRecordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SessionPalette.of(context);
    final copy = StrongCopy.of(context);
    return Semantics(
      label: copy.record,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: palette.award,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            const CustomPaint(
              size: Size.square(42),
              painter: SessionMark(null, Colors.transparent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    copy.benchRecord,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('55 kg', style: TextStyle(fontSize: 16)),
                      BaseIconWidget(BaseIconData.arrowRight),
                      Text(
                        '60 kg',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '+5 kg',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
