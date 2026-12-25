import 'workout_log.dart';
import 'gym_report_widget.dart';
import 'gym_plan_controls_widget.dart';
import 'report_copy.dart';
import 'gym_subscription_widget.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/fonts.dart';
import '../journey/journey_widget.dart';
import 'gym_stage.dart';
import 'gym_flow_widget.dart';
import 'gym_copy.dart';
import 'gym_media_widget.dart';
import 'training_copy.dart';
import 'training_media_widget.dart';
import 'training_sets_widget.dart';

final class GymTrainingWidget extends StatefulWidget {
  const GymTrainingWidget({
    super.key,
    required this.initial,
    required this.photos,
    required this.slots,
    required this.duration,
    required this.cardio,
    required this.preferences,
    required this.routines,
    required this.onRoutines,
    required this.initialLog,
    required this.onLog,
    required this.onDuration,
    required this.onSlot,
    required this.onPreferences,
    required this.onEdit,
    required this.onExit,
  });
  final GymTraining initial;
  final WorkoutPhotos photos;
  final List<GymSlot> slots;
  final int duration;
  final bool cardio;
  final GymPreferences preferences;
  final List<List<int>> routines;
  final ValueChanged<List<List<int>>> onRoutines;
  final WorkoutLog initialLog;
  final ValueChanged<WorkoutLog> onLog;
  final ValueChanged<int> onDuration, onSlot;
  final ValueChanged<GymPreferences> onPreferences;
  final VoidCallback onEdit, onExit;
  @override
  State<GymTrainingWidget> createState() => _GymTrainingWidgetState();
}

final class _GymTrainingWidgetState extends State<GymTrainingWidget> {
  late GymTraining stage = widget.initial;
  List<GymTraining> history = const [];
  int day = 0, week = 1, programFilter = 0, exercise = 5, restSeconds = 90;
  int? replacing;
  bool searching = false;
  String query = '';
  Set<int> favorites = const {};
  List<List<int>> get routines => widget.routines;
  List<WorkSet> current = const [
    (weight: 20, repetitions: 10, done: true),
    (weight: 20, repetitions: 10, done: false),
    (weight: 20, repetitions: 10, done: false),
  ];
  late WorkoutLog log = widget.initialLog;
  List<WorkSet> get sets => current;
  set sets(List<WorkSet> value) {
    current = value;
    log = log.write(day, exercise, value);
    widget.onLog(log);
    saved = false;
  }

  int muscle = 0;
  List<double> weights = const [];
  Subscription plan = const Annual();
  bool saved = false;
  final elapsed = Stopwatch();
  void explain(String title) =>
      showDetails(title, ReportCopy.of(context).local);
  void openMuscle(int index) {
    muscle = index;
    go(const GymMuscle());
  }

  Future<void> setting(int index) async {
    final copy = GymCopy.of(context);
    final report = ReportCopy.of(context);
    const durations = [30, 45, 60, 90];
    final question = index == 0 ? const GymGoal() : const GymExperience();
    final options = switch (index) {
      1 => [for (final d in durations) '$d min'],
      3 => [
        for (final slot in widget.slots)
          '${copy.days[slot.day]} · ${slot.time.format(context)}',
      ],
      _ => copy.options[question.optionGroup],
    };
    final selected = await choose(
      report.settings[index],
      options,
      selected: switch (index) {
        1 => durations.indexOf(widget.duration),
        3 => null,
        _ => widget.preferences.selected(question).single,
      },
    );
    if (!mounted || selected == null) return;
    if (index == 1) {
      widget.onDuration(durations[selected]);
    } else if (index == 3) {
      widget.onSlot(selected);
    } else {
      widget.onPreferences(widget.preferences.choose(question, selected));
    }
  }

