import 'workout_log.dart';
import 'gym_stage.dart';
import 'gym_training_widget.dart';
import '../journey/fonts.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import 'gym_copy.dart';
import 'gym_media_widget.dart';
import 'gym_plan_widget.dart';

typedef GymPhotos = ({
  ImageProvider<Object>? welcome,
  ImageProvider<Object>? plan,
});
typedef GymSlot = ({int day, TimeOfDay time});

final class GymFlowWidget extends StatefulWidget {
  const GymFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
    this.photos,
    this.workoutPhotos = const WorkoutPhotos(),
  }) : assert(initial >= 0 && initial < 24);
  final int initial;
  final VoidCallback onExit;
  final GymPhotos? photos;
  final WorkoutPhotos workoutPhotos;
  @override
  State<GymFlowWidget> createState() => _GymFlowWidgetState();
}

final class _GymFlowWidgetState extends State<GymFlowWidget> {
  late List<GymStage> history = [GymStage.order[widget.initial]];
  GymStage get stage => history.last;
  late WorkoutLog log = switch (GymStage.order[widget.initial]) {
    GymWorkoutSummary() => WorkoutLog.preview(summary: true),
    GymExercise() || GymRest() => WorkoutLog.preview(summary: false),
    _ => const WorkoutLog(),
  };
  GymPreferences preferences = const GymPreferences();
  GymEquipmentChoice? equipmentDraft;
  GymEquipmentChoice get equipment =>
      equipmentDraft ?? preferences.equipmentChoice;
  bool get cardio => preferences.equipmentChoice.cardio;
  bool reminder = true, report = false;
  List<List<int>> routines = const [
    [2, 4, 5],
    [0, 3, 1],
    [0, 2, 4],
  ];
  int duration = 45;
  List<GymSlot> slots = const [
    (day: 0, time: TimeOfDay(hour: 18, minute: 0)),
    (day: 2, time: TimeOfDay(hour: 18, minute: 0)),
    (day: 4, time: TimeOfDay(hour: 18, minute: 0)),
  ];

  void go(GymStage next) {
    if (stage == next) return;
    setState(() {
      if (stage is GymEquipment && next is GymSchedule) {
        preferences = preferences.confirmEquipment(equipment);
      }
      equipmentDraft = null;
      final previous = history.indexOf(next);
      history = List.unmodifiable(
        previous < 0 ? [...history, next] : history.take(previous + 1),
      );
    });
  }

  void back() {
    equipmentDraft = null;
    if (history.length > 1) {
      setState(
        () => history = List.unmodifiable(history.take(history.length - 1)),
      );
    } else if (stage is GymWelcome) {
      widget.onExit();
    } else {
      setState(() => history = [stage.previous]);
    }
  }

  Future<void> editSlot(int index) async {
    final updated = await BaseAdaptiveSheetWidget.show<GymSlot>(
      context,
      preferredHeight: 480,
      child: GymScheduleEditorWidget(
        slot: slots[index],
        excluded: {
          for (final (position, slot) in slots.indexed)
            if (position != index) slot.day,
        },
      ),
    );
    if (updated != null && mounted) {
      setState(() => slots = List.unmodifiable([...slots]..[index] = updated));
    }
  }

