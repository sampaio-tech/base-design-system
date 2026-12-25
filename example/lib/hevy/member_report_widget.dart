import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import 'hevy_stage.dart';
import 'hevy_copy.dart';
import 'member_copy.dart';
import 'member_activity.dart';
import 'member_parts_widget.dart';
import '../gym/report_chart_widget.dart';

final class PublicationWidget extends StatelessWidget {
  const PublicationWidget({
    super.key,
    required this.workout,
    required this.volume,
    required this.photos,
    required this.unit,
    required this.duration,
    required this.private,
    required this.visibility,
    required this.photo,
    required this.attached,
    required this.select,
  });
  final MemberWorkout workout;
  final int volume;
  final HevyPhotos? photos;
  final String unit;
  final Duration duration;
  final bool private, attached;
  final VoidCallback visibility, photo;
  final ValueChanged<Movement> select;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(workout.name, 32, 40, bold: true),
        const SizedBox(height: 16),
        MemberStatisticsWidget(
          values: [
            '${duration.inMinutes} min',
            '${grouped(volume, copy)} $unit',
            '${workout.completed.length}',
          ],
          labels: [copy.duration, 'Volume', copy.sets],
        ),
        const SizedBox(height: 16),
        for (final entry in workout.entries)
          if (entry.sets.any((set) => set.done)) ...[
            WorkoutRowWidget(
              image: entry.move.image(photos),
              title: copy.moves[entry.move.index],
              detail:
                  entry.sets
                          .where((set) => set.done)
                          .map((set) => (set.repetitions, set.weight))
                          .toSet()
                          .length ==
                      1
                  ? '${entry.sets.where((set) => set.done).length} × ${entry.sets.firstWhere((set) => set.done).repetitions} · ${entry.sets.firstWhere((set) => set.done).weight} $unit'
                  : entry.sets
                        .where((set) => set.done)
                        .map(
                          (set) => '${set.repetitions} × ${set.weight} $unit',
                        )
                        .join(' · '),
              onTap: () => select(entry.move),
            ),
            const Divider(height: 1),
          ],
        GymLineWidget(
          icon: Icons.monitor_heart,
          title: copy.visibility,
          trailing: Flexible(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: JourneyTextWidget(
                    private ? copy.private : copy.followers,
                    16,
                    22,
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
          onTap: visibility,
        ),
        const Divider(height: 1),
        GymLineWidget(
          icon: Icons.camera_alt,
          title: copy.photo,
          trailing: Icon(
            attached ? Icons.check : Icons.chevron_right,
            size: 18,
          ),
          onTap: photo,
        ),
        if (attached) WorkoutPictureWidget(image: photos?.bench, height: 110),
      ],
    );
  }
}

final class MemberProfileWidget extends StatelessWidget {
  const MemberProfileWidget({
    super.key,
    required this.username,
    required this.saved,
    required this.following,
    required this.go,
    required this.calendar,
    required this.select,
  });
  final String username;
  final int saved, following;
  final ValueChanged<HevyMember> go;
  final VoidCallback calendar, select;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberPersonWidget(
          name: 'Lucas Costa',
          detail: '$username · ${15 + saved} ${copy.workouts}',
          onTap: () => go(const HevyQuestions()),
        ),
        const SizedBox(height: 14),
        MemberStatisticsWidget(
          values: ['${15 + saved}', '${23 + following}', '18'],
          labels: [
            copy.portuguese ? 'Treinos' : 'Workouts',
            copy.following,
            copy.followers,
          ],
        ),
        const SizedBox(height: 15),
        ReportChartWidget(
          values: const [.5, .75, .75, .5, 1, .75],
          labels: copy.weeks,
          description: copy.workouts,
        ),
        const SizedBox(height: 18),
        JourneyTextWidget(copy.tracking, 22, 30, bold: true),
        const SizedBox(height: 10),
        for (final (icon, label, callback) in [
          (Icons.bar_chart, copy.stats, () => go(const HevyExercise())),
          (
            Icons.track_changes,
            HevyCopy.of(context).entries[const HevyMeasures().position],
            () => go(const HevyMeasures()),
          ),
          (Icons.fitness_center, copy.exercises, select),
          (Icons.schedule, copy.calendar, calendar),
        ]) ...[
          GymLineWidget(
            icon: icon,
            title: label,
            trailing: const Icon(Icons.chevron_right, size: 18),
            onTap: callback,
          ),
          if (icon != Icons.schedule) const Divider(height: 1),
        ],
      ],
    );
  }
}