  Future<void> reportAction() async {
    final report = ReportCopy.of(context);
    switch (stage) {
      case GymFatigue():
        final selected = await choose(report.fatigue, report.groups);
        if (mounted && selected != null) {
          openMuscle(selected);
        }
      case GymMuscle():
        go(const GymProgress());
      case GymProgress():
        await showDetails(
          report.period,
          [
            for (final (i, date) in report.dates.indexed)
              '$date · ${[2, 3, 3, 2, 4, saved ? 2 : 1][i]} ${report.workouts}',
          ].join('\n'),
        );
      case GymAccount():
        final selected = await choose(report.preferences, report.settings);
        if (mounted && selected != null) {
          await setting(selected);
        }
      case GymMeasurements():
        final value = await showDialog<double>(
          context: context,
          builder: (context) => const BodyMeasurementWidget(),
        );
        if (mounted && value != null) {
          setState(() => weights = List.unmodifiable([value, ...weights]));
        }
      case GymWorkoutSummary():
        if (saved) return;
        elapsed.stop();
        setState(() => saved = true);
        await showDetails(report.saved, report.local);
        if (mounted) {
          go(const GymProgress());
        }
      default:
        break;
    }
  }

  void closePlans() {
    if (!history.any((item) => item is! GymSubscription)) {
      widget.onExit();
      return;
    }
    setState(() {
      final index = history.lastIndexWhere((item) => item is! GymSubscription);
      stage = history[index];
      history = List.unmodifiable(history.take(index));
    });
  }

  void go(GymTraining next) {
    if (stage == next) return;
    setState(() {
      history = List.unmodifiable([...history, stage]);
      stage = next;
      query = '';
      searching = false;
    });
  }

