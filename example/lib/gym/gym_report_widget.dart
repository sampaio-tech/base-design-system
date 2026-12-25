import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import 'gym_copy.dart';
import 'gym_stage.dart';
import 'gym_plan_controls_widget.dart';
import 'gym_media_widget.dart';
import 'measurement_series.dart';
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
  final int duration, muscle, minutes;
  final MeasurementSeries weights;
  final List<int> routine;
  final WorkoutLog log;
  bool get saved => log.saved;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final copy = ReportCopy.of(context);
    final setup = GymCopy.of(context);
    final training = TrainingCopy.of(context);
    final theme = BaseThemeWidget.of(context);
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
    final day = log.slot.day;
    late final record = log.review(minutes);
    late final count = record.sets.length;
    late final volume = record.volume;
    late final reps = record.repetitions;
    late final elapsed = '${record.minutes} min';
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(20) > 24;
    final focus = const [2, 4, 0][muscle];
    final values = [
      preferences.goal == 0 ? copy.mass : setup.options[0][preferences.goal],
      '$duration min',
      preferences.experience == 1
          ? copy.level
          : setup.options[3][preferences.experience],
      training.days,
    ];
    final entries = weights.kilograms;
    return BaseScaffoldWidget(
      minimum: EdgeInsets.fromLTRB(20, 47, 20, tabbed ? 0 : 32),
      bottomNavigationBar: fatigue
          ? TrainingTabsWidget(plan: true, index: 3, onSelect: onTab)
          : tabbed
          ? TrainingTabsWidget(
              horizontalWeights: true,
              balanceLabels: progress && compact,
              index: profile ? 4 : 3,
              onSelect: onTab,
            )
          : null,
      header: fatigue
          ? GymPlanHeaderWidget(
              title: title,
              action: copy.fatigue,
              onPressed: onAction,
            )
          : BaseActionBarWidget(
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
                    color: theme.colors.contentPrimary,
                    alignment: AlignmentDirectional.centerEnd,
                    padding: EdgeInsets.zero,
                    tooltip: measurement
                        ? copy.add
                        : progress
                        ? copy.period
                        : profile
                        ? copy.preferences
                        : MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: stage is GymWorkoutSummary ? onBack : onAction,
                    icon: !measurement && !progress && tabbed
                        ? const GymAdjustmentsWidget()
                        : Icon(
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
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fatigue) ...[
            const SizedBox(height: 18),
            GymLabelWidget(
              copy.estimate,
              15,
              weight: FontWeight.w400,
              color: GymAppearance.of(context).muted,
            ),
            const SizedBox(height: 20),
            MuscleMapWidget(description: copy.fatigue),
            const SizedBox(height: 9),
            Row(
              textDirection: TextDirection.ltr,
              children: [
                for (final label in [training.frontView, training.backView])
                  Expanded(
                    child: GymLabelWidget(
                      label,
                      13,
                      color: GymAppearance.of(context).muted,
                      align: TextAlign.center,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            for (final (index, group) in copy.groups.indexed) ...[
              if (index > 0) const Divider(height: 1, indent: 34),
              GymFatigueLevelWidget(
                group: group,
                level: copy.levels[index],
                index: index,
                onTap: () => onMuscle(index),
              ),
            ],
            const SizedBox(height: 15),
            DecoratedBox(
              decoration: BoxDecoration(
                color: GymAppearance.of(context).surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    BaseIconWidget(
                      BaseIconData.info,
                      size: 21,
                      color: GymAppearance.of(context).muted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GymLabelWidget(
                        copy.estimateNote,
                        14,
                        weight: FontWeight.w400,
                        color: GymAppearance.of(context).muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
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
            if (compact) ...[
              for (final (index, text) in [
                elapsed,
                '${copy.quantity(volume)} kg',
                '$count',
              ].indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      JourneyTextWidget(
                        copy.totals[index],
                        15,
                        21,
                        muted: true,
                      ),
                      JourneyTextWidget(text, 20, 24, bold: true),
                    ],
                  ),
                ),
            ] else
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
                detail: log.sample
                    ? '3 × ${id == 2 ? 8 : 10} · ${WorkoutLog.loads[id]} kg'
                    : copy.summary(
                        log.read(id).where((s) => s.done).length,
                        log
                            .read(id)
                            .where((s) => s.done)
                            .fold<int>(0, (n, s) => n + s.repetitions),
                      ),
                onTap: () => onExercise(id),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                        child: JourneyTextWidget(name, 16, 22, tracking: -.25),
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
            JourneyTextWidget(copy.account, 22, 28, bold: true, tracking: -.65),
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
                  ? (log.records.isEmpty ? copy.period : copy.combined)
                  : measurement
                  ? (entries.isEmpty
                        ? '${copy.body} · ${copy.sampleWeight}'
                        : copy.body)
                  : copy.fatigue,
              14,
              20,
              muted: true,
            ),
            JourneyTextWidget(
              progress
                  ? copy.workoutCount(log.total)
                  : measurement
                  ? copy.weight(entries.lastOrNull ?? 72.4)
                  : copy.levels[muscle],
              44,
              51,
              bold: true,
              tracking: -1.8,
            ),
            if (progress) ...[
              if (log.records.isNotEmpty) ...[
                JourneyTextWidget(
                  copy.breakdown(WorkoutLog.sampleCount, log.records.length),
                  14,
                  20,
                  muted: true,
                ),
                const SizedBox(height: 16),
                JourneyTextWidget(copy.samplePeriod, 14, 20, muted: true),
              ],
              const SizedBox(height: 13),
              ReportChartWidget(
                values: [
                  for (final count in WorkoutLog.weeklySample) count / 4,
                ],
                labels: copy.dates,
                description: [
                  copy.samplePeriod,
                  for (final (i, date) in copy.dates.indexed)
                    '$date · ${copy.workoutCount(WorkoutLog.weeklySample[i])}',
                ].join(', '),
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
              if (entries.isNotEmpty) ...[
                JourneyTextWidget(copy.entryOrder, 14, 20, muted: true),
                if (weights.minimum != weights.maximum)
                  JourneyTextWidget(
                    copy.scale(weights.minimum, weights.maximum),
                    14,
                    20,
                  ),
                const SizedBox(height: 12),
              ],
              ReportChartWidget(
                values: entries.isEmpty
                    ? const [.86, .91, .96, .97, 1.0]
                    : weights.points,
                labels: entries.isEmpty
                    ? copy.axis
                    : ['#1', if (entries.length > 1) '#${entries.length}'],
                description: copy.weightChart(entries),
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
              for (final (index, value) in entries.reversed.indexed) ...[
                GymLineWidget(
                  icon: Icons.description,
                  title: copy.entry(entries.length - index),
                  trailing: Flexible(
                    child: JourneyTextWidget(copy.weight(value), 16, 22),
                  ),
                ),
                const Divider(height: 1),
              ],
              if (entries.isNotEmpty) ...[
                const SizedBox(height: 16),
                JourneyTextWidget(copy.sampleWeight, 16, 22, bold: true),
              ],
              for (final (i, v) in (const [72.4, 72.1]).indexed) ...[
                GymLineWidget(
                  icon: Icons.description,
                  title: copy.days[i],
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
      footer: tabbed
          ? null
          : BaseStepActionsWidget(
              fixed: true,
              primary: action,
              style: style,
              onPressed: stage is GymWorkoutSummary && (saved || count == 0)
                  ? null
                  : onAction,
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
  bool closing = false;

  void close(double? result) {
    if (!mounted || closing || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    closing = true;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(ReportCopy.of(context).add),
    content: TextField(
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: ReportCopy.of(context).body,
        suffixText: 'kg',
      ),
      textInputAction: TextInputAction.done,
      onSubmitted: (text) {
        final parsed = MeasurementSeries.parse(text);
        if (parsed != null) close(parsed);
      },
      onChanged: (text) =>
          setState(() => value = MeasurementSeries.parse(text)),
    ),
    actions: [
      TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: () => close(null),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: value == null ? null : () => close(value),
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
    ],
  );
}

final class GymFatigueLevelWidget extends StatelessWidget {
  const GymFatigueLevelWidget({
    super.key,
    required this.group,
    required this.level,
    required this.index,
    required this.onTap,
  });
  final String group, level;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = GymAppearance.of(context).levels[index];
    return Semantics(
      button: true,
      label: group,
      value: level,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              for (int bar = 0; bar < 3; bar++)
                Container(
                  width: 5,
                  height: 12.0 + 6 * bar,
                  margin: EdgeInsetsDirectional.only(
                    end: 2,
                    top: 12.0 - 6 * bar,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: bar < 3 - index
                        ? color
                        : BaseThemeWidget.of(context).colors.borderOpaque,
                  ),
                ),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      GymLabelWidget(group, 16),
                      GymLabelWidget(
                        level,
                        15,
                        color: color,
                        weight: FontWeight.w800,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
