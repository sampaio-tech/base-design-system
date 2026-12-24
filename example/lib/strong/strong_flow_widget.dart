import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import '../hevy/member_parts_widget.dart';
import 'strong_copy.dart';
import 'strong_stage.dart';
import '../journey/fonts.dart';
import '../journey/copy.dart';
import '../hevy/hevy_stage.dart';
import '../hevy/hevy_copy.dart';
import '../hevy/community_widget.dart';
import '../hevy/membership_widget.dart';
import '../gym/gym_stage.dart';
import '../gym/gym_subscription_widget.dart';
import '../gym/training_sets_widget.dart';
import '../gym/workout_log.dart';
import 'strong_entry_widget.dart';
import 'strong_tools_widget.dart';
import 'strong_reports_widget.dart';

final class StrongGroupWidget extends StatelessWidget {
  const StrongGroupWidget({super.key, required this.onOpen});
  final ValueChanged<StrongStage> onOpen;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BaseSectionHeaderWidget(title: 'Strong'),
        Text(copy.demo, style: Theme.of(context).textTheme.bodySmall),
        for (final stage in const [
          StrongWelcome(),
          StrongTrain(),
          StrongWarmup(),
          StrongLibrary(),
          StrongHistory(),
          StrongBenefits(),
        ])
          FilledButton.tonal(
            key: ValueKey(stage),
            onPressed: () => onOpen(stage),
            child: Text(copy.entries[stage.position]),
          ),
        ExpansionTile(
          key: const PageStorageKey('strong'),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (index, stage) in StrongStage.order.indexed)
              ListTile(
                key: ValueKey('strong/screen/$index'),
                leading: Text('${index + 1}'),
                title: Text(copy.entries[index]),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class StrongFlowWidget extends StatefulWidget {
  const StrongFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
    this.photos,
  });
  final StrongStage initial;
  final VoidCallback onExit;
  final StrongPhotos? photos;
  @override
  State<StrongFlowWidget> createState() => _StrongFlowWidgetState();
}