  void back() {
    if (history.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      if (stage is GymCatalog) replacing = null;
      stage = history.last;
      history = List.unmodifiable(history.take(history.length - 1));
      query = '';
      searching = false;
    });
  }

  Future<int?> choose(String title, List<String> labels, {int? selected}) =>
      BaseAdaptiveSheetWidget.show<int>(
        context,
        preferredHeight: 90.0 + 56 * labels.length,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JourneyTextWidget(title, 22, 30, bold: true),
            for (final (index, label) in labels.indexed)
              ListTile(
                selected: selected == index,
                selectedColor: BaseThemeWidget.of(
                  context,
                ).colors.contentPrimary,
                trailing: selected == index ? const Icon(Icons.check) : null,
                title: Text(label),
                onTap: () =>
                    Navigator.of(context, rootNavigator: true).pop(index),
              ),
          ],
        ),
      );
  Future<void> restPicker() async {
    const values = [30, 45, 60, 90, 120, 180];
    final index = await choose(TrainingCopy.of(context).rest, [
      for (final seconds in values) '$seconds s',
    ], selected: values.indexOf(restSeconds));
    if (mounted && index != null) setState(() => restSeconds = values[index]);
  }

  void openExercise(int value) {
    if (replacing case final slot?) {
      final routine = [...routines[day]]..[slot] = value;
      widget.onRoutines(
        List.unmodifiable(
          [...routines]..[day] = List<int>.unmodifiable(routine),
        ),
      );
      back();
      return;
    }
    exercise = value;
    current = log.read(day, value);
    elapsed.start();
    go(const GymExercise());
  }

  int get totalSets => routines[day].fold<int>(
    0,
    (total, item) => total + log.read(day, item).length,
  );

  String? uniformLoad(int item) {
    final items = log.read(day, item);
    return items.isNotEmpty &&
            items.every((value) => value.weight == items.first.weight)
        ? '${items.first.weight} kg'
        : null;
  }

  String exerciseDetails(int item) {
    final items = log.read(day, item);
    if (items.isNotEmpty &&
        items.every(
          (value) =>
              value.weight == items.first.weight &&
              value.repetitions == items.first.repetitions,
        )) {
      return '${items.length} × ${items.first.repetitions}';
    }
    return ReportCopy.of(
      context,
    ).summary(items.length, items.fold<int>(0, (n, s) => n + s.repetitions));
  }

  void openDay(int index) {
    day = index;
    go(const GymDay());
  }

  Future<void> swap() async {
    final copy = TrainingCopy.of(context);
    final slot = await choose(copy.swap, [
      for (final item in routines[day]) copy.exercises[item],
    ]);
    if (slot == null || !mounted) return;
    replacing = slot;
    go(const GymCatalog());
  }

  Future<void> showDetails(String title, String detail) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void selectTab(int index) {
    final target = const <GymTraining>[
      GymHome(),
      GymPrograms(),
      GymCatalog(),
      GymProgress(),
      GymAccount(),
    ][index];
    if (target == stage) return;
    final prior = history.indexOf(target);
    if (prior < 0) {
      go(target);
      return;
    }
    setState(() {
      stage = target;
      history = List.unmodifiable(history.take(prior));
      query = '';
      searching = false;
      replacing = null;
    });
  }

  void finish() {
    if (stage is GymDay) {
      openExercise(routines[day].first);
      return;
    }
    if (stage is GymRest) {
      if (history.isNotEmpty && history.last is GymExercise) {
        back();
      } else {
        setState(() => stage = const GymExercise());
      }
      return;
    }
    final index = sets.indexWhere((item) => !item.done);
    if (index < 0) {
      go(const GymWorkoutSummary());
      return;
    }
    final item = sets[index];
    setState(() {
      sets = List.unmodifiable(
        [...sets]
          ..[index] = (
            weight: item.weight,
            repetitions: item.repetitions,
            done: true,
          ),
      );
    });
    if (sets.every((item) => item.done)) {
      go(const GymWorkoutSummary());
    } else {
      go(const GymRest());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseFlowWidget<GymTraining>(
      steps: [...history, stage],
      onBack: back,
      builder: (context, stage) {
        final copy = TrainingCopy.of(context);
        final setup = GymCopy.of(context);
        final theme = BaseThemeWidget.of(context);
        final home = stage is GymHome;
        final programs = stage is GymPrograms;
        final catalog = stage is GymCatalog;
        final tabbed = home || programs || catalog;
        final currentStage = stage;
        final title = switch (stage) {
          GymReport() => setup.entries[stage.position],
          GymHome() => copy.myPlan,
          GymPrograms() => copy.tabs[1],
          GymDay() => setup.days[widget.slots[day].day],
          GymCatalog() => copy.tabs[2],
          GymExercise() => copy.exercises[exercise],
          GymRest() => copy.timer,
        };
        final actionStyle = primaryActionStyle(
          context,
          TextStyle(
            fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
            fontFamilyFallback: const ['Inter'],
            fontWeight: FontWeight.w500,
            fontSize: stage is GymSubscription && stage is! GymOffer ? 17 : 18,
            letterSpacing: -.15,
          ),
        );
        final photos = widget.photos;
        if (currentStage is GymReport) {
          return currentStage is GymSubscription
              ? GymSubscriptionWidget(
                  stage: currentStage,
                  photo: photos.deadlift,
                  plan: plan,
                  onSelect: (value) => setState(() => plan = value),
                  onOpen: go,
                  onClose: closePlans,
                  onBack: back,
                  onExplain: explain,
                  style: actionStyle,
                )
              : GymReportWidget(
                  stage: currentStage,
                  onOpen: go,
                  onBack: back,
                  onTab: selectTab,
                  onExercise: openExercise,
                  onSetting: setting,
                  onAction: reportAction,
                  onExplain: explain,
                  photos: photos,
                  preferences: widget.preferences,
                  duration: widget.duration,
                  style: actionStyle,
                  muscle: muscle,
                  onMuscle: openMuscle,
                  weights: weights,
                  saved: saved,
                  day: day,
                  routine: [
                    ...routines[day],
                    for (final entry in log.entries)
                      if (entry.day == day &&
                          !routines[day].contains(entry.exercise) &&
                          entry.sets.any((item) => item.done))
                        entry.exercise,
                  ],
                  log: log,
                  minutes: elapsed.elapsed.inMinutes,
                );
        }
        return BaseScaffoldWidget(
          minimum: EdgeInsets.fromLTRB(20, 47, 20, tabbed ? 0 : 32),
          bottomNavigationBar: home
              ? TrainingTabsWidget(plan: true, index: 0, onSelect: selectTab)
              : tabbed
              ? TrainingTabsWidget(
                  horizontalWeights: true,
                  index: programs ? 1 : 2,
                  onSelect: selectTab,
                )
              : null,
          header: home || stage is GymDay
              ? GymPlanHeaderWidget(
                  title: title,
                  action: home ? setup.edit : copy.swap,
                  onPressed: home ? widget.onEdit : swap,
                  onBack: home ? null : back,
                )
              : BaseActionBarWidget(
                  children: [
                    if (!programs) BackButton(onPressed: back),
                    Expanded(
                      child: JourneyTextWidget(
                        title,
                        programs ? 26 : 20,
                        32,
                        bold: true,
                        center: !programs,
                        tracking: -.85,
                      ),
                    ),
                    IconButton(
                      tooltip: programs
                          ? copy.programs
                          : catalog
                          ? copy.add
                          : stage is GymExercise
                          ? copy.favorite
                          : copy.rest,
                      color: theme.colors.contentPrimary,
                      alignment: AlignmentDirectional.centerEnd,
                      padding: EdgeInsets.zero,
                      icon: stage is GymRest
                          ? const GymAdjustmentsWidget()
                          : Icon(switch (stage) {
                              GymReport() => Icons.info,
                              GymHome() || GymRest() => Icons.tune,
                              GymPrograms() => Icons.search,
                              GymDay() => Icons.edit_outlined,
                              GymCatalog() => Icons.add,
                              GymExercise() =>
                                favorites.contains(exercise)
                                    ? Icons.star
                                    : Icons.star_border,
                            }),
                      onPressed: () {
                        switch (stage) {
                          case GymReport():
                            break;
                          case GymHome():
                          case GymDay():
                            break;
                          case GymPrograms():
                            setState(() {
                              searching = !searching;
                              query = '';
                            });
                          case GymCatalog():
                            choose(copy.tabs[2], copy.exercises).then((index) {
                              if (mounted && index != null) {
                                openExercise(index);
                              }
                            });
                          case GymExercise():
                            setState(
                              () => favorites = Set.unmodifiable(
                                favorites.contains(exercise)
                                    ? ({...favorites}..remove(exercise))
                                    : {...favorites, exercise},
                              ),
                            );
                          case GymRest():
                            restPicker();
                        }
                      },
                    ),
                  ],
                ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: catalog
                    ? 13
                    : home || programs
                    ? 17
                    : 15,
              ),
              if (home) ...[
                BaseUnitSelectorWidget<int>(
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  options: [
                    for (final (index, label) in [
                      widget.preferences.goal == 0
                          ? copy.mass
                          : setup.options[0][widget.preferences.goal],
                      copy.days,
                      '${widget.duration} min',
                    ].indexed)
                      (value: index, label: label),
                  ],
                  selected: 0,
                  onChange: (index) => widget.onEdit(),
                ),
                const SizedBox(height: 3),
                InkWell(
                  onTap: () async {
                    final selected = await choose(copy.week, [
                      for (int number = 1; number <= 4; number++)
                        '${copy.week} $number',
                    ]);
                    if (mounted && selected != null) {
                      setState(() => week = selected + 1);
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 54),
                    child: Row(
                      children: [
                        Expanded(
                          child: GymLabelWidget(
                            '${copy.week} $week',
                            21,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const BaseIconWidget(BaseIconData.following, size: 30),
                      ],
                    ),
                  ),
                ),
                GymPlanPhotoWidget(
                  image: photos.bench,
                  title: setup.workouts[day],
                  detail: copy.planCount(routines[day].length, totalSets),
                  onTap: () => openDay(day),
                ),
                const SizedBox(height: 12),
                GymStartWidget(label: copy.start, onStart: () => openDay(day)),
                const SizedBox(height: 10),
                for (final (index, slot) in widget.slots.indexed) ...[
                  GymPlanRowWidget(
                    schedule: true,
                    leading: GymIconWidget(
                      const [
                        Icons.fitness_center,
                        Icons.bolt,
                        Icons.monitor_heart,
                      ][index],
                      size: 32,
                    ),
                    title:
                        "${setup.days[slot.day].split('-').first} · ${setup.workouts[index]}",
                    detail: index == 2 && !widget.cardio
                        ? setup.options[0][1]
                        : setup.details[index],
                    value: '${widget.duration} min',
                    onTap: () => openDay(index),
                  ),
                  const Divider(height: 1, indent: 44),
                ],
                const SizedBox(height: 16),
                GymFatigueLinkWidget(onTap: () => go(const GymFatigue())),
                const SizedBox(height: 20),
              ] else if (programs) ...[
                if (searching)
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(labelText: copy.programs),
                    onChanged: (value) =>
                        setState(() => query = value.trim().toLowerCase()),
                  ),
                TrainingSegmentsWidget(
                  labels: copy.filters,
                  index: programFilter,
                  onSelect: (value) => setState(() => programFilter = value),
                ),
                const SizedBox(height: 14),
                for (final (index, photo) in [
                  photos.deadlift,
                  photos.home,
                  photos.running,
                ].indexed)
                  if ((programFilter == 0 ||
                          programFilter == (index == 2 ? 2 : 1)) &&
                      copy.titles[index].toLowerCase().contains(query))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: WorkoutPictureWidget(
                        image: photo,
                        height: 156,
                        title: copy.titles[index],
                        detail: copy.hints[index],
                        onTap: () =>
                            showDetails(copy.titles[index], copy.hints[index]),
                      ),
                    ),
              ] else if (stage is GymDay) ...[
                GymPlanPhotoWidget(
                  image: photos.squat,
                  title: setup.workouts[day],
                  detail:
                      '${copy.week} $week · ${copy.workout} ${String.fromCharCode(65 + day)}',
                ),
                if (widget.preferences.confirmedEquipment != null) ...[
                  const SizedBox(height: 12),
                  GymLabelWidget(
                    setup.sampleEquipment(
                      routines[day].map((id) => copy.tools[id]),
                    ),
                    14,
                    weight: FontWeight.w500,
                    color: GymAppearance.of(context).muted,
                  ),
                ],
                const SizedBox(height: 21),
                Row(
                  children: [
                    Expanded(
                      child: GymLabelWidget(
                        copy.tabs[2],
                        21,
                        weight: FontWeight.w800,
                      ),
                    ),
                    GymLabelWidget(
                      copy.setCount(totalSets),
                      14,
                      color: GymAppearance.of(context).muted,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final item in routines[day]) ...[
                  GymPlanRowWidget(
                    height: 79,
                    leading: WorkoutPictureWidget(
                      image: photos.exercise(item),
                      height: 58,
                      thumbnail: true,
                      radius: 11,
                    ),
                    title: copy.exercises[item],
                    detail: exerciseDetails(item),
                    value: uniformLoad(item),
                    onTap: () => openExercise(item),
                  ),
                  const Divider(height: 1, indent: 78),
                ],
                GymPlanRowWidget(
                  height: 66,
                  leading: const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xffb3a0ff),
                    child: BaseIconWidget(
                      BaseIconData.clock,
                      color: Color(0xff25104d),
                    ),
                  ),
                  title: copy.rest,
                  value: '$restSeconds s',
                  onTap: restPicker,
                ),
                const Divider(height: 1, indent: 52),
                GymPlanRowWidget(
                  height: 62,
                  leading: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final icon in const [
                        BaseIconData.next,
                        BaseIconData.back,
                      ])
                        SizedBox(
                          width: 38,
                          height: 11,
                          child: OverflowBox(
                            maxHeight: 32,
                            child: BaseIconWidget(
                              icon,
                              size: 32,
                              color: GymAppearance.of(context).accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: copy.swap,
                  onTap: swap,
                ),
                if (log.entries.any(
                  (entry) => entry.day == day && entry.sets.any((s) => s.done),
                ))
                  TextButton(
                    onPressed: () => go(const GymWorkoutSummary()),
                    child: Text(ReportCopy.of(context).review),
                  ),
              ] else if (catalog)
                GymCatalogWidget(photos: photos, onSelect: openExercise)
              else if (stage is GymExercise)
                GymSetsWidget(
                  exercise: exercise,
                  photo: photos.exercise(exercise),
                  sets: sets,
                  onChange: (value) => setState(() => sets = value),
                  rest: restSeconds,
                  onRest: restPicker,
                )
              else
                GymTimerWidget(
                  alignCountdown: true,
                  key: ValueKey(restSeconds),
                  seconds: restSeconds,
                  initial: history.isEmpty && restSeconds == 90
                      ? 60
                      : restSeconds,
                  photo: photos.exercise(exercise),
                  exercise: exercise,
                  sets: sets,
                  onResume: () {
                    if (this.stage == stage) finish();
                  },
                ),
            ],
          ),
          footer: tabbed
              ? null
              : stage is GymDay
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: GymStartWidget(
                    label: copy.begin,
                    onStart: () {
                      if (this.stage == stage) finish();
                    },
                  ),
                )
              : BaseStepActionsWidget(
                  fixed: true,
                  primary: stage is GymRest
                      ? copy.resume
                      : sets.every((item) => item.done)
                      ? ReportCopy.of(context).review
                      : copy.complete,
                  style: actionStyle,
                  onPressed: () {
                    if (this.stage == stage) finish();
                  },
                ),
        );
      },
    );
  }
}
