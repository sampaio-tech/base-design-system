import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_parts_widget.dart';
import 'strong_copy.dart';
import 'strong_stage.dart';

final class StrongPanelWidget extends StatelessWidget {
  const StrongPanelWidget({super.key, required this.child, this.vertical = 16});
  final Widget child;
  final double vertical;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: vertical),
    decoration: BoxDecoration(
      color: BaseThemeWidget.of(context).colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

final class StrongToolsWidget extends StatelessWidget {
  const StrongToolsWidget({
    super.key,
    required this.stage,
    required this.target,
    required this.catalog,
    required this.editWeight,
    required this.editRepetitions,
    required this.open,
  });
  final StrongStage stage;
  final StrengthTarget target;
  final ExerciseCatalog catalog;
  final VoidCallback editWeight, editRepetitions, open;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    final warm = stage is StrongWarmup;
    final source = switch (stage) {
      StrongMaximum(:final source) => source,
      _ => null,
    };
    final exercise = source?.exercise ?? Movement.bench;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutRowWidget(
          image: catalog.image(exercise),
          title: copy.names[exercise.index],
          detail: warm
              ? '${copy.target} · ${target.weight} kg × ${target.repetitions}'
              : '${copy.muscles[exercise.index]} · ${copy.equipment[catalog.equipment(exercise)]}',
          onTap: open,
        ),
        if (warm) ...[
          const SizedBox(height: 15),
          JourneyTextWidget(copy.prepare, 33, 39, bold: true, tracking: -1.4),
          const SizedBox(height: 12),
          JourneyTextWidget(copy.preview, 16, 23, muted: true),
          const SizedBox(height: 14),
          StrongPanelWidget(
            child: Column(
              children: [
                for (final (index, ratio) in const [50, 75, 90].indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  GymLineWidget(
                    icon: Icons.fitness_center,
                    title: '${copy.set} ${index + 1} · $ratio%',
                    trailing: Flexible(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: JourneyTextWidget(
                          '${(target.weight * ratio / 100).round()} kg × ${[target.repetitions, 5, 3][index]}',
                          16,
                          22,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          MemberNoteWidget(copy.separate, icon: Icons.description),
        ] else ...[
          const SizedBox(height: 17),
          JourneyTextWidget(copy.maximum, 14, 20, muted: true),
          JourneyTextWidget(
            '${target.maximum} kg',
            44,
            52,
            bold: true,
            tracking: -2,
          ),
          JourneyTextWidget(copy.formula, 14, 20, muted: true),
          if (source != null)
            JourneyTextWidget(copy.estimatePreview, 14, 20, muted: true),
          const SizedBox(height: 20),
          GymLineWidget(
            icon: Icons.fitness_center,
            title: copy.weight,
            trailing: JourneyTextWidget('${target.weight} kg', 16, 22),
            onTap: editWeight,
          ),
          const Divider(height: 1),
          GymLineWidget(
            icon: Icons.bar_chart,
            title: copy.reps,
            trailing: JourneyTextWidget('${target.repetitions}', 16, 22),
            onTap: editRepetitions,
          ),
          const SizedBox(height: 16),
          JourneyTextWidget(copy.percent, 22, 30, bold: true),
          const SizedBox(height: 10),
          for (final (i, ratio) in const [90, 80, 70].indexed) ...[
            if (i > 0) const Divider(height: 1),
            StrongMetricWidget(
              title: '$ratio%',
              value:
                  '${(target.maximum * ratio / 100).toStringAsFixed(1).replaceAll(".", copy.portuguese ? "," : ".")} kg',
              color: const [
                Color(0xff77baff),
                Color(0xffb29aff),
                Color(0xff65d99b),
              ][i],
            ),
          ],
        ],
      ],
    );
  }
}

final class StrongMetricWidget extends StatelessWidget {
  const StrongMetricWidget({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });
  final String title, value;
  final Color color;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 55),
    child: Row(
      children: [
        Container(
          width: 6,
          height: 30,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: JourneyTextWidget(title, 16, 22)),
        JourneyTextWidget(value, 16, 22),
      ],
    ),
  );
}

final class StrongPlatesWidget extends StatelessWidget {
  const StrongPlatesWidget({
    super.key,
    required this.target,
    required this.edit,
  });
  final StrengthTarget target;
  final VoidCallback edit;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    final plates = [
      for (final plate in target.plates)
        for (int i = 0; i < plate.count; i++) plate.mass,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(copy.load, 14, 20, muted: true),
        InkWell(
          onTap: edit,
          child: JourneyTextWidget(
            '${target.weight} kg',
            44,
            52,
            bold: true,
            tracking: -2,
          ),
        ),
        JourneyTextWidget(copy.bar, 14, 20, muted: true),
        const SizedBox(height: 25),
        Semantics(
          image: true,
          label: '${copy.side} · ${target.side} kg',
          child: SizedBox(
            height: 116,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 11,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xffb3bac2), Color(0xff79838f)],
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      for (final mass in plates.reversed) PlateWidget(mass),
                      const SizedBox(width: 124),
                      for (final mass in plates) PlateWidget(mass),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        JourneyTextWidget(copy.side, 22, 30, bold: true),
        const SizedBox(height: 10),
        for (final (index, plate) in target.plates.indexed) ...[
          if (index > 0) const Divider(height: 1),
          StrongMetricWidget(
            title: '${copy.plate} ${plate.mass} kg',
            value: '${plate.count}',
            color: plate.mass >= 10
                ? const Color(0xffffac5b)
                : const Color(0xff80baff),
          ),
        ],
        const SizedBox(height: 15),
        StrongPanelWidget(
          vertical: 34,
          child: MemberStatisticsWidget(
            values: ['${target.side} kg', '20 kg', '${target.side} kg'],
            labels: copy.sides,
          ),
        ),
      ],
    );
  }
}

final class PlateWidget extends StatelessWidget {
  const PlateWidget(this.mass, {super.key});
  final int mass;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 1),
    width: 31,
    height: mass >= 10 ? 116 : 70,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: mass >= 10 ? const Color(0xffbd6600) : const Color(0xff2665ce),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      '$mass',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