  Future<void> notice(
    String title, {
    String? message,
    bool offerPlan = false,
  }) async {
    final review = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message ?? GymCopy.of(context).demo),
        actions: [
          if (offerPlan)
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                GymCopy.of(context).entries[const GymHome().position],
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted && review == true) go(const GymHome());
  }

  @override
  Widget build(BuildContext context) {
    return BaseFlowWidget<GymStage>(
      steps: history,
      onBack: back,
      builder: (context, current) {
        final copy = GymCopy.of(context);
        final theme = BaseThemeWidget.of(context);
        if (current is GymTraining) {
          return GymTrainingWidget(
            initial: current,
            photos: widget.workoutPhotos,
            slots: slots,
            duration: duration,
            cardio: cardio,
            preferences: preferences,
            routines: routines,
            onRoutines: (value) => setState(() => routines = value),
            initialLog: log,
            onLog: (value) => log = value,
            onEdit: () => go(const GymSchedule()),
            onDuration: (value) => setState(() => duration = value),
            onPreferences: (value) => setState(() => preferences = value),
            onSlot: editSlot,
            onExit: history.length > 1 ? back : widget.onExit,
          );
        }
        final welcome = current is GymWelcome;
        final title = copy.questions[current.position];
        final valid = current is! GymMuscles || preferences.muscles.isNotEmpty;
        final questionHeader = current is GymQuestion || current is GymSchedule;

        return BaseScaffoldWidget(
          minimum: EdgeInsets.fromLTRB(
            20,
            questionHeader ? 42 : 47,
            20,
            welcome ? 16 : 32,
          ),
          header: welcome
              ? Row(
                  children: [
                    const Expanded(
                      child: JourneyTextWidget(
                        'Gym WP',
                        26,
                        32,
                        bold: true,
                        tracking: -.85,
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        alignment: AlignmentDirectional.centerEnd,
                      ),
                      onPressed: () => notice(copy.login),
                      child: JourneyTextWidget(copy.login, 15, 20),
                    ),
                  ],
                )
              : questionHeader
              ? BaseStepHeaderWidget(
                  page: current.position,
                  count: 6,
                  label: '${current.position} ${copy.progress} 6',
                  onPrevious: back,
                )
              : Row(
                  children: [
                    BackButton(onPressed: back),
                    Expanded(
                      child: JourneyTextWidget(
                        current is GymSummary ? copy.plan : copy.reminders,
                        20,
                        28,
                        bold: true,
                        center: true,
                        tracking: -.6,
                      ),
                    ),
                    if (current is GymSummary)
                      IconButton(
                        tooltip: copy.edit,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => go(const GymGoal()),
                      )
                    else
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => go(const GymHome()),
                        child: JourneyTextWidget(copy.skip, 15, 20),
                      ),
                  ],
                ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (welcome) ...[
                const SizedBox(height: 15),
                GymMediaWidget(photo: widget.photos?.welcome, welcome: true),
                const SizedBox(height: 15),
              ] else if (questionHeader) ...[
                const SizedBox(height: 21),
              ] else ...[
                SizedBox(height: current is GymSummary ? 20 : 17),
                if (current is GymReminders) ...[
                  GymReminderBannerWidget(
                    time: clockTime(slots.first.time, advance: 15),
                  ),
                  const SizedBox(height: 15),
                ],
              ],
              if (current is! GymSummary)
                JourneyTextWidget(title, 33, 36, bold: true, tracking: -1.65),
              if (welcome || questionHeader) ...[
                const SizedBox(height: 12),
                JourneyTextWidget(
                  copy.hints[current.position],
                  16,
                  23,
                  muted: true,
                  tracking: -.3,
                ),
                const SizedBox(height: 27),
              ],
              if (current is GymQuestion)
                GymChoicesWidget(
                  question: current,
                  selected: current is GymEquipment
                      ? {equipment.location.index}
                      : preferences.selected(current),
                  onSelect: (index) {
                    if (stage != current) return;
                    setState(() {
                      if (current is GymEquipment) {
                        equipmentDraft = (
                          location: GymLocation.choices[index],
                          cardio: equipment.cardio,
                        );
                      } else {
                        preferences = preferences.choose(current, index);
                      }
                    });
                  },
                  cardio: equipment.cardio,
                  onCardio: (value) {
                    if (stage != current) return;
                    setState(
                      () => equipmentDraft = (
                        location: equipment.location,
                        cardio: value,
                      ),
                    );
                  },
                ),
              if (current is GymSchedule)
                GymScheduleWidget(
                  slots: slots,
                  duration: duration,
                  onEdit: editSlot,
                  onDuration: (value) => setState(() => duration = value),
                ),
              if (current is GymSummary)
                GymSummaryWidget(
                  slots: slots,
                  duration: duration,
                  goal: preferences.goal,
                  location: preferences.equipment,
                  muscles: preferences.muscles,
                  cardio: cardio,
                  photo: widget.photos?.plan,
                  onDetails: (index) => notice(
                    copy.workouts[index],
                    message:
                        '${index == 2 && !cardio ? copy.options[0][1] : copy.details[index]} · $duration min · ${slots[index].time.format(context)}',
                  ),
                ),
              if (current is GymReminders)
                GymRemindersWidget(
                  slots: slots,
                  reminder: reminder,
                  report: report,
                  onReminder: (value) => setState(() => reminder = value),
                  onReport: (value) => setState(() => report = value),
                  onHealth: () => notice(copy.health),
                ),
            ],
          ),
          footer: BaseStepActionsWidget(
            fixed: true,
            primary: copy.action(current),
            onPressed: !valid
                ? null
                : () async {
                    if (current != stage) return;
                    if (current is! GymReminders) {
                      go(current.next);
                      return;
                    }
                    await notice(copy.saved, offerPlan: true);
                    if (mounted && stage is GymReminders) {
                      go(const GymSummary());
                    }
                  },
            secondary: welcome ? copy.explore : null,
            onSecondary: () => go(const GymPrograms()),
            style: primaryActionStyle(
              context,
              TextStyle(
                fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
                fontFamilyFallback: const ['Inter'],
                fontWeight: FontWeight.w500,
                fontSize: 18,
                letterSpacing: -.15,
              ),
            ),
          ),
        );
      },
    );
  }
}

final class GymChoicesWidget extends StatelessWidget {
  const GymChoicesWidget({
    super.key,
    required this.question,
    required this.selected,
    required this.onSelect,
    required this.cardio,
    required this.onCardio,
  });
  final GymQuestion question;
  final Set<int> selected;
  final ValueChanged<int> onSelect;
  final bool cardio;
  final ValueChanged<bool> onCardio;
  static const icons = [
    [
      Icons.fitness_center,
      Icons.bolt,
      Icons.monitor_heart,
      Icons.track_changes,
    ],
    [Icons.schedule, Icons.description, Icons.bar_chart, Icons.favorite],
    [
      Icons.fitness_center,
      Icons.monitor_heart,
      Icons.bolt,
      Icons.directions_run,
      Icons.track_changes,
    ],
    [Icons.star, Icons.fitness_center, Icons.local_fire_department],
    [Icons.fitness_center, Icons.bolt, Icons.favorite],
  ];
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return Column(
      children: [
        for (final (index, label) in copy.options[question.optionGroup].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BaseChoiceTileWidget(
              key: ValueKey('choice-$index'),
              title: JourneyTextWidget(label, 16, 23, tracking: -.27),
              leading: GymIconWidget(icons[question.optionGroup][index]),
              selected: selected.contains(index),
              multiple: question.multiple,
              onTap: () => onSelect(index),
              detail: question is GymExperience
                  ? JourneyTextWidget(
                      copy.experience[index],
                      14,
                      20,
                      muted: true,
                      tracking: -.31,
                    )
                  : null,
            ),
          ),
        if (question is GymEquipment)
          GymLineWidget(
            icon: Icons.directions_run,
            title: copy.cardio,
            detail: copy.weekly,
            trailing: GymToggleWidget(
              value: cardio,
              label: copy.cardio,
              onChanged: onCardio,
            ),
          ),
      ],
    );
  }
}
