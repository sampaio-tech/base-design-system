import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';

import '../gym/training_media_widget.dart';
import 'hevy_stage.dart';
import 'hevy_copy.dart';
import 'member_copy.dart';
import 'member_activity.dart';
import '../journey/fonts.dart';
import '../gym/gym_subscription_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/gym_report_widget.dart';
import '../gym/training_sets_widget.dart';
import '../gym/workout_log.dart';
import 'community_widget.dart';
import 'member_parts_widget.dart';
import 'member_report_widget.dart';
import 'membership_widget.dart';

final class MemberWidget extends StatefulWidget {
  const MemberWidget({
    super.key,
    required this.initial,
    required this.photos,
    required this.username,
    required this.unit,
    required this.onBack,
    required this.onExit,
  });
  final HevyMember initial;
  final HevyPhotos? photos;
  final String username, unit;
  final VoidCallback onBack, onExit;
  @override
  State<MemberWidget> createState() => _MemberWidgetState();
}

final class _MemberWidgetState extends State<MemberWidget> {
  late HevyMember stage = widget.initial;
  List<HevyMember> history = const [];
  final commentFocus = FocusNode();
  final search = TextEditingController(),
      input = TextEditingController(),
      query = TextEditingController();
  bool liked = false,
      joined = false,
      searching = false,
      private = false,
      attached = false;
  Set<String> following = const {}, favorites = const {};
  List<String> comments = const [];
  List<double> weights = const [69, 71, 70, 73, 72.4];
  List<int> lengths = const [33, 82];
  List<Routine> custom = const [];
  late Routine routine;
  late MemberWorkout workout;
  final clock = Stopwatch();
  Duration offset = Duration.zero;
  Duration elapsed() => offset + clock.elapsed;
  bool initialized = false, active = false, sample = false;
  int filter = 0, segment = 0, seconds = 90, restIndex = 1;
  List<({MemberWorkout workout, bool hidden, Duration duration})> journal =
      const [];
  Movement movement = Movement.bench;
  Membership plan = const AnnualMembership();
  MemberCopy get copy => MemberCopy.of(context);
  String title(HevyStage value) => HevyCopy.of(context).entries[value.position];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    routine = Routine(title(const HevyRoutine()), Movement.upper);
    sample = stage is HevyPublish;
    active = stage is HevyWorkout || stage is HevyRest;
    workout = MemberWorkout.start(
      sample ? routine : Routine(routine.name, Movement.upper.take(2)),
      widget.unit,
      completed: sample ? 9 : 5,
    );
    if (sample) offset = const Duration(minutes: 42);
    if (active) {
      offset = const Duration(minutes: 18, seconds: 32);
      clock.start();
    }
  }

  @override
  void dispose() {
    clock.stop();
    commentFocus.dispose();
    search.dispose();
    input.dispose();
    query.dispose();
    super.dispose();
  }

  void go(HevyMember next) {
    if (stage == next) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      history = List.unmodifiable([...history, stage]);
      stage = next;
    });
  }

  void back() {
    if (history.isEmpty) {
      if (stage == widget.initial) {
        widget.onBack();
      } else {
        widget.onExit();
      }
      return;
    }
    setState(() {
      stage = history.last;
      history = List.unmodifiable(history.take(history.length - 1));
    });
  }

  void root(HevyMember next) {
    setState(() {
      history = const [];
      stage = next;
    });
  }

  void closePremium() {
    if (history.any((item) => item is! HevyPremium)) {
      while (stage is HevyPremium && history.isNotEmpty) {
        back();
      }
    } else {
      widget.onExit();
    }
  }

  Future<bool> explain(
    String heading, {
    String? action,
    String? detail,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(heading),
          content: Text(detail ?? copy.demo),
          actions: [
            if (action != null)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action ?? 'OK'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> person(String name) async {
    if (await explain(
          name,
          action: following.contains(name) ? copy.unfollow : copy.follow,
        ) &&
        mounted) {
      setState(
        () => following = Set.unmodifiable(
          following.contains(name)
              ? ({...following}..remove(name))
              : {...following, name},
        ),
      );
    }
  }

  void ana() => person('Ana Martins');
  void profile() => go(const HevyProfile());
  void like() => setState(() => liked = !liked);
  void send() {
    final value = input.text.trim();
    if (value.isEmpty) {
      commentFocus.requestFocus();
      return;
    }
    setState(() {
      comments = List.unmodifiable([...comments, value]);
      input.clear();
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> group() async {
    if (await explain(copy.group, action: joined ? copy.leave : copy.join) &&
        mounted) {
      setState(() => joined = !joined);
    }
  }

  Future<Movement?> pick() async => showDialog<Movement>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(copy.exercises),
      children: [
        for (final move in [
          ...Movement.upper,
          ...Movement.lower,
          ...Movement.home,
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, move),
            child: Text(copy.moves[move.index]),
          ),
      ],
    ),
  );
  void select(Movement move) {
    movement = move;
    segment = 0;
    go(const HevyExercise());
  }

  void open(Routine value) {
    routine = value;
    go(const HevyRoutine());
  }

  Future<void> edit({bool create = false}) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => RoutineNameWidget(
        initial: create ? '' : routine.name,
        label: create ? copy.create : copy.edit,
      ),
    );
    if (name == null || !mounted) return;
    if (create) {
      final move = await pick();
      if (move == null || !mounted) return;
      final next = Routine(name, [move]);
      custom = List.unmodifiable([...custom, next]);
      open(next);
    } else {
      final next = Routine(name, routine.moves);
      setState(() {
        custom = List.unmodifiable([
          ...custom.where((r) => r != routine),
          next,
        ]);
        routine = next;
      });
    }
  }

  void duplicate() {
    custom = List.unmodifiable([
      ...custom,
      Routine('${routine.name} (${copy.copy})', routine.moves),
    ]);
    root(const HevyTrain());
  }

  Future<void> configureRest() async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => SetValueWidget(
        title: title(const HevyRest()),
        initial: seconds,
        minimum: 1,
      ),
    );
    if (value != null && mounted) setState(() => seconds = value);
  }

  void start(Routine value) {
    sample = false;
    private = false;
    attached = false;
    active = true;
    offset = Duration.zero;
    clock
      ..reset()
      ..start();
    workout = MemberWorkout.start(value, widget.unit);
    go(const HevyWorkout());
  }

  Future<void> add() async {
    final move = await pick();
    if (move != null && mounted) {
      setState(() => workout = workout.add(move, widget.unit));
    }
  }

  void update(int index, List<WorkSet> sets) {
    final before = workout.completed.length;
    setState(() => workout = workout.update(index, sets));
    if (workout.completed.length > before) {
      restIndex = workout.entries.indexWhere(
        (entry) => entry.sets.any((set) => !set.done),
      );
      if (restIndex >= 0) go(const HevyRest());
    }
  }

  void resume() {
    if (stage is HevyPublish && sample) {
      widget.onExit();
      return;
    }
    if (history.lastOrNull is HevyWorkout) {
      back();
    } else {
      root(const HevyWorkout());
    }
  }

  Future<void> save(bool hidden) async {
    if (!await explain(hidden ? copy.save : copy.publish, action: 'OK') ||
        !mounted) {
      return;
    }
    journal = List.unmodifiable([
      ...journal,
      (workout: workout, hidden: hidden, duration: elapsed()),
    ]);
    active = false;
    clock.stop();
    private = hidden;
    root(const HevyProfile());
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(copy.saved)));
  }

  Future<void> measure() async {
    final value = await showDialog<double>(
      context: context,
      builder: (_) => const BodyMeasurementWidget(),
    );
    if (value != null && mounted) {
      setState(() => weights = List.unmodifiable([...weights, value]));
    }
  }

  Future<void> measurement(int index) async {
    if (index == 2) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(copy.measures.last),
          content: SizedBox(
            width: 260,
            child: WorkoutPictureWidget(
              image: widget.photos?.welcome,
              height: 200,
            ),
          ),
          actions: [CloseButton(onPressed: () => Navigator.pop(context))],
        ),
      );
      return;
    }
    final value = await showDialog<int>(
      context: context,
      builder: (_) => SetValueWidget(
        title: '${copy.measures[index]} (cm)',
        initial: lengths[index],
        minimum: 1,
      ),
    );
    if (mounted && value != null) {
      setState(
        () => lengths = List.unmodifiable([...lengths]..[index] = value),
      );
    }
  }

  void plans() => go(const HevyPlans());
  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context),
        padding = MediaQuery.paddingOf(context);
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
    final current = stage;
    final tab = switch (current) {
      HevyFeed() || HevyDiscover() => 0,
      HevyTrain() || HevyExplore() => 1,
      HevyProfile() || HevyExercise() => 2,
      _ => null,
    };
    final large =
        current is HevyFeed ||
        current is HevyDiscover ||
        current is HevyTrain ||
        current is HevyProfile;
    final heading = switch (current) {
      HevyPremium() => 'Hevy Pro',
      HevyRoutine() => routine.name,
      HevyExercise() => copy.moves[movement.index],
      _ => title(current),
    };
    final secondary =
        current is HevyPublish ||
        current is HevyRoutine ||
        current is HevyPremium;
    final photos = widget.photos;
    final unit = widget.unit;
    final index = plan.position;
    final rest = current is HevyRest ? workout.entries[restIndex] : null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) back();
      },
      child: Scaffold(
        backgroundColor: theme.colors.backgroundPrimary,
        bottomNavigationBar: tab == null
            ? null
            : TrainingTabsWidget(
                index: tab,
                titles: copy.tabs,
                symbols: const [
                  Icons.home_outlined,
                  Icons.fitness_center,
                  Icons.person_outline,
                ],
                onSelect: (i) =>
                    go(const [HevyFeed(), HevyTrain(), HevyProfile()][i]),
              ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            padding.top.clamp(47, double.infinity),
            20,
            tab != null
                ? 0
                : padding.bottom.clamp(
                    current is HevyPlans || current is HevyConfirm
                        ? 12
                        : secondary
                        ? 15
                        : 32,
                    double.infinity,
                  ),
          ),
          child: CustomScrollView(
            key: ValueKey(current),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (current is HevyConfirm)
                          const SizedBox(
                            width: 48,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: GymIconWidget(Icons.star, size: 30),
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
                          HevyFeed() ||
                          HevyDiscover() ||
                          HevyExplore() => IconButton(
                            tooltip: copy.search,
                            onPressed: () {
                              if (current is HevyExplore) {
                                setState(() => searching = !searching);
                              } else if (current is HevyDiscover) {
                                search.clear();
                                FocusScope.of(context).nextFocus();
                              } else {
                                go(const HevyDiscover());
                              }
                            },
                            icon: const Icon(Icons.search),
                          ),
                          HevyComments() => IconButton(
                            tooltip: copy.like,
                            onPressed: like,
                            icon: Icon(
                              liked ? Icons.favorite : Icons.favorite_border,
                            ),
                          ),
                          HevyTrain() || HevyMeasures() => IconButton(
                            tooltip: current is HevyTrain
                                ? copy.create
                                : copy.measure,
                            onPressed: current is HevyTrain
                                ? () => edit(create: true)
                                : measure,
                            icon: const Icon(Icons.add),
                          ),
                          HevyRoutine() => IconButton(
                            tooltip: copy.edit,
                            onPressed: edit,
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          HevyWorkout() => TextButton(
                            onPressed: workout.completed.isEmpty
                                ? null
                                : () => go(const HevyPublish()),
                            child: JourneyTextWidget(
                              title(const HevyPublish()),
                              15,
                              21,
                              muted: true,
                            ),
                          ),
                          HevyRest() || HevyProfile() => IconButton(
                            tooltip: current is HevyRest
                                ? copy.edit
                                : 'Hevy Pro',
                            onPressed: current is HevyRest
                                ? configureRest
                                : () => go(const HevyQuestions()),
                            icon: const Icon(Icons.tune),
                          ),
                          HevyExercise() => IconButton(
                            tooltip: copy.favorite,
                            onPressed: () => setState(
                              () => favorites = Set.unmodifiable(
                                favorites.contains(heading)
                                    ? ({...favorites}..remove(heading))
                                    : {...favorites, heading},
                              ),
                            ),
                            icon: Icon(
                              favorites.contains(heading)
                                  ? Icons.star
                                  : Icons.star_border,
                            ),
                          ),
                          HevyPremium() || HevyPublish() => CloseButton(
                            onPressed: current is HevyPremium
                                ? closePremium
                                : resume,
                          ),
                        },
                      ],
                    ),
                    SizedBox(
                      height: current is HevyComments
                          ? 22
                          : current is HevyProfile || current is HevyRoutine
                          ? 8
                          : current is HevyTrain || current is HevyDiscover
                          ? 13
                          : 18,
                    ),
                    switch (current) {
                      HevyFeed() => FeedWidget(
                        photos: photos,
                        go: go,
                        liked: liked,
                        like: like,
                        count: comments.length,
                        person: ana,
                        unit: unit,
                      ),
                      HevyDiscover() => DiscoveryWidget(
                        photos: photos,
                        search: search,
                        following: following,
                        person: person,
                        joined: joined,
                        group: group,
                        style: style,
                      ),
                      HevyComments() => CommentsWidget(
                        comments: comments,
                        input: input,
                        focus: commentFocus,
                        person: ana,
                        profile: profile,
                        onChange: (_) => setState(() {}),
                        onSubmit: send,
                      ),
                      HevyTrain() => RoutineListWidget(
                        routines: [
                          Routine(title(const HevyRoutine()), Movement.upper),
                          Routine(copy.lower, Movement.lower),
                          ...custom,
                        ],
                        onSelect: open,
                        start: () => active
                            ? go(const HevyWorkout())
                            : start(Routine(title(const HevyWorkout()), [])),
                        create: () => edit(create: true),
                        explore: () => go(const HevyExplore()),
                        style: style,
                        photos: photos,
                        active: active,
                      ),
                      HevyExplore() => ExploreWidget(
                        photos: photos,
                        onSelect: open,
                        filter: filter,
                        onChange: (value) => setState(() => filter = value),
                        search: searching ? query : null,
                      ),
                      HevyRoutine() => RoutineDetailsWidget(
                        photos: photos,
                        routine: routine,
                        user: widget.username,
                        unit: unit,
                        seconds: seconds,
                        profile: profile,
                        rest: configureRest,
                        select: select,
                      ),
                      HevyWorkout() => WorkoutLedgerWidget(
                        workout: workout,
                        unit: unit,
                        elapsed: elapsed,
                        onChange: update,
                      ),
                      HevyRest() => GymTimerWidget(
                        key: ValueKey(seconds),
                        seconds: seconds,
                        initial:
                            widget.initial is HevyRest &&
                                history.isEmpty &&
                                seconds == 90
                            ? 60
                            : seconds,
                        photo: rest!.move.image(photos),
                        exercise: 0,
                        sets: rest.sets,
                        onResume: resume,
                        title: copy.moves[rest.move.index],
                        unit: unit,
                        heading: copy.next,
                        duration:
                            '${copy.outOf} ${(seconds ~/ 60).toString().padLeft(2, "0")}:${(seconds % 60).toString().padLeft(2, "0")}',
                        footer: MemberNoteWidget(copy.sound, icon: Icons.mic),
                      ),
                      HevyPublish() => PublicationWidget(
                        workout: workout,
                        photos: photos,
                        unit: unit,
                        duration: elapsed(),
                        sample: sample,
                        private: private,
                        visibility: () => setState(() => private = !private),
                        photo: () async {
                          if (photos?.bench == null) {
                            await explain(copy.photo);
                          } else {
                            setState(() => attached = !attached);
                          }
                        },
                        attached: attached,
                        select: select,
                      ),
                      HevyProfile() => MemberProfileWidget(
                        username: widget.username,
                        saved: journal.length,
                        following: following.length,
                        go: go,
                        calendar: () => explain(
                          copy.calendar,
                          detail: [
                            copy.weeks.join(' · '),
                            for (final item in journal)
                              '${item.workout.name} · ${item.duration.inMinutes} min · ${item.hidden ? copy.private : copy.followers}',
                          ].join('\n'),
                        ),
                        select: () async {
                          final move = await pick();
                          if (move != null && mounted) select(move);
                        },
                      ),
                      HevyExercise() || HevyMeasures() => MemberTrendWidget(
                        measurements: current is HevyMeasures,
                        weights: weights,
                        lengths: lengths,
                        segment: segment,
                        move: movement,
                        unit: unit,
                        onChange: (value) => setState(() => segment = value),
                        onMeasure: measurement,
                      ),
                      HevyPremium() => MembershipWidget(
                        stage: current,
                        plan: plan,
                        onSelect: (value) => setState(() => plan = value),
                        change: plans,
                      ),
                    },
                  ],
                ),
              ),
              if (current is HevyComments)
                BaseStepActionsWidget(
                  primary: copy.send,
                  style: style,
                  onPressed: send,
                ),
              if (current is HevyRoutine)
                BaseStepActionsWidget(
                  primary: copy.start,
                  style: style,
                  onPressed: () => start(routine),
                  secondary: copy.duplicate,
                  onSecondary: duplicate,
                ),
              if (current is HevyWorkout)
                BaseStepActionsWidget(
                  primary: copy.add,
                  style: style,
                  onPressed: add,
                ),
              if (current is HevyRest)
                BaseStepActionsWidget(
                  primary: copy.skip,
                  style: style,
                  onPressed: resume,
                ),
              if (current is HevyPublish)
                BaseStepActionsWidget(
                  primary: private ? copy.save : copy.publish,
                  style: style,
                  onPressed: () => save(private),
                  secondary: private ? copy.visibility : copy.save,
                  onSecondary: () =>
                      private ? setState(() => private = false) : save(true),
                ),
              if (current is HevyMeasures)
                BaseStepActionsWidget(
                  primary: copy.measure,
                  style: style,
                  onPressed: measure,
                ),
              if (current is HevyQuestions)
                BaseStepActionsWidget(
                  primary: copy.viewPlans,
                  style: style,
                  onPressed: plans,
                  secondary: copy.later,
                  onSecondary: closePremium,
                ),
              if (current is HevyPlans || current is HevyConfirm)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      JourneyTextWidget(
                        copy.notices[index],
                        14,
                        19,
                        muted: true,
                        center: true,
                        tracking: -.4,
                      ),
                      const SizedBox(height: 14),
                      MemberActionWidget(
                        copy.subscribe[index],
                        style: style,
                        onPressed: () => current is HevyPlans
                            ? go(const HevyConfirm())
                            : explain(copy.plan[index]),
                      ),
                      GymLegalWidget(
                        short: false,
                        onExplain: (label) => explain(label),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class RoutineNameWidget extends StatefulWidget {
  const RoutineNameWidget({
    super.key,
    required this.initial,
    required this.label,
  });
  final String initial, label;
  @override
  State<RoutineNameWidget> createState() => _RoutineNameWidgetState();
}

final class _RoutineNameWidgetState extends State<RoutineNameWidget> {
  late String value = widget.initial;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.label),
    content: TextFormField(
      initialValue: value,
      autofocus: true,
      maxLength: 40,
      onChanged: (text) => setState(() => value = text.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        onPressed: value.isEmpty ? null : () => Navigator.pop(context, value),
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
    ],
  );
}
