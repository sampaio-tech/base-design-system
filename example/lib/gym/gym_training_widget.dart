import 'workout_log.dart';
import 'gym_report_widget.dart';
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
  List<List<int>> routines = const [
    [2, 4, 5],
    [0, 3, 1],
    [0, 2, 4],
  ];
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
    final selected = await choose(report.settings[index], options);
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

  Future<int?> choose(String title, List<String> labels) =>
      showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                JourneyTextWidget(title, 22, 30, bold: true),
                for (final (index, label) in labels.indexed)
                  ListTile(
                    title: Text(label),
                    onTap: () => Navigator.pop(context, index),
                  ),
              ],
            ),
          ),
        ),
      );
  Future<void> restPicker() async {
    const values = [30, 45, 60, 90, 120, 180];
    final index = await choose(TrainingCopy.of(context).rest, [
      for (final seconds in values) '$seconds s',
    ]);
    if (mounted && index != null) setState(() => restSeconds = values[index]);
  }

  void openExercise(int value) {
    if (replacing case final slot?) {
      setState(() {
        final routine = [...routines[day]]..[slot] = value;
        routines = List.unmodifiable(
          [...routines]..[day] = List<int>.unmodifiable(routine),
        );
      });
      back();
      return;
    }
    exercise = value;
    current = log.read(day, value);
    elapsed.start();
    go(const GymExercise());
  }

  String exerciseDetails(int item) {
    final items = log.read(day, item);
    if (items.every(
      (value) =>
          value.weight == items.first.weight &&
          value.repetitions == items.first.repetitions,
    )) {
      return '${items.length} × ${items.first.repetitions} · ${items.first.weight} kg';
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
    switch (index) {
      case 0:
        go(const GymHome());
      case 1:
        go(const GymPrograms());
      case 2:
        go(const GymCatalog());
      case 3:
        go(const GymProgress());
      case 4:
        go(const GymAccount());
    }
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
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, result) {
          if (!popped) back();
        },
        child: currentStage is GymSubscription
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
              ),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) back();
      },
      child: Scaffold(
        backgroundColor: theme.colors.backgroundPrimary,
        bottomNavigationBar: tabbed
            ? TrainingTabsWidget(
                index: home
                    ? 0
                    : programs
                    ? 1
                    : 2,
                onSelect: selectTab,
              )
            : null,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.paddingOf(context).top.clamp(47, double.infinity),
            20,
            tabbed
                ? 0
                : MediaQuery.paddingOf(
                    context,
                  ).bottom.clamp(32, double.infinity),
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
                        if (!home && !programs) BackButton(onPressed: back),
                        Expanded(
                          child: JourneyTextWidget(
                            title,
                            home || programs ? 26 : 20,
                            32,
                            bold: true,
                            center: !home && !programs,
                            tracking: -.85,
                          ),
                        ),
                        IconButton(
                          tooltip: home
                              ? setup.edit
                              : programs
                              ? copy.programs
                              : catalog
                              ? copy.add
                              : stage is GymDay
                              ? copy.swap
                              : stage is GymExercise
                              ? copy.favorite
                              : copy.rest,
                          alignment: AlignmentDirectional.centerEnd,
                          padding: EdgeInsets.zero,
                          icon: Icon(switch (stage) {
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
                                widget.onEdit();
                              case GymPrograms():
                                setState(() {
                                  searching = !searching;
                                  query = '';
                                });
                              case GymCatalog():
                                choose(copy.tabs[2], copy.exercises).then((
                                  index,
                                ) {
                                  if (mounted && index != null) {
                                    openExercise(index);
                                  }
                                });
                              case GymDay():
                                swap();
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
                    SizedBox(
                      height: catalog
                          ? 13
                          : home || programs
                          ? 17
                          : 15,
                    ),
                    if (home) ...[
                      TrainingSegmentsWidget(
                        labels: [
                          widget.preferences.goal == 0
                              ? copy.mass
                              : setup.options[0][widget.preferences.goal],
                          copy.days,
                          '${widget.duration} min',
                        ],
                        index: 0,
                        onSelect: (index) => widget.onEdit(),
                      ),
                      const SizedBox(height: 14),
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
                                child: JourneyTextWidget(
                                  '${copy.week} $week',
                                  22,
                                  28,
                                  bold: true,
                                  tracking: -.7,
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      WorkoutPictureWidget(
                        image: photos.bench,
                        height: 188,
                        title: '${copy.today} · ${setup.workouts[day]}',
                        detail: copy.count,
                        onTap: () => openDay(day),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colors.contentPrimary,
                          foregroundColor: theme.colors.contentInverse,
                          minimumSize: const Size(0, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: actionStyle,
                        ),
                        onPressed: () => openDay(day),
                        child: Text(copy.start),
                      ),
                      for (final (index, slot) in widget.slots.indexed) ...[
                        if (index != 0) const Divider(height: 1),
                        GymLineWidget(
                          icon: const [
                            Icons.fitness_center,
                            Icons.bolt,
                            Icons.monitor_heart,
                          ][index],
                          title:
                              "${setup.days[slot.day].split('-').first} · ${setup.workouts[index]}",
                          detail: index == 2 && !widget.cardio
                              ? setup.options[0][1]
                              : setup.details[index],
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              JourneyTextWidget(
                                '${widget.duration} min',
                                16,
                                22,
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right, size: 20),
                            ],
                          ),
                          onTap: () => openDay(index),
                        ),
                      ],
                      const Divider(height: 1),
                      GymLineWidget(
                        icon: Icons.monitor_heart,
                        title: copy.fatigue,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => go(const GymFatigue()),
                      ),
                    ] else if (programs) ...[
                      if (searching)
                        TextField(
                          autofocus: true,
                          decoration: InputDecoration(labelText: copy.programs),
                          onChanged: (value) => setState(
                            () => query = value.trim().toLowerCase(),
                          ),
                        ),
                      TrainingSegmentsWidget(
                        labels: copy.filters,
                        index: programFilter,
                        onSelect: (value) =>
                            setState(() => programFilter = value),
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
                              onTap: () => showDetails(
                                copy.titles[index],
                                copy.hints[index],
                              ),
                            ),
                          ),
                    ] else if (stage is GymDay) ...[
                      WorkoutPictureWidget(
                        image: photos.squat,
                        height: 174,
                        title: setup.workouts[day],
                        detail:
                            '${copy.week} $week · ${copy.workout} ${String.fromCharCode(65 + day)}',
                      ),
                      const SizedBox(height: 12),
                      for (final item in routines[day]) ...[
                        WorkoutRowWidget(
                          image: photos.exercise(item),
                          title: copy.exercises[item],
                          detail: exerciseDetails(item),
                          onTap: () => openExercise(item),
                        ),
                        const Divider(height: 1),
                      ],
                      GymLineWidget(
                        icon: Icons.schedule,
                        title: copy.rest,
                        trailing: Text('$restSeconds s  ›'),
                        onTap: restPicker,
                      ),
                      const Divider(height: 1),
                      GymLineWidget(
                        icon: Icons.description,
                        title: copy.swap,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: swap,
                      ),
                      if (log.entries.any(
                        (entry) =>
                            entry.day == day && entry.sets.any((s) => s.done),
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
                        key: ValueKey(restSeconds),
                        seconds: restSeconds,
                        initial: history.isEmpty && restSeconds == 90
                            ? 60
                            : restSeconds,
                        photo: photos.exercise(exercise),
                        exercise: exercise,
                        sets: sets,
                        onResume: finish,
                      ),
                  ],
                ),
              ),
              if (!tabbed)
                BaseStepActionsWidget(
                  primary: stage is GymRest
                      ? copy.resume
                      : stage is GymDay
                      ? copy.begin
                      : sets.every((item) => item.done)
                      ? ReportCopy.of(context).review
                      : copy.complete,
                  style: actionStyle,
                  onPressed: finish,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
