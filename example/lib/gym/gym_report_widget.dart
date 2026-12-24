import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import 'gym_copy.dart';
import 'gym_stage.dart';
import 'gym_media_widget.dart';
import 'training_media_widget.dart';
import 'training_copy.dart';
import 'report_copy.dart';
import 'report_chart_widget.dart';
import 'workout_log.dart';

final class GymReportWidget extends StatelessWidget {
  const GymReportWidget({
    super.key,
    required this.stage,
    required this.onOpen,
    required this.onBack,
    required this.onTab,
    required this.onExercise,
    required this.onSetting,
    required this.onAction,
    required this.onExplain,
    required this.photos,
    required this.preferences,
    required this.duration,
    required this.style,
    required this.muscle,
    required this.onMuscle,
    required this.weights,
    required this.saved,
    required this.day,
    required this.routine,
    required this.log,
    required this.minutes,
  });
  final GymReport stage;
  final ValueChanged<GymTraining> onOpen;
  final ValueChanged<int> onTab, onExercise, onSetting, onMuscle;
  final VoidCallback onBack, onAction;
  final ValueChanged<String> onExplain;
  final WorkoutPhotos photos;
  final GymPreferences preferences;
  final int duration, muscle, day, minutes;
  final List<double> weights;
  final List<int> routine;
  final WorkoutLog log;
  final bool saved;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final copy = ReportCopy.of(context);
    final setup = GymCopy.of(context);
    final training = TrainingCopy.of(context);
    final theme = BaseThemeWidget.of(context);
    final padding = MediaQuery.paddingOf(context);
    final fatigue = stage is GymFatigue,
        progress = stage is GymProgress,
        profile = stage is GymAccount;
    final tabbed = fatigue || progress || profile;
    final measurement = stage is GymMeasurements;
    final title = stage is GymMuscle
        ? copy.muscleNames[muscle]
        : setup.entries[stage.position];
    final action = stage is GymMuscle
        ? copy.history
        : measurement
        ? copy.add
        : saved
        ? copy.saved
        : copy.save;
    final sample = log.entries.isEmpty;
    final performed = [
      for (final id in routine)
        for (final item in log.read(day, id))
          if (item.done) item,
    ];
    final count = sample ? 9 : performed.length;
    final volume = sample
        ? 3240
        : performed.fold<int>(
            0,
            (total, item) => total + item.repetitions * item.weight,
          );
    final reps = sample
        ? 84
        : performed.fold<int>(0, (total, item) => total + item.repetitions);
    final elapsed = '${sample ? 42 : minutes} min';
    final focus = const [2, 4, 0][muscle];
    final values = [
      preferences.goal == 0 ? copy.mass : setup.options[0][preferences.goal],
      '$duration min',
      preferences.experience == 1
          ? copy.level
          : setup.options[3][preferences.experience],
      training.days,
    ];
    final trend = weights.isEmpty
        ? const [.86, .91, .96, .97, 1.0]
        : [
            .86,
            .91,
            .96,
            .97,
            1.0,
            ...weights.reversed.map(
              (v) => ((v - 72.4) / 10 + .9).clamp(.02, 1.0),
            ),
          ];
    return Scaffold(
      backgroundColor: theme.colors.backgroundPrimary,
      bottomNavigationBar: tabbed
          ? TrainingTabsWidget(index: profile ? 4 : 3, onSelect: onTab)
          : null,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top.clamp(47, double.infinity),
          20,
          tabbed ? 0 : padding.bottom.clamp(32, double.infinity),
        ),
        child: CustomScrollView(
          key: ValueKey(stage),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (!tabbed) BackButton(onPressed: onBack),
                      Expanded(
                        child: JourneyTextWidget(
                          title,
                          tabbed ? 26 : 20,
                          32,
                          bold: true,
                          center: !tabbed,
                          tracking: -.85,
                        ),
                      ),
                      if (stage is GymMuscle)
                        const SizedBox(width: 48)
                      else
                        IconButton(
                          alignment: AlignmentDirectional.centerEnd,
                          padding: EdgeInsets.zero,
                          tooltip: measurement
                              ? copy.add
                              : progress
                              ? copy.period
                              : profile
                              ? copy.preferences
                              : fatigue
                              ? copy.groups[muscle]
                              : MaterialLocalizations.of(
                                  context,
                                ).closeButtonTooltip,
                          onPressed: stage is GymWorkoutSummary
                              ? onBack
                              : onAction,
                          icon: Icon(
                            measurement
                                ? Icons.add
                                : progress
                                ? Icons.calendar_today
                                : tabbed
                                ? Icons.tune
                                : Icons.close,
                            size: 22,
                          ),
                        ),
                    ],
                  ),
                  if (fatigue) ...[
                    const SizedBox(height: 12),
                    JourneyTextWidget(copy.estimate, 16, 23, muted: true),
                    const SizedBox(height: 20),
                    MuscleMapWidget(description: copy.fatigue),
                    for (final (i, group) in copy.groups.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      InkWell(
                        onTap: () => onMuscle(i),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 55),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 28,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: const [
                                    Color(0xffff7878),
                                    Color(0xffffab56),
                                    Color(0xff5eee9d),
                                  ][i],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: JourneyTextWidget(group, 16, 22)),
                              JourneyTextWidget(copy.levels[i], 16, 22),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 9),
                    ProfileNoteWidget(
                      text: copy.estimateNote,
                      tracking: -.38,
                      icon: Icons.description,
                    ),
                  ] else if (stage is GymWorkoutSummary) ...[
                    const SizedBox(height: 16),
                    JourneyTextWidget(
                      setup.workouts[day],
                      33,
                      39,
                      bold: true,
                      tracking: -1.4,
                    ),
                    const SizedBox(height: 20),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          for (final (i, amount) in [
                            elapsed,
                            '${copy.quantity(volume)} kg',
                            '$count',
                          ].indexed) ...[
                            if (i != 0) const VerticalDivider(width: 1),
                            Expanded(
                              child: Column(
                                children: [
                                  JourneyTextWidget(
                                    amount,
                                    20,
                                    24,
                                    bold: true,
                                    center: true,
                                    tracking: -.65,
                                  ),
                                  const SizedBox(height: 2),
                                  JourneyTextWidget(
                                    copy.totals[i],
                                    13,
                                    19,
                                    muted: true,
                                    center: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 19),
                    for (final (index, id) in routine.indexed) ...[
                      if (index != 0) const Divider(height: 1),
                      WorkoutRowWidget(
                        image: photos.exercise(id),
                        title: training.exercises[id],
                        detail: sample
                            ? '3 × ${id == 2 ? 8 : 10} · ${WorkoutLog.loads[id]} kg'
                            : copy.summary(
                                log.read(day, id).where((s) => s.done).length,
                                log
                                    .read(day, id)
                                    .where((s) => s.done)
                                    .fold<int>(0, (n, s) => n + s.repetitions),
                              ),
                        onTap: () => onExercise(id),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          GymLineWidget(
                            icon: Icons.bar_chart,
                            title: copy.repetitions,
                            trailing: JourneyTextWidget('$reps', 16, 22),
                          ),
                          const Divider(height: 1),
                          GymLineWidget(
                            icon: Icons.schedule,
                            title: copy.totals.first,
                            trailing: JourneyTextWidget(elapsed, 16, 22),
                          ),
                        ],
                      ),
                    ),
                  ] else if (profile) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => onExplain('Lucas Costa'),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: Color(0xffb9d3ff),
                            foregroundColor: Color(0xff142447),
                            child: Text(
                              'LC',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const JourneyTextWidget(
                                  'Lucas Costa',
                                  16,
                                  21,
                                  strong: true,
                                ),
                                JourneyTextWidget(
                                  setup.options[4][preferences.equipment],
                                  14,
                                  19,
                                  muted: true,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 21),
                    JourneyTextWidget(
                      copy.preferences,
                      22,
                      28,
                      bold: true,
                      tracking: -.65,
                    ),
                    const SizedBox(height: 11),
                    for (final (i, name) in copy.settings.indexed) ...[
                      if (i != 0) const Divider(height: 1),
                      InkWell(
                        onTap: () => onSetting(i),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 55),
                          child: Row(
                            children: [
                              GymIconWidget(
                                const [
                                  Icons.track_changes,
                                  Icons.schedule,
                                  Icons.fitness_center,
                                  Icons.description,
                                ][i],
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: JourneyTextWidget(
                                  name,
                                  16,
                                  22,
                                  tracking: -.25,
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: JourneyTextWidget(
                                    values[i],
                                    16,
                                    22,
                                    tracking: -.35,
                                  ),
                                ),
                              ),
                              const Icon(Icons.chevron_right, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    JourneyTextWidget(
                      copy.account,
                      22,
                      28,
                      bold: true,
                      tracking: -.65,
                    ),
                    const SizedBox(height: 14),
                    GymLineWidget(
                      icon: Icons.star,
                      title: copy.pro,
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => onOpen(const GymPremium()),
                    ),
                    const Divider(height: 1),
                    GymLineWidget(
                      icon: Icons.favorite,
                      title: copy.health,
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => onExplain(copy.health),
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    JourneyTextWidget(
                      progress
                          ? copy.period
                          : measurement
                          ? copy.body
                          : copy.fatigue,
                      14,
                      20,
                      muted: true,
                    ),
                    JourneyTextWidget(
                      progress
                          ? '${saved ? 16 : 15} ${copy.workouts}'
                          : measurement
                          ? copy.weight(weights.firstOrNull ?? 72.4)
                          : copy.levels[muscle],
                      44,
                      51,
                      bold: true,
                      tracking: -1.8,
                    ),
                    if (progress) ...[
                      const SizedBox(height: 13),
                      ReportChartWidget(
                        values: [.5, .76, .76, .5, 1, saved ? 1 : .76],
                        labels: copy.dates,
                        description: copy.period,
                      ),
                      const SizedBox(height: 19),
                      JourneyTextWidget(
                        copy.evolution,
                        22,
                        28,
                        bold: true,
                        tracking: -.65,
                      ),
                      const SizedBox(height: 13),
                      JourneyTextWidget(
                        '${training.exercises[2]} · kg',
                        16,
                        22,
                        muted: true,
                      ),
                      const SizedBox(height: 12),
                      ReportChartWidget(
                        values: const [.2, .4, .4, .6, .8, .8, 1],
                        labels: copy.axis,
                        description: copy.evolution,
                        line: true,
                      ),
                      const SizedBox(height: 8),
                      GymLineWidget(
                        icon: Icons.track_changes,
                        title: copy.measure,
                        trailing: const Icon(Icons.chevron_right, size: 20),
                        onTap: () => onOpen(const GymMeasurements()),
                      ),
                    ] else if (measurement) ...[
                      const SizedBox(height: 30),
                      ReportChartWidget(
                        values: trend,
                        labels: [
                          copy.axis.first,
                          copy.axis[1],
                          weights.isEmpty ? copy.axis.last : copy.now,
                        ],
                        description: copy.body,
                        line: true,
                        orange: true,
                      ),
                      const SizedBox(height: 28),
                      JourneyTextWidget(
                        copy.records,
                        22,
                        28,
                        bold: true,
                        tracking: -.65,
                      ),
                      const SizedBox(height: 14),
                      for (final (i, v) in [
                        ...weights,
                        72.4,
                        72.1,
                      ].indexed) ...[
                        GymLineWidget(
                          icon: Icons.description,
                          title: i < weights.length
                              ? copy.now
                              : copy.days[i - weights.length],
                          trailing: JourneyTextWidget(copy.weight(v), 16, 22),
                        ),
                        const Divider(height: 1),
                      ],
                      GymLineWidget(
                        icon: Icons.camera_alt,
                        title: copy.photos,
                        trailing: const Icon(Icons.chevron_right, size: 20),
                        onTap: () => onExplain(copy.photos),
                      ),
                    ] else ...[
                      JourneyTextWidget(copy.last, 14, 20, muted: true),
                      const SizedBox(height: 18),
                      WorkoutRowWidget(
                        image: photos.exercise(focus),
                        title: training.exercises[focus],
                        detail: copy.summary(3, muscle == 0 ? 24 : 30),
                        onTap: () => onExercise(focus),
                      ),
                      const SizedBox(height: 21),
                      JourneyTextWidget(
                        copy.volume,
                        22,
                        28,
                        bold: true,
                        tracking: -.65,
                      ),
                      const SizedBox(height: 7),
                      ReportChartWidget(
                        values: const [.75, .84, .92, 1],
                        labels: copy.weeks,
                        orange: true,
                        description: copy.volume,
                      ),
                      GymLineWidget(
                        icon: Icons.bar_chart,
                        title: copy.recent,
                        trailing: JourneyTextWidget(
                          '${copy.quantity(const [1440, 1200, 1200][muscle])} kg',
                          16,
                          22,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ProfileNoteWidget(
                        text: copy.illustrative,
                        icon: Icons.description,
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (!tabbed)
              BaseStepActionsWidget(
                primary: action,
                style: style,
                onPressed: stage is GymWorkoutSummary && (saved || count == 0)
                    ? null
                    : onAction,
              ),
          ],
        ),
      ),
    );
  }
}

final class BodyMeasurementWidget extends StatefulWidget {
  const BodyMeasurementWidget({super.key});
  @override
  State<BodyMeasurementWidget> createState() => _BodyMeasurementWidgetState();
}

final class _BodyMeasurementWidgetState extends State<BodyMeasurementWidget> {
  double? value;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(ReportCopy.of(context).add),
    content: TextField(
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: ReportCopy.of(context).body,
        suffixText: 'kg',
      ),
      onChanged: (text) =>
          setState(() => value = double.tryParse(text.replaceAll(',', '.'))),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        onPressed: value != null && value! >= .1 && value! < 1000
            ? () => Navigator.pop(context, value)
            : null,
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
    ],
  );
}
