import 'dart:async';
import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/copy.dart';
import '../journey/fonts.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../gym/gym_subscription_widget.dart';
import '../gym/gym_stage.dart';
import '../hevy/member_activity.dart' hide Routine;
import '../hevy/hevy_stage.dart';
import '../hevy/membership_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../server_life/server_parts_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_parts_widget.dart';
import 'interval_session_widget.dart';
import 'watch_preview_widget.dart';
import 'interval_setup_widget.dart';
import 'interval_history_widget.dart';

final class IntervalGroupWidget extends StatelessWidget {
  const IntervalGroupWidget({
    super.key,
    required this.watch,
    required this.onOpen,
  });
  final bool watch;
  final ValueChanged<IntervalStage> onOpen;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context), group = watch ? 'watch' : 'interval';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseSectionHeaderWidget(
          title: watch ? 'Interval Timer · ${c.preview}' : 'Interval Timer',
        ),
        Text(c.demo, style: Theme.of(context).textTheme.bodySmall),
        for (final stage
            in watch
                ? const <IntervalStage>[
                    WatchRoutines(),
                    WatchControls(),
                    WatchWeek(),
                  ]
                : const <IntervalStage>[
                    TimerWelcome(),
                    TimerHome(),
                    TimerEditor(),
                    TimerWarm(),
                    TimerHistory(),
                    TimerSettings(),
                    TimerBenefits(),
                  ])
          FilledButton.tonal(
            key: ValueKey(stage),
            onPressed: () => onOpen(stage),
            child: Text(c.entries[stage.index]),
          ),
        ExpansionTile(
          key: PageStorageKey(group),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (i, stage)
                in IntervalStage.order.where((s) => s.watch == watch).indexed)
              ListTile(
                key: ValueKey('$group/screen/$i'),
                leading: Text('${i + 1}'),
                title: Text(c.entries[stage.index]),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class IntervalFlowWidget extends StatefulWidget {
  const IntervalFlowWidget({
    super.key,
    required this.initial,
    this.clock,
    required this.onExit,
  });
  final IntervalStage initial;
  final DateTime Function()? clock;
  final VoidCallback onExit;
  @override
  State<IntervalFlowWidget> createState() => _IntervalFlowWidgetState();
}

final class _IntervalFlowWidgetState extends State<IntervalFlowWidget>
    with WidgetsBindingObserver {
  bool foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (!foreground && initialized && stage.running && !run.paused) {
      change(run.seek(run.elapsed, hold: true));
    }
  }

  late IntervalStage stage = widget.initial;
  List<IntervalStage> stack = const [];
  Timer? timer;
  bool initialized = false;
  late List<Routine> routines;
  late Routine routine, draft;
  late IntervalRun run;
  late List<WorkoutLog> history;
  IntervalCopy get copy => IntervalCopy.of(context);
  IntervalPreferences preferences = const IntervalPreferences();
  late IntervalPreferences pendingPreferences = preferences;
  int preferenceVisit = 0;
  int size = 1, content = 0, selection = 0;
  bool advanced = true, editing = false;
  int? editingIndex;
  Phase phase = const Effort();
  int duration = 20;
  IntervalColorSettings savedColors = const IntervalColorSettings();
  late IntervalColorSettings pendingColors = savedColors;
  int colorVisit = 0;
  bool retainSession = false;
  DateTime sampleDate = DateTime(2026, 6, 7);
  DateTime? localDate;
  bool samples = true;
  bool started = false;
  WorkoutLog? pending;
  DateTime get selectedDate => samples ? sampleDate : localDate!;

  void selectDate(DateTime date) {
    setState(() {
      if (samples) {
        sampleDate = date;
      } else {
        localDate = date;
      }
    });
  }

  WorkoutLog? existing;
  bool editingLog = false;
  final detailEditFocus = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );
  Subscription plan = const Annual();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final names = copy.sports;
    routines = [
      Routine(names.first, sport: 0),
      Routine(
        names[1],
        sport: 1,
        rounds: 6,
        work: 20,
        rest: 10,
        warm: 30,
        cool: 30,
      ),
      Routine(
        names[2],
        sport: 2,
        rounds: 7,
        work: 30,
        rest: 20,
        warm: 10,
        cool: 10,
      ),
      Routine(names[3], sport: 3, rounds: 10, work: 40, rest: 18),
      Routine(
        names[4],
        sport: 4,
        rounds: 7,
        work: 45,
        rest: 15,
        warm: 30,
        cool: 30,
      ),
    ];
    routine = routines.first;
    draft = Routine(names.first);
    history = [
      for (final (day, index) in [(7, 3), (5, 0), (4, 2), (2, 1), (1, 0)])
        WorkoutSample(day, routines[index]),
    ];
    final elapsed = switch (stage) {
      WatchWarm() || TimerWarm() => 4,
      WatchRecovery() || TimerRecovery() => 104,
      WatchCool() || TimerCool() => 505,
      WatchDone() || TimerDone() => 520,
      WatchWork() ||
      TimerWork() ||
      WatchPause() ||
      TimerPause() ||
      WatchControls() ||
      WatchEnd() => 88,
      _ => 0,
    };
    run = IntervalRun(
      routine,
      elapsed: elapsed,
      paused:
          stage is WatchPause ||
          stage is TimerPause ||
          stage is WatchControls ||
          stage is WatchEnd,
    );
    schedule();
  }

  @override
  void dispose() {
    timer?.cancel();
    detailEditFocus.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void schedule() {
    timer?.cancel();
    if (!foreground || !stage.running || run.paused || run.finished) return;
    var ticks = 0;
    timer = Timer.periodic(const Duration(seconds: 1), (clock) {
      final elapsed = clock.tick - ticks;
      ticks = clock.tick;
      final value = run.advance(
        elapsed,
        pauseOnRest: preferences.switches.contains(3),
      );
      if (value.finished || value.paused) {
        change(value);
      } else {
        setState(() => run = value);
      }
    });
  }

  void change(IntervalRun next) {
    setState(() {
      run = next;
      if (next.finished) {
        if (!stage.watch && started) {
          pending = LocalWorkout(
            (widget.clock ?? DateTime.now)().toLocal(),
            next.routine,
          );
          started = false;
        }
        existing = null;
        stage = stage.watch ? const WatchDone() : const TimerDone();
      } else if (!stage.running) {
        stage = stage.watch ? const WatchWarm() : const TimerWarm();
      }
    });
    schedule();
  }

  void go(IntervalStage next) {
    if (next == stage) return;
    setState(() {
      if (stage is TimerSports ||
          stage is TimerAlerts ||
          next is TimerSports ||
          next is TimerAlerts) {
        resetPreferenceDraft();
      }
      if (stage is TimerColors || next is TimerColors) {
        colorVisit++;
        pendingColors = savedColors;
      }
      if (next is TimerWarm || next is WatchWarm) {
        existing = null;
        if (!retainSession || next is WatchWarm) {
          started = next is TimerWarm;
          pending = null;
          run = IntervalRun(routine);
        }
        retainSession = false;
      }
      if (next is WatchControls || next is WatchEnd) {
        run = run.seek(run.elapsed, hold: true);
      }
      if (next is TimerDone && stage is! TimerHistory && stage is! TimerWeek) {
        existing = null;
      }
      if (next is TimerHome || next is WatchRoutines) {
        stack = switch (next) {
          WatchRoutines() when stage is TimerSettings => List.unmodifiable([
            ...stack,
            stage,
          ]),
          WatchRoutines() => List.unmodifiable(
            stack.takeWhile((entry) => !entry.watch),
          ),
          _ => const [],
        };
        pending = null;
        started = false;
        retainSession = false;
        existing = null;
        editing = false;
      } else if (next is! WatchControls && next is! WatchEnd) {
        final prior = stack.indexOf(next);
        stack = List.unmodifiable(
          prior < 0 ? [...stack, stage] : stack.take(prior),
        );
      }
      stage = next;
    });
    schedule();
  }

  bool editingColors(int visit) =>
      mounted && stage is TimerColors && visit == colorVisit;

  void closeColors(int visit, {bool save = false}) {
    if (!editingColors(visit)) return;
    if (save) savedColors = pendingColors;
    back();
  }

  void back() {
    if (stage is TimerSports || stage is TimerAlerts) resetPreferenceDraft();
    if (stage is TimerColors) {
      colorVisit++;
      pendingColors = savedColors;
    }
    if (stage is WatchControls || stage is WatchEnd) {
      change(run);
      return;
    }
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      if (stage is TimerDone) {
        existing = null;
        pending = null;
      }
      if (stage is PhoneClock && stack.last is TimerReady) {
        retainSession = true;
        run = run.seek(run.elapsed, hold: true);
      }
      stage = stack.last;
      stack = List.unmodifiable(stack.take(stack.length - 1));
    });
    schedule();
  }

  void select(int i) {
    retainSession = false;
    selection = i;
    routine = routines[i];
    if (editing) {
      edit(i);
      return;
    }
    run = IntervalRun(routine);
    go(stage.watch ? const WatchReady() : const TimerReady());
  }

  void edit(int? index) {
    editingIndex = index;
    draft = index == null ? Routine(copy.sports.first) : routines[index];
    go(const TimerEditor());
  }

  void save() {
    retainSession = false;
    selection = editingIndex ?? routines.length;
    routine = draft;
    routines = [
      for (final (i, item) in routines.indexed) i == selection ? draft : item,
      if (editingIndex == null) draft,
    ];
    editing = false;
    run = IntervalRun(routine);
    go(const TimerHome());
    go(const TimerReady());
  }

  Future<void> field(int index) async {
    final text = await BaseAdaptiveSheetWidget.show<String>(
      context,
      preferredHeight: 296,
      child: InputDialogWidget(
        sheet: true,
        maximum: index == 0 ? null : 32,
        positive: index != 0,
        label: [copy.name, copy.per, copy.cycles][index],
        initial: [draft.name, '${draft.rounds}', '${draft.cycles}'][index],
        numeric: index != 0,
      ),
    );
    if (!mounted || text == null) return;
    final count = int.tryParse(text);
    if (index > 0 && (count == null || count < 1 || count > 32)) return;
    setState(
      () => draft = draft.edit(
        name: index == 0 ? text : null,
        rounds: index == 1 ? count : null,
        cycles: index == 2 ? count : null,
      ),
    );
  }

  void choose(Phase value) {
    phase = value;
    duration = draft.seconds(value);
    go(const TimerDuration());
  }

  void apply() {
    draft = draft.edit(phase: phase, seconds: duration);
    if (stack.isEmpty) {
      go(const TimerEditor());
    } else {
      back();
    }
  }

  bool showingPlanNotice = false;

  Future<void> explainPlan(String title) async {
    if (!mounted ||
        showingPlanNotice ||
        (stage is! TimerBenefits &&
            stage is! TimerCompare &&
            stage is! TimerReview)) {
      return;
    }
    showingPlanNotice = true;
    try {
      await explain(title);
    } finally {
      showingPlanNotice = false;
    }
  }

  Future<void> explain(String title) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(copy.demo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> controls() async {
    final resume = !run.paused;
    timer?.cancel();
    final value = await BaseOptionSheetWidget.show<int>(
      context,
      title: copy.prefs,
      options: [
        for (final (i, text) in [
          copy.reset,
          copy.colors,
          copy.controls[2],
        ].indexed)
          (value: i, label: text),
      ],
    );
    if (!mounted) return;
    if (value == 0) {
      started = true;
      change(run.reset());
    } else if (value == 1) {
      go(const TimerColors());
    } else if (value == 2) {
      go(const TimerHome());
    } else if (resume) {
      schedule();
    }
  }

  Future<void> editLog(BuildContext origin, WorkoutLog item) async {
    if (editingLog || existing != item || stage is! TimerDone) return;
    editingLog = true;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      final name = await BaseAdaptiveSheetWidget.show<String>(
        origin,
        preferredHeight: 296,
        child: InputDialogWidget(
          sheet: true,
          label: copy.name,
          initial: item.routine.name,
        ),
      );
      if (!mounted ||
          !origin.mounted ||
          name == null ||
          existing != item ||
          stage is! TimerDone) {
        return;
      }
      history = [
        for (final entry in history) entry == item ? item.renamed(name) : entry,
      ];
      existing = null;
      back();
    } finally {
      editingLog = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !origin.mounted ||
              existing != item ||
              stage is! TimerDone ||
              editingLog) {
            return;
          }
          if (ModalRoute.of(origin)?.isCurrent != true) return;
          detailEditFocus.traversalDescendants.firstOrNull?.requestFocus();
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

  void log(IntervalRun completed) {
    if (stage is! TimerDone ||
        existing != null ||
        !completed.finished ||
        !identical(completed, run)) {
      return;
    }
    final entry = pending;
    if (entry == null) {
      explain(copy.summary);
      return;
    }
    pending = null;
    history = [
      ...history.where((item) => item.date.isAfter(entry.date)),
      entry,
      ...history.where((item) => !item.date.isAfter(entry.date)),
    ];
    samples = false;
    localDate = DateUtils.dateOnly(entry.date);
    go(const TimerHome());
    go(const TimerHistory());
  }

  void resetPreferenceDraft() {
    preferenceVisit++;
    pendingPreferences = preferences;
  }

  bool currentPreference(IntervalStage step, int visit) =>
      mounted && step == stage && visit == preferenceVisit;

  void changePreference(
    IntervalStage step,
    int visit,
    IntervalPreferences Function(IntervalPreferences) update,
  ) {
    if (!currentPreference(step, visit)) return;
    if (step is TimerSettings) {
      setState(() => preferences = update(preferences));
    } else if (step is TimerSports || step is TimerAlerts) {
      setState(() => pendingPreferences = update(pendingPreferences));
    }
  }

  void advancePreference(
    IntervalStage step,
    int visit, {
    required bool confirm,
  }) {
    if (!currentPreference(step, visit)) return;
    if (confirm) {
      if (step is TimerSports && pendingPreferences.sports.isEmpty) return;
      preferences = pendingPreferences;
    }
    go(step is TimerSports ? const TimerAlerts() : const TimerHome());
  }

  @override
  Widget build(BuildContext context) {
    final c = copy, inherited = BaseThemeWidget.of(context);
    BaseThemeData themeFor(int appearance) => switch (appearance) {
      0 => BaseLightThemeData(typography: inherited.typography),
      1 => BaseDarkThemeData(typography: inherited.typography),
      _ => inherited,
    };
    final theme = themeFor(savedColors.appearance);
    late final stats = WeekStats(history, selectedDate, samples: samples);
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
    return BaseThemeWidget(
      data: theme,
      child: Theme(
        data: theme.toMaterialTheme(),
        child: stage.watch
            ? PopScope(
                canPop: false,
                onPopInvokedWithResult: (popped, _) {
                  if (!popped) back();
                },
                child: WatchPreviewWidget(
                  stage: stage,
                  run: run,
                  routines: routines,
                  totals: stats.days,
                  open: go,
                  select: select,
                  onChange: change,
                  back: back,
                ),
              )
            : BaseFlowWidget<IntervalStage>(
                steps: List.unmodifiable([...stack, stage]),
                onBack: back,
                builder: (context, s) {
                  final visit = colorVisit;
                  final preferenceEntry = preferenceVisit;
                  final choices = s is TimerSports || s is TimerAlerts
                      ? pendingPreferences
                      : preferences;
                  final settings = s is TimerColors
                      ? pendingColors
                      : savedColors;
                  final palette = settings.palette;
                  final session = run;
                  final savedWorkout = s is TimerDone ? existing : null;
                  final detail = savedWorkout ?? pending;
                  final routine = savedWorkout?.routine ?? this.routine;
                  final visuals = IntervalAppearance.of(context);
                  final colors = [
                    for (final index in palette) visuals.phases[index],
                  ];
                  final tab = switch (s) {
                    TimerHome() => 0,
                    TimerHistory() || TimerWeek() => 1,
                    TimerSettings() => 2,
                    _ => null,
                  };
                  final large =
                      s is TimerWelcome ||
                      s is TimerHome ||
                      s is TimerHistory ||
                      s is TimerSettings;
                  final title = switch (s) {
                    TimerWelcome() || TimerHome() => 'Interval Timer',
                    TimerSports() => c.your,
                    TimerAlerts() => c.prefs,
                    TimerEditor() => c.entries[s.index],
                    TimerDuration() => c.phases[phase.index],
                    TimerColors() => c.colors,
                    TimerSettings() => c.tabs.last,
                    TimerHistory() => c.tabs[1],
                    TimerWeek() => stats.range(c),
                    TimerWidgets() => 'Widgets',
                    TimerReview() => 'Interval Timer Pro',
                    _ => routine.name,
                  };
                  final heading = switch (s) {
                    TimerSports() => c.question,
                    TimerAlerts() => c.alerts,
                    TimerEditor() => c.build,
                    TimerDuration() => c.howLong,
                    TimerColors() => c.phaseColors,
                    TimerDone() => c.completed,
                    TimerWeek() => c.span(stats.total),
                    TimerWidgets() => c.widgets,
                    _ => null,
                  };
                  final action = switch (s) {
                    TimerWelcome() => c.setup,
                    TimerSports() => c.resume,
                    TimerAlerts() => c.finish,
                    TimerReady() => c.begin,
                    TimerEditor() =>
                      '${c.saveRoutine} · ${clockText(draft.total)}',
                    TimerDuration() => c.apply,
                    TimerColors() => c.saveColors,
                    TimerDone() => existing == null ? c.record : c.edit,
                    TimerWidgets() => c.use,
                    _ => null,
                  };
                  final VoidCallback? submit = switch (s) {
                    TimerWelcome() => () => go(const TimerSports()),
                    TimerSports() when choices.sports.isEmpty => null,
                    TimerSports() || TimerAlerts() => () => advancePreference(
                      s,
                      preferenceEntry,
                      confirm: true,
                    ),
                    TimerReady() => () => go(const TimerWarm()),
                    TimerEditor() => save,
                    TimerDuration() => apply,
                    TimerColors() => () => closeColors(visit, save: true),
                    TimerDone() =>
                      savedWorkout == null
                          ? () => log(session)
                          : () => editLog(context, savedWorkout),
                    TimerWidgets() => back,
                    _ => null,
                  };
                  final sessionAction = s is TimerReady || s is TimerDone
                      ? IntervalActionWidget(
                          label: action!,
                          completed: s is TimerDone,
                          editing: savedWorkout != null,
                          onPressed: submit!,
                          onShare: s is TimerDone
                              ? () => explain(
                                  '${routine.name} · ${clockText(routine.total)}',
                                )
                              : null,
                        )
                      : null;
                  final secondary = s is TimerWelcome;
                  final journey = JourneyCopy.of(context),
                      annual = plan is Annual;
                  if (s is TimerBenefits || s is TimerCompare) {
                    return GymSubscriptionWidget(
                      fixedBars: true,
                      stage: s is TimerBenefits
                          ? const GymPremium()
                          : const GymCompare(),
                      photo: null,
                      plan: plan,
                      onSelect: (value) => setState(() => plan = value),
                      onOpen: (value) => go(
                        value is GymCompare
                            ? const TimerCompare()
                            : const TimerBenefits(),
                      ),
                      onClose: () => go(const TimerHome()),
                      onBack: back,
                      onExplain: explainPlan,
                      onSubscribe: () => go(const TimerReview()),
                      preview: (
                        notice: journey.sampleTrialDisclaimer,
                        action: c.previewPlan(annual),
                        backLabel: 'Interval Timer Pro',
                      ),
                      style: style,
                      content: (
                        name: 'Interval Timer Pro',
                        headline: c.more,
                        features: c.features,
                        icons: const [
                          Icons.bolt,
                          Icons.mic,
                          Icons.description,
                          Icons.bar_chart,
                          Icons.star,
                        ],
                        center: Icons.bolt,
                        last: Icons.monitor_heart,
                      ),
                      comparisonTitle: c.compare,
                      bannerLabels: (c.sports[1], c.sports.first),
                      lastFeature: c.custom,
                    );
                  }
                  final page = LayoutBuilder(
                    builder: (context, space) {
                      final controlInset = space.maxHeight < 650 ? 24.0 : 44.0;
                      return BaseScaffoldWidget(
                        minimum: EdgeInsets.fromLTRB(
                          s.running ? 14 : 20,
                          47,
                          s.running ? 14 : 20,
                          tab != null
                              ? 0
                              : s is TimerDone
                              ? 32
                              : secondary
                              ? 15
                              : s is TimerReview
                              ? 16
                              : s.running
                              ? controlInset
                              : 32,
                        ),
                        bottomNavigationBar: tab == null
                            ? null
                            : TrainingTabsWidget(
                                index: tab,
                                horizontalWeights: true,
                                titles: c.tabs,
                                symbols: const [
                                  Icons.timer_outlined,
                                  Icons.calendar_today,
                                  Icons.tune,
                                ],
                                onSelect: (i) => go(
                                  const [
                                    TimerHome(),
                                    TimerHistory(),
                                    TimerSettings(),
                                  ][i],
                                ),
                              ),
                        header: BaseActionBarWidget(
                          alignActions: !s.running,
                          children: [
                            if (s is TimerReview)
                              IconButton(
                                tooltip: journey.comparePlans,
                                onPressed: () => go(const TimerCompare()),
                                icon: const GymIconWidget(Icons.star, size: 30),
                              )
                            else if (s.running)
                              CloseButton(
                                onPressed: back,
                                style: IconButton.styleFrom(
                                  alignment: AlignmentDirectional.centerStart,
                                  padding: EdgeInsets.zero,
                                  foregroundColor: theme.colors.contentPrimary,
                                ),
                              )
                            else if (s is TimerReady || s is TimerDone)
                              IconButton(
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).backButtonTooltip,
                                onPressed: back,
                                padding: EdgeInsets.zero,
                                alignment: AlignmentDirectional.centerStart,
                                icon: const BaseIconWidget(
                                  BaseIconData.back,
                                  size: 38,
                                ),
                              )
                            else if (!large)
                              BackButton(
                                onPressed: switch (s) {
                                  TimerColors() => () => closeColors(visit),
                                  TimerSports() || TimerAlerts() => () {
                                    if (currentPreference(s, preferenceEntry)) {
                                      back();
                                    }
                                  },
                                  _ => back,
                                },
                              ),
                            Expanded(
                              child:
                                  s is TimerReady || s is TimerDone || s.running
                                  ? IntervalLabelWidget(title, 20, center: true)
                                  : JourneyTextWidget(
                                      title,
                                      large ? 26 : 20,
                                      large ? 32 : 25,
                                      bold: true,
                                      center: !large,
                                      tracking: large ? -1 : -.6,
                                    ),
                            ),
                            switch (s) {
                              TimerSports() || TimerAlerts() => TextButton(
                                onPressed: () => advancePreference(
                                  s,
                                  preferenceEntry,
                                  confirm: false,
                                ),
                                child: Text(c.skip),
                              ),
                              TimerHome() => IconButton(
                                tooltip: c.entries[17],
                                onPressed: () => edit(null),
                                icon: const Icon(Icons.add),
                              ),
                              TimerReady() => IconButton(
                                tooltip: c.edit,
                                onPressed: () => edit(selection),
                                padding: EdgeInsets.zero,
                                icon: CircleAvatar(
                                  radius: 22,
                                  backgroundColor: visuals.surface,
                                  child: const BaseIconWidget(
                                    BaseIconData.edit,
                                    size: 22,
                                  ),
                                ),
                              ),
                              TimerHistory() || TimerWeek() => IconButton(
                                tooltip: s is TimerWeek ? 'Widgets' : c.weekly,
                                onPressed: () => go(
                                  s is TimerWeek
                                      ? const TimerWidgets()
                                      : const TimerWeek(),
                                ),
                                icon: const Icon(Icons.bar_chart),
                              ),
                              TimerEditor() ||
                              TimerColors() ||
                              TimerDuration() ||
                              TimerWidgets() => TextButton(
                                onPressed: submit,
                                child: Text(
                                  s is TimerEditor || s is TimerColors
                                      ? c.save
                                      : 'OK',
                                ),
                              ),
                              PhoneClock() => IconButton(
                                tooltip: c.prefs,
                                onPressed: controls,
                                alignment: AlignmentDirectional.centerEnd,
                                padding: EdgeInsets.zero,
                                icon: const GymAdjustmentsWidget(),
                              ),
                              TimerDone() || TimerReview() => CloseButton(
                                onPressed: () => go(const TimerHome()),
                              ),
                              _ => const SizedBox.square(dimension: 48),
                            },
                          ],
                        ),
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: s.running
                                  ? 14
                                  : s is TimerReady
                                  ? 23
                                  : s is TimerDone
                                  ? 26
                                  : s is TimerWelcome
                                  ? 32
                                  : 16,
                            ),
                            if (heading != null) ...[
                              if (s is TimerDone)
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: visuals.mint,
                                      child: BaseIconWidget(
                                        BaseIconData.check,
                                        size: 32,
                                        color: visuals.ink,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: IntervalLabelWidget(heading, 28),
                                    ),
                                  ],
                                )
                              else
                                JourneyTextWidget(
                                  heading,
                                  32,
                                  36,
                                  bold: true,
                                  tracking: -1.55,
                                ),
                              SizedBox(
                                height: s is TimerDone
                                    ? 24
                                    : s is TimerWeek
                                    ? 5
                                    : 14,
                              ),
                            ],
                            if (s is TimerWelcome) ...[
                              PhaseRingWidget(routine, c.phases[1], work: true),
                              const SizedBox(height: 28),
                              JourneyTextWidget(
                                c.welcome,
                                40,
                                42,
                                bold: true,
                                tracking: -2.2,
                              ),
                              const SizedBox(height: 12),
                              JourneyTextWidget(c.intro, 16, 23, muted: true),
                              const SizedBox(height: 20),
                              IntervalStatsWidget(
                                [
                                  '${routine.work} s',
                                  '${routine.rest} s',
                                  '${routine.rounds}',
                                ],
                                [c.phases[1], c.phases[2], c.rounds],
                              ),
                            ] else if (s is TimerReady || s is TimerDone) ...[
                              if (s is TimerDone && detail != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: JourneyTextWidget(
                                    detail.description(c, includeDate: true),
                                    15,
                                    21,
                                    muted: true,
                                  ),
                                ),
                              PhaseRingWidget(
                                routine,
                                c.time,
                                session: true,
                                complete: s is TimerDone,
                                palette: [
                                  for (final index in palette)
                                    visuals.ring[index],
                                ],
                              ),
                              SizedBox(height: s is TimerReady ? 32 : 24),
                              IntervalTotalsWidget([
                                (
                                  '${s is TimerReady ? routine.rounds : routine.count}',
                                  c.rounds,
                                ),
                                ('${routine.cycles}', c.cycles),
                                s is TimerReady
                                    ? ('${routine.count}', c.work)
                                    : detail is LocalWorkout
                                    ? ('—', c.unavailablePulse)
                                    : ('132', c.samplePulse),
                              ]),
                              const SizedBox(height: 18),
                              IntervalBreakdownWidget(
                                routine: routine,
                                palette: palette,
                                onEdit: s is TimerReady
                                    ? (item) {
                                        edit(selection);
                                        choose(item);
                                      }
                                    : null,
                              ),
                            ] else if (s.running) ...[
                              ClockFaceWidget(run, colors),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: RunSummaryWidget(run, colors),
                              ),
                            ] else if (s is TimerReview)
                              MembershipWidget(
                                stage: const HevyConfirm(),
                                reviewTotalLabel: c.sampleTotal,
                                reviewCopy: (
                                  c.review,
                                  c.how,
                                  c.billing(annual),
                                  c.cancellationExample,
                                ),
                                plan: annual
                                    ? const AnnualMembership()
                                    : const MonthlyMembership(),
                                onSelect: (_) {},
                                change: () => go(const TimerCompare()),
                              )
                            else if (s is TimerHome ||
                                s is TimerHistory ||
                                s is TimerWeek ||
                                s is TimerWidgets)
                              IntervalHistoryWidget(
                                stage: s,
                                stats: stats,
                                preferred: preferences.sports,
                                routines: routines,
                                editing: editing,
                                onEdit: () =>
                                    setState(() => editing = !editing),
                                open: go,
                                select: select,
                                setDate: selectDate,
                                switchSource: localDate == null
                                    ? null
                                    : () => setState(() => samples = !samples),
                                size: size,
                                content: content,
                                setSize: (value) =>
                                    setState(() => size = value),
                                setContent: (value) =>
                                    setState(() => content = value),
                                onLog: (item) {
                                  existing = item;
                                  go(const TimerDone());
                                },
                                remove: (item) => setState(
                                  () => history = history
                                      .where((entry) => entry != item)
                                      .toList(),
                                ),
                              )
                            else
                              IntervalSetupWidget(
                                stage: s,
                                sports: choices.sports,
                                select: (index) => changePreference(
                                  s,
                                  preferenceEntry,
                                  (value) => value.toggleSport(index),
                                ),
                                switches: choices.switches,
                                toggle: (index) => changePreference(
                                  s,
                                  preferenceEntry,
                                  (value) => value.toggleSwitch(index),
                                ),
                                sound: choices.sound,
                                setSound: (index) => changePreference(
                                  s,
                                  preferenceEntry,
                                  (value) => value.selectSound(index),
                                ),
                                open: go,
                                explain: explain,
                                draft: s is TimerColors ? routine : draft,
                                advanced: advanced,
                                setMode: (i) =>
                                    setState(() => advanced = i == 1),
                                field: field,
                                choose: choose,
                                phase: phase,
                                duration: duration,
                                setDuration: (v) => setState(
                                  () => duration = v.clamp(
                                    phase is Effort ? 1 : 0,
                                    3599,
                                  ),
                                ),
                                palette: palette,
                                rotate: (index) {
                                  if (!editingColors(visit)) return;
                                  setState(
                                    () => pendingColors = pendingColors.rotate(
                                      index,
                                    ),
                                  );
                                },
                                appearance: settings.appearance,
                                setAppearance: (value) {
                                  if (!editingColors(visit)) return;
                                  setState(
                                    () => pendingColors = pendingColors.select(
                                      value,
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                        footer: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (s.running)
                              RunControlsWidget(
                                run,
                                onChange: (value) {
                                  if (s == stage && identical(session, run)) {
                                    change(value);
                                  }
                                },
                                onPlaylist: () => explain(c.playlist),
                              ),
                            if (sessionAction != null)
                              if (savedWorkout != null)
                                Focus(
                                  focusNode: detailEditFocus,
                                  child: sessionAction,
                                )
                              else
                                sessionAction
                            else if (action != null)
                              BaseStepActionsWidget(
                                fixed: true,
                                primary: action,
                                style: style,
                                onPressed: submit,
                                secondary: secondary ? c.ready : null,
                                onSecondary: () => go(const TimerHome()),
                              ),
                            if (s is TimerReview)
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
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
                                    style: style,
                                    onPressed: () => explainPlan(title),
                                  ),
                                  GymLegalWidget(
                                    short: false,
                                    onExplain: explainPlan,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  );
                  if (s is! TimerColors) return page;
                  final preview = themeFor(settings.appearance);
                  return BaseThemeWidget(
                    data: preview,
                    child: Theme(data: preview.toMaterialTheme(), child: page),
                  );
                },
              ),
      ),
    );
  }
}
