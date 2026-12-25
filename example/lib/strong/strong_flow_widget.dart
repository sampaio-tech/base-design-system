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
import 'strong_ledger_widget.dart';
import 'strong_interval_widget.dart';
import 'strong_session_widget.dart';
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
    this.completionClock,
  });
  final StrongStage initial;
  final VoidCallback onExit;
  final StrongPhotos? photos;
  final DateTime Function()? completionClock;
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
  late StrongExample example;
  StrongResult? review;
  bool preview = false;
  List<StrongCompletion> saved = const [];
  late Movement move = stage is StrongExercise ? Movement.curl : Movement.bench;
  Set<Movement> favorites = const {};
  StrengthTarget target = const StrengthTarget();
  StrengthTarget? warmup;
  StrengthTarget standaloneEstimate = const StrengthTarget();
  ({StrongMaximum page, StrengthTarget target})? previewEdit;
  bool editingEstimate = false;
  Subscription plan = const Annual();
  bool showingPlanNotice = false;
  bool showingAccountNotice = false;
  int navigationGeneration = 0;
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
    example = StrongExample(
      MemberWorkout.start(routine, 'kg', completed: 9),
      const Duration(minutes: 42),
    );
    workout = MemberWorkout.start(routine, 'kg', completed: 5);
    if (stage is StrongWorkout || stage is StrongRest) {
      active = true;
      preview = true;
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
      final previous = stack.indexOf(next);
      if (previous >= 0) {
        stack = List.unmodifiable(stack.take(previous));
      } else if (!replace && stage != next) {
        stack = List.unmodifiable([...stack, stage]);
      }
      stage = next;
      navigationGeneration++;
      resumeIfReturning();
    });
  }

  void back() {
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      if (stage is StrongMaximum) previewEdit = null;
      stage = stack.last;
      navigationGeneration++;
      stack = List.unmodifiable(stack.take(stack.length - 1));
      resumeIfReturning();
    });
  }

  void resumeIfReturning() {
    if (review != null && stage is StrongWorkout) {
      review = null;
      clock.start();
    }
  }

  void resetTo(StrongStage next) {
    stack = const [];
    go(next, replace: true);
  }

  Future<bool?> explain(String heading, {String? message}) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(heading),
      scrollable:
          stage is StrongAccount ||
          stage is StrongHistory ||
          stage is StrongFinish,
      content: Text(message ?? copy.demo),
      actions: [
        TextButton(
          onPressed: () {
            if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
              Navigator.pop(context, true);
            }
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );

  bool currentAccount(int generation) =>
      mounted && stage is StrongAccount && generation == navigationGeneration;

  Future<void> connect(String label, int generation) async {
    if (!currentAccount(generation) || showingAccountNotice) return;
    showingAccountNotice = true;
    try {
      final confirmed = await explain(label);
      if (confirmed == true && currentAccount(generation)) {
        go(const StrongHealth());
      }
    } finally {
      showingAccountNotice = false;
    }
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
    preview = false;
    review = null;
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
    if (workout.completed.length > previous && stage is StrongWorkout) {
      restIndex = workout.entries.indexWhere(
        (entry) => entry.sets.any((set) => !set.done),
      );
      if (restIndex >= 0) go(const StrongRest());
    }
  }

  void finish() {
    if (stage is! StrongWorkout || !active || workout.completed.isEmpty) return;
    clock.stop();
    review = preview
        ? StrongExample(workout, elapsed())
        : StrongCompletion(
            workout,
            elapsed(),
            (widget.completionClock ?? DateTime.now)(),
          );
    go(const StrongFinish());
  }

  void save(StrongResult snapshot) {
    if (stage is! StrongFinish || !identical(snapshot, review ?? example)) {
      return;
    }
    if (snapshot is! StrongCompletion) {
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        explain(copy.examples, message: copy.sampleOnly);
      }
      return;
    }
    saved = List.unmodifiable([snapshot, ...saved]);
    review = null;
    active = false;
    warmup = null;
    resetTo(const StrongHistory());
  }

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

  StrengthTarget estimateFor(StrongMaximum page) {
    final source = page.source;
    if (source == null) return standaloneEstimate;
    final edit = previewEdit;
    return edit != null && identical(edit.page, page)
        ? edit.target
        : source.target;
  }

  Future<void> editEstimate(
    StrongMaximum page,
    int generation, {
    bool reps = false,
  }) async {
    bool current() =>
        mounted && stage == page && navigationGeneration == generation;
    if (!current() || editingEstimate) return;
    editingEstimate = true;
    try {
      final initial = estimateFor(page);
      final value = await edit(
        reps ? copy.reps : copy.weight,
        reps ? initial.repetitions : initial.weight,
      );
      if (!current() || value == null) return;
      final next = reps
          ? initial.change(repetitions: value)
          : initial.change(weight: value);
      setState(() {
        if (page.source == null) {
          standaloneEstimate = next;
        } else {
          previewEdit = (page: page, target: next);
        }
      });
    } finally {
      editingEstimate = false;
    }
  }

  Future<void> editBarLoad() async {
    final value = await edit(copy.weight, target.weight);
    if (!mounted || value == null) return;
    if (value < 20 || value > 300 || value.isOdd) {
      await explain(copy.weight, message: copy.adjust);
      return;
    }
    setState(() => target = target.change(weight: value));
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
    final next = await BaseAdaptiveSheetWidget.show<StrongStage>(
      context,
      preferredHeight: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: JourneyTextWidget(copy.tools, 22, 30, bold: true),
          ),
          for (final item in const [
            StrongWarmup(),
            StrongPlates(),
            StrongMaximum(),
            StrongBenefits(),
          ])
            ListTile(
              title: Text(title(item)),
              onTap: () => Navigator.of(context, rootNavigator: true).pop(item),
              trailing: const Icon(Icons.chevron_right),
            ),
        ],
      ),
    );
    if (next != null && mounted) go(next);
  }

  Future<void> showPlanNotice(
    BuildContext origin,
    StrongStage source,
    int generation,
    String label,
  ) async {
    if (!mounted ||
        !origin.mounted ||
        showingPlanNotice ||
        source != stage ||
        generation != navigationGeneration) {
      return;
    }
    final journey = JourneyCopy.of(context);
    final message = label == journey.restore
        ? journey.restoreDemo
        : label == journey.terms
        ? journey.termsDemo
        : label == journey.privacy
        ? journey.privacyDemo
        : copy.planDemo;
    final focus = FocusManager.instance.primaryFocus;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    showingPlanNotice = true;
    try {
      await BaseAdaptiveSheetWidget.show<void>(
        origin,
        preferredHeight: 246,
        child: StrongPlanNoticeWidget(title: label, message: message),
      );
    } finally {
      showingPlanNotice = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !origin.mounted ||
              showingPlanNotice ||
              source != stage ||
              generation != navigationGeneration ||
              ModalRoute.of(origin)?.isCurrent != true) {
            return;
          }
          if (focus?.context != null && focus!.canRequestFocus) {
            focus.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
    }
  }

  void changePlan() {
    if (stage is! StrongReview) return;
    if (stack.lastOrNull is StrongComparison ||
        stack.lastOrNull is StrongBenefits) {
      back();
    } else {
      go(const StrongBenefits(), replace: true);
    }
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
  Widget build(BuildContext context) => BaseFlowWidget<StrongStage>(
    steps: List.unmodifiable([...stack, stage]),
    onBack: back,
    builder: (context, current) {
      final theme = BaseThemeWidget.of(context),
          member = MemberCopy.of(context),
          access = HevyCopy.of(context);
      final catalog = ExerciseCatalog(widget.photos);
      final snapshot = review ?? example;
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
      final sessionPage =
          current is StrongWorkout ||
          current is StrongRest ||
          current is StrongFinish;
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
      final journey = JourneyCopy.of(context);
      final generation = navigationGeneration;
      bool currentPlan() =>
          mounted &&
          context.mounted &&
          !showingPlanNotice &&
          stage == current &&
          generation == navigationGeneration;
      const planStyle = TextStyle(
        fontFamily: 'RecipeAction',
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -.15,
      );
      final secondary = current is StrongWelcome || current is StrongHealth;
      final gap = switch (current) {
        StrongWorkout() => 12.0,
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

      if (current is StrongBenefits || current is StrongComparison) {
        return GymSubscriptionWidget(
          fixedBars: true,
          stage: current is StrongBenefits
              ? const GymPremium()
              : const GymCompare(),
          photo: null,
          plan: plan,
          onSelect: (value) {
            if (!currentPlan()) return;
            setState(() => plan = value);
          },
          onOpen: (value) {
            if (!currentPlan()) return;
            go(
              value is GymCompare
                  ? const StrongComparison()
                  : const StrongBenefits(),
            );
          },
          onClose: () {
            if (currentPlan()) closePremium();
          },
          onBack: () {
            if (currentPlan()) back();
          },
          onExplain: (label) =>
              showPlanNotice(context, current, generation, label),
          onSubscribe: () {
            if (currentPlan()) go(const StrongReview());
          },
          preview: (
            notice: journey.sampleTrialDisclaimer,
            action: copy.previewPlan(annual),
            backLabel: 'Strong Pro',
          ),
          style: planStyle,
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
        );
      }
      final scaffold = BaseScaffoldWidget(
        minimum: EdgeInsets.fromLTRB(
          20,
          47,
          20,
          tab != null
              ? 0
              : secondary
              ? 15
              : current is StrongReview
              ? 12
              : 32,
        ),
        bottomNavigationBar: tab == null
            ? null
            : TrainingTabsWidget(
                balanceLabels: true,
                index: tab,
                horizontalWeights: true,
                titles: copy.tabLabels(
                  MediaQuery.sizeOf(context).width /
                      MediaQuery.textScalerOf(context).scale(1),
                ),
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
        header: BaseActionBarWidget(
          children: [
            if (current is StrongReview)
              const SizedBox(
                width: 48,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GymIconWidget(Icons.star, size: 30),
                ),
              )
            else if (sessionPage)
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                alignment: AlignmentDirectional.centerStart,
                padding: EdgeInsets.zero,
                onPressed: back,
                icon: const BaseIconWidget(BaseIconData.back, size: 32),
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
              StrongAccount() || StrongHealth() => TextButton(
                onPressed: current is StrongHealth
                    ? leaveHealth
                    : () {
                        if (currentAccount(generation) &&
                            !showingAccountNotice) {
                          leaveHealth();
                        }
                      },
                child: JourneyTextWidget(access.skip, 15, 21, muted: true),
              ),
              StrongTrain() || StrongProfile() => IconButton(
                tooltip: copy.tools,
                onPressed: tools,
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                icon: const GymAdjustmentsWidget(),
              ),
              StrongPicker() => JourneyTextWidget(
                '${selection.length} ${copy.items}',
                15,
                21,
                muted: true,
              ),
              StrongRoutine() => IconButton(
                tooltip: member.edit,
                onPressed: () => picker(editing: true),
                icon: const Icon(Icons.edit_outlined),
              ),
              StrongWorkout() => TextButton(
                onPressed: workout.completed.isEmpty ? null : finish,
                style: TextButton.styleFrom(
                  foregroundColor: SessionPalette.of(context).action,
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  title(const StrongFinish()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StrongRest() => IconButton(
                tooltip: copy.interval,
                onPressed: interval,
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                icon: const GymAdjustmentsWidget(),
              ),
              StrongWarmup() || StrongPlates() => IconButton(
                tooltip: member.edit,
                onPressed: editBarLoad,
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                icon: const GymAdjustmentsWidget(),
              ),
              StrongLibrary() => IconButton(
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                color: theme.colors.contentPrimary,
                tooltip: member.add,
                onPressed: () => picker(append: active),
                icon: const Icon(Icons.add),
              ),
              StrongExercise() || StrongChart() => IconButton(
                tooltip: member.favorite,
                isSelected: favorites.contains(move),
                onPressed: () => setState(
                  () => favorites = Set.unmodifiable(
                    favorites.contains(move)
                        ? ({...favorites}..remove(move))
                        : {...favorites, move},
                  ),
                ),
                icon: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : BaseMotion.short.duration,
                  child: Icon(
                    favorites.contains(move) ? Icons.star : Icons.star_border,
                    key: ValueKey(favorites.contains(move)),
                  ),
                ),
              ),
              StrongFinish() => IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: back,
                icon: const BaseIconWidget(BaseIconData.delete, size: 30),
              ),
              StrongReview() => CloseButton(
                onPressed: () {
                  if (currentPlan()) closePremium();
                },
              ),
              StrongHistory() => IconButton(
                tooltip: member.calendar,
                onPressed: () => explain(
                  member.calendar,
                  message: [
                    if (saved.isEmpty) copy.noWorkouts else copy.localHistory,
                    for (final item in saved)
                      '${copy.completedAt(item.finishedAt)}\n${item.workout.name} · ${grouped(item.volume, member)} kg',
                    '${copy.examples} · ${copy.june}',
                    ...copy.dates,
                  ].join('\n'),
                ),
                icon: const Icon(Icons.calendar_today),
              ),
              _ => const SizedBox.square(dimension: 48),
            },
          ],
        ),

        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: gap),
            switch (current) {
              StrongWelcome() ||
              StrongAccount() ||
              StrongHealth() => StrongAccessWidget(
                stage: current,
                photos: widget.photos,
                session: session,
                onChange: (value) => setState(() => session = value),
                connect: (label) => connect(label, generation),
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
                onSelect: current is StrongPicker ? toggle : details,
              ),
              StrongRoutine() => StrongRoutineWidget(
                routine: routine,
                catalog: catalog,
                seconds: seconds,
                configure: interval,
                onSelect: details,
              ),
              StrongWorkout() => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (warmup case final warm?)
                    ExpansionTile(
                      title: Text(title(const StrongWarmup())),
                      children: [
                        for (final (i, ratio) in [50, 75, 90].indexed)
                          ListTile(
                            title: Text('${copy.set} ${i + 1}'),
                            trailing: Text(
                              '${(warm.weight * ratio / 100).round()} kg × ${[warm.repetitions, 5, 3][i]}',
                            ),
                          ),
                      ],
                    ),
                  StrongLedgerWidget(
                    workout: workout,
                    elapsed: elapsed,
                    onChange: update,
                  ),
                ],
              ),
              StrongRest() => StrongIntervalWidget(
                key: ValueKey(seconds),
                entry: rest!,
                image: catalog.image(rest.move),
                duration: seconds,
                initial:
                    widget.initial is StrongRest &&
                        stack.isEmpty &&
                        seconds == 90
                    ? 60
                    : seconds,
                onResume: resume,
              ),
              StrongWarmup() || StrongMaximum() => StrongToolsWidget(
                stage: current,
                target: current is StrongMaximum
                    ? estimateFor(current)
                    : target,
                catalog: catalog,
                editWeight: current is StrongMaximum
                    ? () => editEstimate(current, generation)
                    : editBarLoad,
                editRepetitions: () {
                  if (current is StrongMaximum) {
                    editEstimate(current, generation, reps: true);
                  }
                },
                open: () {
                  if (stage != current || generation != navigationGeneration) {
                    return;
                  }
                  if (current is StrongMaximum && current.source != null) {
                    back();
                  } else {
                    details(Movement.bench);
                  }
                },
              ),
              StrongPlates() => StrongPlatesWidget(
                target: target,
                edit: editBarLoad,
              ),
              StrongExercise() || StrongChart() => StrongDetailsWidget(
                move: move,
                catalog: catalog,
                segment: segment,
                onSelect: (value) => setState(() => segment = value),
                completed: current is StrongExercise ? current.completed : null,
                estimate: (input) {
                  if (stage != current ||
                      generation != navigationGeneration ||
                      segment != 2 ||
                      !input.canEstimate) {
                    return;
                  }
                  go(StrongMaximum(source: (exercise: move, target: input)));
                },
              ),
              StrongFinish() || StrongHistory() => StrongReportWidget(
                result: current is StrongHistory ? example : snapshot,
                saved: current is StrongHistory ? saved : const [],
                showSummary: (name, summary) => explain(name, message: summary),
                history: current is StrongHistory,
                catalog: catalog,
                select: (entry) {
                  if (current != stage || generation != navigationGeneration) {
                    return;
                  }
                  if (current is StrongFinish &&
                      !identical(snapshot, example)) {
                    move = entry.move;
                    segment = 0;
                    go(StrongExercise(completed: entry));
                  } else {
                    details(entry.move);
                  }
                },
                sample:
                    current is StrongHistory || identical(snapshot, example),
              ),
              StrongProfile() => StrongProfileWidget(
                count: saved.length,
                history: () => go(const StrongHistory()),
                chart: () => details(Movement.bench, chart: true),
                measures: premium,
              ),
              StrongReview() => MembershipWidget(
                stage: const HevyConfirm(),
                plan: annual
                    ? const AnnualMembership()
                    : const MonthlyMembership(),
                onSelect: (_) {},
                change: () {
                  if (currentPlan()) changePlan();
                },
                sampleTotal: copy.sampleTotal,
                reviewCopy: (
                  member.review[annual ? 1 : 0],
                  member.renew,
                  copy.renewalExample(annual),
                  copy.cancellationExample,
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ],
        ),

        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (current is StrongWelcome)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.start,
                style: style,
                onPressed: () => go(const StrongAccount()),
                secondary: copy.existing,
                onSecondary: () => go(const StrongAccount()),
              ),
            if (current is StrongHealth)
              BaseStepActionsWidget(
                fixed: true,
                primary: access.connect,
                style: style,
                onPressed: session.workouts || session.pulse || session.weight
                    ? () => go(const StrongTrain())
                    : null,
                secondary: member.later,
                onSecondary: leaveHealth,
              ),
            if (current is StrongPicker)
              BaseStepActionsWidget(
                fixed: true,
                primary:
                    '${title(current)} ${selection.length} ${member.exercises.toLowerCase()}',
                style: style,
                onPressed: selection.isEmpty ? null : applySelection,
              ),
            if (current is StrongRoutine)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.begin,
                style: style,
                onPressed: () => start(routine),
              ),
            if (current is StrongWorkout)
              StrongSessionActionWidget(
                stage: current,
                label: member.add,
                onPressed: () => picker(append: true),
              ),
            if (current is StrongRest)
              StrongSessionActionWidget(
                stage: current,
                label: member.skip,
                onPressed: resume,
              ),
            if (current is StrongWarmup || current is StrongPlates)
              BaseStepActionsWidget(
                fixed: true,
                primary: current is StrongWarmup
                    ? copy.warm
                    : '${copy.use} ${target.weight} kg',
                style: style,
                onPressed: applyTool,
              ),
            if (current is StrongMaximum)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.change,
                style: style,
                onPressed: () => editEstimate(current, generation),
              ),
            if (current is StrongExercise || current is StrongChart)
              BaseStepActionsWidget(
                fixed: true,
                primary: segment == 0 ? copy.add : copy.history,
                style: style,
                onPressed: segment == 0
                    ? addMove
                    : () => go(const StrongHistory()),
              ),
            if (current is StrongFinish)
              StrongSessionActionWidget(
                stage: current,
                label: copy.save,
                onPressed: () => save(snapshot),
              ),
            if (current is StrongReview)
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 14),
                  JourneyTextWidget(
                    journey.sampleTrialDisclaimer,
                    14,
                    19,
                    muted: true,
                    center: true,
                    tracking: -.4,
                  ),
                  const SizedBox(height: 14),
                  MemberActionWidget(
                    journey.aboutDemo,
                    style: planStyle,
                    onPressed: () => showPlanNotice(
                      context,
                      current,
                      generation,
                      journey.aboutDemo,
                    ),
                  ),
                  GymLegalWidget(
                    short: false,
                    onExplain: (label) =>
                        showPlanNotice(context, current, generation, label),
                  ),
                ],
              ),
          ],
        ),
      );
      if (!tutorial) return scaffold;
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: ExcludeFocus(child: scaffold)),
          StrongTutorialWidget(
            style: style,
            onNext: () => picker(),
            dismiss: back,
          ),
        ],
      );
    },
  );
}

final class StrongPlanNoticeWidget extends StatelessWidget {
  const StrongPlanNoticeWidget({
    super.key,
    required this.title,
    required this.message,
  });

  final String title, message;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: JourneyTextWidget(title, 22, 30, bold: true),
      ),
      const SizedBox(height: 12),
      JourneyTextWidget(message, 16, 23),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(MaterialLocalizations.of(context).okButtonLabel),
      ),
    ],
  );
}