final class _StrongFlowWidgetState extends State<StrongFlowWidget> {
  late StrongStage stage = widget.initial;
  List<StrongStage> stack = const [];
  TrainingIntroduction session = const TrainingIntroduction();
  List<Movement> selection = Movement.upper;
  late Routine routine;
  late MemberWorkout workout;
  late StrongResult example;
  List<StrongResult> saved = const [];
  late Movement move = stage is StrongExercise ? Movement.curl : Movement.bench;
  Set<Movement> favorites = const {};
  StrengthTarget target = const StrengthTarget();
  StrengthTarget? warmup;
  Subscription plan = const Annual();
  int seconds = 90, restIndex = 1;
  late int segment = stage is StrongChart ? 2 : 0;
  bool initialized = false, active = false, adding = false;
  Duration offset = Duration.zero;
  final clock = Stopwatch();
  Duration elapsed() => offset + clock.elapsed;
  StrongCopy get copy => StrongCopy.of(context);
  String title(StrongStage item) => copy.entries[item.position];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    routine = Routine(copy.routines.first, Movement.upper);
    example = (
      workout: MemberWorkout.start(routine, 'kg', completed: 9),
      minutes: 42,
      volume: 3240,
    );
    workout = MemberWorkout.start(
      Routine(routine.name, Movement.upper.take(2)),
      'kg',
      completed: 5,
    );
    if (stage is StrongWorkout || stage is StrongRest) {
      active = true;
      offset = const Duration(minutes: 18, seconds: 32);
      clock.start();
    }
  }

  @override
  void dispose() {
    clock.stop();
    super.dispose();
  }

  void go(StrongStage next, {bool replace = false}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (!replace && stage != next) {
        stack = List.unmodifiable([...stack, stage]);
      }
      stage = next;
    });
  }

  void back() {
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      stage = stack.last;
      stack = List.unmodifiable(stack.take(stack.length - 1));
    });
  }

  void resetTo(StrongStage next) {
    stack = const [];
    go(next, replace: true);
  }

  Future<void> explain(String heading, {String? message}) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(heading),
      content: Text(message ?? copy.demo),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  Future<void> connect(String label) async {
    await explain(label);
    if (mounted) go(const StrongHealth());
  }

  void leaveHealth() {
    session = session.change(workouts: false, pulse: false, weight: false);
    go(const StrongTrain());
  }

  void picker({bool editing = false, bool append = false}) {
    adding = append;
    selection = editing
        ? routine.moves
        : append
        ? const []
        : Movement.upper;
    go(const StrongPicker(), replace: stage is StrongTutorial);
  }

  void toggle(Movement item) {
    setState(
      () => selection = List.unmodifiable(
        selection.contains(item)
            ? selection.where((move) => move != item)
            : [...selection, item],
      ),
    );
  }

  void chooseRoutine(Routine value) {
    routine = value;
    go(const StrongRoutine());
  }

  void applySelection() {
    if (adding) {
      for (final item in selection) {
        workout = workout.add(item, 'kg');
      }
      adding = false;
      back();
      return;
    }
    routine = Routine(routine.name, selection);
    if (stack.lastOrNull is StrongRoutine) {
      back();
    } else {
      go(const StrongRoutine());
    }
  }

  void start(Routine value) {
    workout = MemberWorkout.start(value, 'kg');
    offset = Duration.zero;
    clock
      ..reset()
      ..start();
    active = true;
    go(const StrongWorkout());
  }

  void resume() {
    if (stack.lastOrNull is StrongWorkout) {
      back();
    } else {
      go(const StrongWorkout(), replace: true);
    }
  }

  void update(int index, List<WorkSet> sets) {
    final previous = workout.completed.length;
    setState(() => workout = workout.update(index, sets));
    if (workout.completed.length > previous) {
      restIndex = workout.entries.indexWhere(
        (entry) => entry.sets.any((set) => !set.done),
      );
      if (restIndex >= 0) go(const StrongRest());
    }
  }

  void save() {
    saved = List.unmodifiable([active ? result : example, ...saved]);
    clock.stop();
    active = false;
    warmup = null;
    resetTo(const StrongHistory());
  }

  StrongResult get result =>
      (workout: workout, minutes: elapsed().inMinutes, volume: workout.volume);
  void details(Movement item, {bool chart = false}) {
    move = item;
    segment = chart ? 2 : 0;
    go(chart ? const StrongChart() : const StrongExercise());
  }

  void addMove() {
    if (!active) {
      start(Routine(routine.name, [move]));
    } else {
      workout = workout.add(move, 'kg');
      go(const StrongWorkout());
    }
  }

  Future<int?> edit(String label, int value) =>
      BaseAdaptiveSheetWidget.show<int>(
        context,
        preferredHeight: 296,
        child: SetValueWidget(title: label, initial: value, minimum: 1),
      );
  Future<void> interval() async {
    final value = await edit(copy.interval, seconds);
    if (value != null && mounted) {
      setState(() => seconds = value);
    }
  }

  Future<void> change({bool reps = false}) async {
    final value = await edit(
      reps ? copy.reps : copy.weight,
      reps ? target.repetitions : target.weight,
    );
    if (!mounted || value == null) return;
    if (!reps && (value < 20 || value > 300 || value.isOdd)) {
      await explain(copy.weight, message: copy.adjust);
      return;
    }
    setState(
      () => target = reps
          ? target.change(repetitions: value)
          : target.change(weight: value),
    );
  }

  void applyTool() {
    if (stage is StrongWarmup) {
      warmup = target;
    }
    if (!active) {
      start(
        Routine(routine.name, [Movement(0, target.weight, target.repetitions)]),
      );
      return;
    }
    final index = workout.entries.indexWhere((e) => e.move.index == 0);
    if (index < 0) {
      workout = workout.add(
        Movement(0, target.weight, target.repetitions),
        'kg',
      );
    } else if (stage is StrongPlates) {
      workout = workout.update(index, [
        for (final item in workout.entries[index].sets)
          item.done
              ? item
              : (
                  weight: target.weight,
                  repetitions: item.repetitions,
                  done: false,
                ),
      ]);
    }
    go(const StrongWorkout());
  }

  Future<void> tools() async {
    final next = await showDialog<StrongStage>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(copy.tools),
        children: [
          for (final item in const [
            StrongWarmup(),
            StrongPlates(),
            StrongMaximum(),
            StrongBenefits(),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, item),
              child: Text(title(item)),
            ),
        ],
      ),
    );
    if (next != null && mounted) go(next);
  }

  void premium() => go(const StrongBenefits());
  void closePremium() {
    while (stack.isNotEmpty &&
        (stage is StrongBenefits ||
            stage is StrongComparison ||
            stage is StrongReview)) {
      back();
    }
    if (stage is StrongBenefits ||
        stage is StrongComparison ||
        stage is StrongReview) {
      widget.onExit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = stage,
        theme = BaseThemeWidget.of(context),
        member = MemberCopy.of(context),
        access = HevyCopy.of(context),
        padding = MediaQuery.paddingOf(context);
    final catalog = ExerciseCatalog(widget.photos);
    final style = primaryActionStyle(
      context,
      TextStyle(
        fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
        fontFamilyFallback: const ['Inter'],
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: -.15,
      ),
    );
    final tab = switch (current) {
      StrongProfile() => 0,
      StrongHistory() => 1,
      StrongTrain() => 2,
      StrongLibrary() => 3,
      _ => null,
    };
    final tutorial = current is StrongTutorial;
    final large =
        current is StrongWelcome ||
        tutorial ||
        (tab != null && current is! StrongLibrary);
    final heading = switch (current) {
      StrongWelcome() || StrongAccount() => 'Strong',
      StrongTutorial() => member.exercises,
      StrongRoutine() => routine.name,
      StrongExercise() || StrongChart() => copy.names[move.index],
      StrongReview() => 'Strong Pro',
      _ => title(current),
    };
    final rest = current is StrongRest ? workout.entries[restIndex] : null;
    final annual = plan is Annual;
    final secondary = current is StrongWelcome || current is StrongHealth;
    final gap = switch (current) {
      StrongTrain() ||
      StrongWarmup() ||
      StrongMaximum() ||
      StrongPicker() ||
      StrongLibrary() ||
      StrongTutorial() => 13.0,
      StrongWelcome() || StrongRoutine() || StrongExercise() => 15.0,
      StrongHealth() => 17.0,
      StrongProfile() => 8.0,
      StrongHistory() => 22.0,
      _ => 18.0,
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: current is StrongBenefits || current is StrongComparison
          ? GymSubscriptionWidget(
              stage: current is StrongBenefits
                  ? const GymPremium()
                  : const GymCompare(),
              photo: null,
              plan: plan,
              onSelect: (value) => setState(() => plan = value),
              onOpen: (value) => go(
                value is GymCompare
                    ? const StrongComparison()
                    : const StrongBenefits(),
              ),
              onClose: closePremium,
              onBack: back,
              onExplain: explain,
              onSubscribe: () => go(const StrongReview()),
              style: style,
              content: (
                name: 'Strong Pro',
                headline: copy.more,
                features: copy.features,
                icons: const [
                  Icons.fitness_center,
                  Icons.schedule,
                  Icons.description,
                  Icons.bar_chart,
                  Icons.track_changes,
                ],
                center: Icons.description,
                last: Icons.bar_chart,
              ),
            )
          : Scaffold(
              backgroundColor: theme.colors.backgroundPrimary,
              bottomNavigationBar: tab == null
                  ? null
                  : TrainingTabsWidget(
                      index: tab,
                      titles: copy.tabs,
                      symbols: const [
                        Icons.person_outline,
                        Icons.calendar_today,
                        Icons.add,
                        Icons.fitness_center,
                        Icons.bar_chart,
                      ],
                      onSelect: (i) => go(
                        const [
                          StrongProfile(),
                          StrongHistory(),
                          StrongTrain(),
                          StrongLibrary(),
                          StrongBenefits(),
                        ][i],
                      ),
                    ),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    excluding: tutorial,
                    child: ExcludeFocus(
                      excluding: tutorial,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          padding.top.clamp(47, double.infinity),
                          20,
                          tab != null
                              ? 0
                              : padding.bottom.clamp(
                                  secondary
                                      ? 15
                                      : current is StrongReview
                                      ? 12
                                      : 32,
                                  double.infinity,
                                ),
                        ),
                        child: CustomScrollView(
                          key: ValueKey(current),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      if (current is StrongReview)
                                        const SizedBox(
                                          width: 48,
                                          child: Align(
                                            alignment: AlignmentDirectional
                                                .centerStart,
                                            child: GymIconWidget(
                                              Icons.star,
                                              size: 30,
                                            ),
                                          ),
                                        )
                                      else if (!large)
                                        BackButton(onPressed: back),
                                      Expanded(
                                        child: JourneyTextWidget(
                                          heading,
                                          large ? 26 : 20,
                                          32,
                                          bold: true,
                                          center: !large,
                                          tracking: -.8,
                                        ),
                                      ),
                                      switch (current) {
                                        StrongAccount() ||
                                        StrongHealth() => TextButton(
                                          onPressed: leaveHealth,
                                          child: JourneyTextWidget(
                                            access.skip,
                                            15,
                                            21,
                                            muted: true,
                                          ),
                                        ),
                                        StrongTrain() ||
                                        StrongProfile() => IconButton(
                                          tooltip: copy.tools,
                                          onPressed: tools,
                                          icon: const Icon(Icons.tune),
                                        ),
                                        StrongPicker() => JourneyTextWidget(
                                          '${selection.length} ${copy.items}',
                                          15,
                                          21,
                                          muted: true,
                                        ),
                                        StrongRoutine() => IconButton(
                                          tooltip: member.edit,
                                          onPressed: () =>
                                              picker(editing: true),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        StrongWorkout() => TextButton(
                                          onPressed: workout.completed.isEmpty
                                              ? null
                                              : () => go(const StrongFinish()),
                                          child: JourneyTextWidget(
                                            title(const StrongFinish()),
                                            15,
                                            21,
                                            muted: true,
                                          ),
                                        ),
                                        StrongRest() => IconButton(
                                          tooltip: copy.interval,
                                          onPressed: interval,
                                          icon: const Icon(Icons.tune),
                                        ),
                                        StrongWarmup() ||
                                        StrongPlates() => IconButton(
                                          tooltip: member.edit,
                                          onPressed: change,
                                          icon: const Icon(Icons.tune),
                                        ),
                                        StrongLibrary() => IconButton(
                                          tooltip: member.add,
                                          onPressed: () =>
                                              picker(append: active),
                                          icon: const Icon(Icons.add),
                                        ),
                                        StrongExercise() ||
                                        StrongChart() => IconButton(
                                          tooltip: member.favorite,
                                          onPressed: () => setState(
                                            () => favorites = Set.unmodifiable(
                                              favorites.contains(move)
                                                  ? ({...favorites}
                                                      ..remove(move))
                                                  : {...favorites, move},
                                            ),
                                          ),
                                          icon: Icon(
                                            favorites.contains(move)
                                                ? Icons.star
                                                : Icons.star_border,
                                          ),
                                        ),
                                        StrongReview() ||
                                        StrongFinish() => CloseButton(
                                          onPressed: current is StrongReview
                                              ? closePremium
                                              : back,
                                        ),
                                        StrongHistory() => IconButton(
                                          tooltip: member.calendar,
                                          onPressed: () => explain(
                                            member.calendar,
                                            message: [
                                              for (final item in saved)
                                                '${item.workout.name} · ${item.volume} kg',
                                              ...copy.dates,
                                            ].join('\n'),
                                          ),
                                          icon: const Icon(
                                            Icons.calendar_today,
                                          ),
                                        ),
                                        _ => const SizedBox.square(
                                          dimension: 48,
                                        ),
                                      },
                                    ],
                                  ),
                                  SizedBox(height: gap),
                                  switch (current) {
                                    StrongWelcome() ||
                                    StrongAccount() ||
                                    StrongHealth() => StrongAccessWidget(
                                      stage: current,
                                      photos: widget.photos,
                                      session: session,
                                      onChange: (value) =>
                                          setState(() => session = value),
                                      connect: connect,
                                    ),
                                    StrongTrain() => StrongTrainingWidget(
                                      catalog: catalog,
                                      select: chooseRoutine,
                                      create: () => picker(),
                                      start: () => active
                                          ? go(const StrongWorkout())
                                          : go(const StrongTutorial()),
                                      active: active,
                                      style: style,
                                    ),
                                    StrongPicker() ||
                                    StrongTutorial() ||
                                    StrongLibrary() => StrongExerciseListWidget(
                                      stage: current,
                                      catalog: catalog,
                                      selection: selection,
                                      onSelect: current is StrongPicker
                                          ? toggle
                                          : details,
                                    ),
                                    StrongRoutine() => StrongRoutineWidget(
                                      routine: routine,
                                      catalog: catalog,
                                      seconds: seconds,
                                      configure: interval,
                                      onSelect: details,
                                    ),
                                    StrongWorkout() => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (warmup case final warm?)
                                          ExpansionTile(
                                            title: Text(
                                              title(const StrongWarmup()),
                                            ),
                                            children: [
                                              for (final (i, ratio) in [
                                                50,
                                                75,
                                                90,
                                              ].indexed)
                                                ListTile(
                                                  title: Text(
                                                    '${copy.set} ${i + 1}',
                                                  ),
                                                  trailing: Text(
                                                    '${(warm.weight * ratio / 100).round()} kg × ${[warm.repetitions, 5, 3][i]}',
                                                  ),
                                                ),
                                            ],
                                          ),
                                        WorkoutLedgerWidget(
                                          workout: workout,
                                          unit: 'kg',
                                          exerciseNames: copy.names,
                                          elapsed: elapsed,
                                          onChange: update,
                                        ),
                                      ],
                                    ),
                                    StrongRest() => GymTimerWidget(
                                      key: ValueKey(seconds),
                                      seconds: seconds,
                                      initial:
                                          widget.initial is StrongRest &&
                                              stack.isEmpty &&
                                              seconds == 90
                                          ? 60
                                          : seconds,
                                      photo: catalog.image(rest!.move),
                                      exercise: 0,
                                      sets: rest.sets,
                                      onResume: resume,
                                      title: copy.names[rest.move.index],
                                      heading: member.next,
                                      duration:
                                          '${member.outOf} ${timerLabel(seconds)}',
                                      footer: MemberNoteWidget(
                                        member.sound,
                                        icon: Icons.mic,
                                      ),
                                    ),
                                    StrongWarmup() ||
                                    StrongMaximum() => StrongToolsWidget(
                                      stage: current,
                                      target: target,
                                      catalog: catalog,
                                      editWeight: change,
                                      editRepetitions: () => change(reps: true),
                                      open: () => details(Movement.bench),
                                    ),
                                    StrongPlates() => StrongPlatesWidget(
                                      target: target,
                                      edit: change,
                                    ),
                                    StrongExercise() ||
                                    StrongChart() => StrongDetailsWidget(
                                      move: move,
                                      catalog: catalog,
                                      segment: segment,
                                      onSelect: (value) =>
                                          setState(() => segment = value),
                                      estimate: () => go(const StrongMaximum()),
                                    ),
                                    StrongFinish() ||
                                    StrongHistory() => StrongReportWidget(
                                      result: current is StrongHistory
                                          ? saved.firstOrNull ?? example
                                          : active
                                          ? result
                                          : example,
                                      history: current is StrongHistory,
                                      catalog: catalog,
                                      select: details,
                                      sample: current is StrongHistory
                                          ? saved.isEmpty
                                          : !active,
                                    ),
                                    StrongProfile() => StrongProfileWidget(
                                      count: saved.length,
                                      history: () => go(const StrongHistory()),
                                      chart: () =>
                                          details(Movement.bench, chart: true),
                                      measures: premium,
                                    ),
                                    StrongReview() => MembershipWidget(
                                      stage: const HevyConfirm(),
                                      plan: annual
                                          ? const AnnualMembership()
                                          : const MonthlyMembership(),
                                      onSelect: (_) {},
                                      change: premium,
                                    ),
                                    _ => const SizedBox.shrink(),
                                  },
                                ],
                              ),
                            ),
                            if (current is StrongWelcome)
                              BaseStepActionsWidget(
                                primary: copy.start,
                                style: style,
                                onPressed: () => go(const StrongAccount()),
                                secondary: copy.existing,
                                onSecondary: () => go(const StrongAccount()),
                              ),
                            if (current is StrongHealth)
                              BaseStepActionsWidget(
                                primary: access.connect,
                                style: style,
                                onPressed:
                                    session.workouts ||
                                        session.pulse ||
                                        session.weight
                                    ? () => go(const StrongTrain())
                                    : null,
                                secondary: member.later,
                                onSecondary: leaveHealth,
                              ),
                            if (current is StrongPicker)
                              BaseStepActionsWidget(
                                primary:
                                    '${title(current)} ${selection.length} ${member.exercises.toLowerCase()}',
                                style: style,
                                onPressed: selection.isEmpty
                                    ? null
                                    : applySelection,
                              ),
                            if (current is StrongRoutine)
                              BaseStepActionsWidget(
                                primary: copy.begin,
                                style: style,
                                onPressed: () => start(routine),
                              ),
                            if (current is StrongWorkout)
                              BaseStepActionsWidget(
                                primary: member.add,
                                style: style,
                                onPressed: () => picker(append: true),
                              ),
                            if (current is StrongRest)
                              BaseStepActionsWidget(
                                primary: member.skip,
                                style: style,
                                onPressed: resume,
                              ),
                            if (current is StrongWarmup ||
                                current is StrongPlates)
                              BaseStepActionsWidget(
                                primary: current is StrongWarmup
                                    ? copy.warm
                                    : '${copy.use} ${target.weight} kg',
                                style: style,
                                onPressed: applyTool,
                              ),
                            if (current is StrongMaximum)
                              BaseStepActionsWidget(
                                primary: copy.change,
                                style: style,
                                onPressed: change,
                              ),
                            if (current is StrongExercise ||
                                current is StrongChart)
                              BaseStepActionsWidget(
                                primary: segment == 0 ? copy.add : copy.history,
                                style: style,
                                onPressed: segment == 0
                                    ? addMove
                                    : () => go(const StrongHistory()),
                              ),
                            if (current is StrongFinish)
                              BaseStepActionsWidget(
                                primary: copy.save,
                                style: style,
                                onPressed: save,
                              ),
                            if (current is StrongReview)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 14),
                                    JourneyTextWidget(
                                      member.notices[annual ? 1 : 0],
                                      14,
                                      19,
                                      muted: true,
                                      center: true,
                                      tracking: -.4,
                                    ),
                                    const SizedBox(height: 14),
                                    MemberActionWidget(
                                      member.subscribe[annual ? 1 : 0],
                                      style: style,
                                      onPressed: () => explain('Strong Pro'),
                                    ),
                                    GymLegalWidget(
                                      short: false,
                                      onExplain: explain,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (tutorial)
                    StrongTutorialWidget(
                      style: style,
                      onNext: () => picker(),
                      dismiss: back,
                    ),
                ],
              ),
            ),
    );
  }
}