final class MemberTrendWidget extends StatelessWidget {
  const MemberTrendWidget({
    super.key,
    required this.measurements,
    required this.weights,
    required this.segment,
    required this.move,
    required this.session,
    required this.onChange,
    required this.onMeasure,
    required this.lengths,
  });
  final bool measurements;
  final List<double> weights;
  final int segment;
  final Movement move;
  final TrainingIntroduction session;
  final ValueChanged<int> onChange, onMeasure;
  final List<double> lengths;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    final unit = session.unit;
    final length = session.length(HevyCopy.of(context).inch);
    final weight = session.mass.format(weights.last, copy.portuguese);
    final exactLoad = session.mass.display(move.weight);
    final load = exactLoad.round();
    final values = [
      for (final factor in [.2, .4, .4, .6, .8, .8, 1])
        (exactLoad * (.6 + factor * .4)).round(),
    ];
    final records = [
      '$load $unit × ${move.repetitions}',
      '${grouped(session.mass.display(move.weight * move.repetitions * 3).round(), copy)} $unit',
      '${session.mass.display(move.weight * (1 + move.repetitions / 30)).round()} $unit',
    ];
    final maximum = weights.reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!measurements) ...[
          TrainingSegmentsWidget(
            labels: copy.summary,
            index: segment,
            onSelect: onChange,
          ),
          const SizedBox(height: 14),
        ],
        if (measurements || segment == 0) ...[
          JourneyTextWidget(
            measurements ? copy.body : copy.load,
            14,
            20,
            muted: true,
          ),
          JourneyTextWidget(
            measurements ? '$weight $unit' : '$load $unit',
            44,
            52,
            bold: true,
            tracking: -2,
          ),
          if (measurements)
            JourneyTextWidget(
              weights.length == 5 ? copy.date : copy.now,
              14,
              20,
              muted: true,
            ),
          SizedBox(height: measurements ? 32 : 29),
          ReportChartWidget(
            values: measurements
                ? [for (final value in weights) value / maximum]
                : const [.2, .4, .4, .6, .8, .8, 1],
            labels: [
              copy.dates.first,
              copy.dates[1],
              if (measurements && weights.length > 5)
                copy.now
              else
                copy.dates.last,
            ],
            description: measurements ? copy.body : copy.load,
            line: true,
            tint: measurements ? const Color(0xff00ad73) : null,
          ),
          const SizedBox(height: 9),
        ],
        if (measurements) ...[
          const SizedBox(height: 18),
          JourneyTextWidget(copy.recent, 22, 30, bold: true),
          const SizedBox(height: 11),
        ],
        if (!measurements && segment == 1)
          for (final (index, value) in values.indexed)
            GymLineWidget(
              icon: Icons.schedule,
              title: [...copy.weeks, copy.dates.last][index],
              trailing: JourneyTextWidget('$value $unit', 16, 20),
            )
        else
          for (int i = 0; i < 3; i++) ...[
            GymLineWidget(
              icon: (measurements
                  ? const [
                      Icons.description,
                      Icons.description,
                      Icons.camera_alt,
                    ]
                  : const [Icons.star, Icons.bar_chart, Icons.bolt])[i],
              title: (measurements ? copy.measures : copy.records)[i],
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  JourneyTextWidget(
                    measurements
                        ? (i == 2
                              ? ''
                              : '${length.format(lengths[i], copy.portuguese)} ${length.symbol}')
                        : records[i],
                    16,
                    22,
                  ),
                  if (measurements) const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              onTap: measurements ? () => onMeasure(i) : null,
            ),
            if (i != 2) const Divider(height: 1),
          ],
      ],
    );
  }
}
