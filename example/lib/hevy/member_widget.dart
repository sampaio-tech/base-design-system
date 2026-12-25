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
import 'hevy_workout_log.dart';
import 'member_preferences_widget.dart';
import '../gym/training_sets_widget.dart';
import '../gym/workout_log.dart';
import 'community_widget.dart';
import 'community_controls_widget.dart';
import 'member_parts_widget.dart';
import 'member_report_widget.dart';
import 'membership_widget.dart';

final class MemberWidget extends StatefulWidget {
  const MemberWidget({
    super.key,
    required this.initial,
    required this.photos,
    required this.username,
    required this.session,
    required this.onPreferences,
    required this.onBack,
    required this.onExit,
  });
  final HevyMember initial;
  final HevyPhotos? photos;
  final String username;
  final TrainingIntroduction session;
  final ValueChanged<TrainingIntroduction> onPreferences;
  final VoidCallback onBack, onExit;
  @override
  State<MemberWidget> createState() => _MemberWidgetState();
}

final class _MemberWidgetState extends State<MemberWidget> {
  late HevyMember stage = widget.initial;
  List<HevyMember> history = const [];
  final conversationScroll = ScrollController();
  final commentFocus = FocusNode();
  final discoveryFocus = FocusNode();
  final routineEditFocus = FocusNode();
  final preferencesFocus = FocusNode();
  final search = TextEditingController(),
      input = TextEditingController(),
      query = TextEditingController();
  bool confirming = false;
  bool liked = false,
      joined = false,
      searching = false,
      private = false,
      attached = false;
  Set<String> following = const {}, favorites = const {};
  List<String> comments = const [];
  List<double> weights = const [69, 71, 70, 73, 72.4];
  List<double> lengths = const [33, 82];
  late RoutineLibrary routineLibrary;
  bool editingRoutine = false;
  late HevyWorkoutLog log;
  final clock = Stopwatch();
  Duration offset = Duration.zero;
  Duration elapsed() => offset + clock.elapsed;
  bool initialized = false, active = false, sample = false;
  int filter = 0, segment = 0, seconds = 90, restIndex = 1;
  List<({HevyWorkoutLog workout, bool hidden, Duration duration})> journal =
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
    final routine = Routine(title(const HevyRoutine()), Movement.upper);
    routineLibrary = RoutineLibrary(routine);
    sample = stage is HevyPublish;
    active = stage is HevyWorkout || stage is HevyRest;
    log = HevyWorkoutLog.start(
      sample ? routine : Routine(routine.name, Movement.upper.take(2)),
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
    conversationScroll.dispose();
    commentFocus.dispose();
    discoveryFocus.dispose();
    routineEditFocus.dispose();
    preferencesFocus.dispose();
    search.dispose();
    input.dispose();
    query.dispose();
    super.dispose();
  }

  void go(HevyMember next) {
    if (stage == next) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      final previous = history.indexOf(next);
      history = List.unmodifiable(
        previous < 0 ? [...history, stage] : history.take(previous),
      );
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

  Future<bool> confirmCommunityAction(String title, String action) async {
    if (confirming) return false;
    confirming = true;
    try {
      return await BaseAdaptiveSheetWidget.show<bool>(
            context,
            preferredHeight: 264,
            child: CommunityConfirmationWidget(title: title, action: action),
          ) ??
          false;
    } finally {
      confirming = false;
    }
  }

  Future<void> person(String name) async {
    final selected = following.contains(name);
    if (await confirmCommunityAction(
          name,
          selected ? copy.unfollow : copy.follow,
        ) &&
        mounted) {
      setState(() {
        following = Set.unmodifiable(
          selected ? ({...following}..remove(name)) : {...following, name},
        );
      });
    }
  }

  void ana() => person(const CommunityAuthor().name);
  void profile() => go(const HevyProfile());
  void like() => setState(() => liked = !liked);
  void send() {
    final value = input.text.trim();
    if (value.isEmpty || stage is! HevyComments) return;
    input.clear();
    setState(() => comments = List.unmodifiable([...comments, value]));
    commentFocus.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          stage is! HevyComments ||
          conversationScroll.positions.length != 1) {
        return;
      }
      final end = conversationScroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        conversationScroll.jumpTo(end);
      } else {
        conversationScroll.animateTo(
          end,
          duration: BaseMotion.short.duration,
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> group() async {
    final selected = joined;
    if (await confirmCommunityAction(
          copy.group,
          selected ? copy.leave : copy.join,
        ) &&
        mounted) {
      setState(() => joined = !selected);
    }
  }

  Future<Movement?> pick() {
    var selected = false;
    return BaseAdaptiveSheetWidget.show<Movement>(
      context,
      preferredHeight:
          86 +
          56.0 *
              (Movement.upper.length +
                  Movement.lower.length +
                  Movement.home.length),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: JourneyTextWidget(copy.exercises, 22, 30, bold: true),
          ),
          for (final move in [
            ...Movement.upper,
            ...Movement.lower,
            ...Movement.home,
          ])
            ListTile(
              title: Text(copy.moves[move.index]),
              onTap: () {
                if (selected || !mounted) return;
                selected = true;
                Navigator.of(context, rootNavigator: true).maybePop(move);
              },
            ),
        ],
      ),
    ).whenComplete(() {
      selected = true;
    });
  }

  void select(Movement move) {
    movement = move;
    segment = 0;
    go(const HevyExercise());
  }

  void open(RoutineLibrary source, Routine value) {
    if (source != routineLibrary ||
        (stage is! HevyTrain && stage is! HevyExplore)) {
      return;
    }
    routineLibrary = source.select(value);
    go(const HevyRoutine());
  }

  String copyName(RoutineLibrary source) {
    final original = source.selected.name;
    var number = 1;
    while (true) {
      final suffix = number == 1
          ? ' (${copy.copy})'
          : ' (${copy.copy} $number)';
      final name = original.characters.take(40 - suffix.length).join() + suffix;
      if (!source.items.any((item) => item.name == name)) return name;
      number++;
    }
  }

  Future<void> edit(RoutineLibrary source, {bool create = false}) async {
    final origin = stage;
    if (editingRoutine ||
        source != routineLibrary ||
        (create ? origin is! HevyTrain : origin is! HevyRoutine)) {
      return;
    }
    final template = !create && source.selected is RoutineTemplate;
    editingRoutine = true;
    final originContext = context;
    final gesture = Navigator.of(
      originContext,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    var focusSource = source;
    try {
      final name = await BaseAdaptiveSheetWidget.show<String>(
        originContext,
        preferredHeight: template ? 374 : 296,
        child: RoutineNameWidget(
          initial: create
              ? ''
              : template
              ? copyName(source)
              : source.selected.name,
          label: create
              ? copy.create
              : template
              ? copy.nameCopy
              : copy.renameRoutine,
          template: template,
          action: create
              ? copy.chooseExercise
              : template
              ? copy.saveCopy
              : null,
        ),
      );
      if (name == null ||
          !mounted ||
          stage != origin ||
          source != routineLibrary) {
        return;
      }
      if (create) {
        final move = await pick();
        if (move == null ||
            !mounted ||
            stage != origin ||
            source != routineLibrary) {
          return;
        }
        routineLibrary = source.create(name, move);
        go(const HevyRoutine());
      } else {
        setState(() {
          routineLibrary = template
              ? source.duplicate(name)
              : source.rename(name);
          focusSource = routineLibrary;
        });
      }
    } finally {
      editingRoutine = false;
      if (!create) {
        void restore() {
          if (gesture.value) return;
          gesture.removeListener(restore);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                !originContext.mounted ||
                stage is! HevyRoutine ||
                focusSource != routineLibrary ||
                editingRoutine ||
                ModalRoute.of(originContext)?.isCurrent != true) {
              return;
            }
            routineEditFocus.requestFocus();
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
  }

  void duplicate(RoutineLibrary source) {
    if (stage is! HevyRoutine || editingRoutine || source != routineLibrary) {
      return;
    }
    routineLibrary = source.duplicate(copyName(source));
    root(const HevyTrain());
  }

  Future<void> configureRoutineRest(RoutineLibrary source) async {
    if (stage is! HevyRoutine || source != routineLibrary) return;
    final value = await BaseAdaptiveSheetWidget.show<int>(
      context,
      preferredHeight: 296,
      child: SetValueWidget(
        title: title(const HevyRest()),
        initial: source.selected.restSeconds,
        minimum: 1,
      ),
    );
    if (value != null &&
        mounted &&
        stage is HevyRoutine &&
        source == routineLibrary) {
      setState(() => routineLibrary = source.withRest(value));
    }
  }

  Future<void> configureRest() async {
    final value = await BaseAdaptiveSheetWidget.show<int>(
      context,
      preferredHeight: 296,
      child: SetValueWidget(
        title: title(const HevyRest()),
        initial: seconds,
        minimum: 1,
      ),
    );
    if (value != null && mounted) setState(() => seconds = value);
  }

  void start(Routine value) {
    if (stage is! HevyTrain && stage is! HevyRoutine) return;
    seconds = value.restSeconds;
    sample = false;
    private = false;
    attached = false;
    active = true;
    offset = Duration.zero;
    clock
      ..reset()
      ..start();
    log = HevyWorkoutLog.start(value);
    go(const HevyWorkout());
  }

  Future<void> add() async {
    final move = await pick();
    if (move != null && mounted) {
      setState(() => log = log.add(move));
    }
  }

  void update(int index, List<WorkSet> sets) {
    final previous = log.entries[index].sets;
    final before = previous.where((set) => set.done).length;
    setState(() => log = log.update(index, sets, widget.session.mass));
    if (sets.where((set) => set.done).length > before) {
      restIndex = log.entries.indexWhere(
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
      (workout: log, hidden: hidden, duration: elapsed()),
    ]);
    active = false;
    clock.stop();
    private = hidden;
    root(const HevyProfile());
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(copy.saved)));
  }

  bool editingPreferences = false;

  Future<void> preferences() async {
    if (editingPreferences || stage is! HevyProfile) return;
    editingPreferences = true;
    final restoreFocus = preferencesFocus.hasFocus;
    final originContext = context;
    final gesture = Navigator.of(
      originContext,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    final original = widget.session;
    try {
      final result = await BaseAdaptiveSheetWidget.show<TrainingIntroduction>(
        context,
        child: BaseThemeWidget(
          data: BaseThemeWidget.of(context),
          child: MemberPreferencesWidget(initial: original),
        ),
      );
      if (mounted &&
          stage is HevyProfile &&
          result != null &&
          identical(widget.session, original)) {
        widget.onPreferences(result);
      }
    } finally {
      editingPreferences = false;
      if (restoreFocus) {
        void restore() {
          if (gesture.value) return;
          gesture.removeListener(restore);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                !originContext.mounted ||
                stage is! HevyProfile ||
                editingPreferences ||
                ModalRoute.of(originContext)?.isCurrent != true) {
              return;
            }
            preferencesFocus.requestFocus();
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
  }

  bool editingMeasurement = false;

  Future<void> measure() => measurementValue(null);

  Future<void> measurementValue(int? index) async {
    if (editingMeasurement || stage is! HevyMeasures) return;
    editingMeasurement = true;
    final session = widget.session;
    try {
      final value = index == null
          ? await showDialog<double>(
              context: context,
              builder: (_) => MemberMeasurementWidget(unit: session.mass),
            )
          : await BaseAdaptiveSheetWidget.show<double>(
              context,
              preferredHeight: 296,
              child: MemberMeasurementWidget(
                label: copy.measures[index],
                unit: session.length(HevyCopy.of(context).inch),
                centimeters: lengths[index],
              ),
            );
      if (!mounted ||
          stage is! HevyMeasures ||
          value == null ||
          !identical(widget.session, session)) {
        return;
      }
      setState(() {
        if (index == null) {
          weights = List.unmodifiable([...weights, value]);
        } else {
          lengths = List.unmodifiable([...lengths]..[index] = value);
        }
      });
    } finally {
      editingMeasurement = false;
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
    await measurementValue(index);
  }

  void plans() => go(const HevyPlans());
  @override
  Widget build(BuildContext context) {
    final language = copy;
    late final conversation = workoutConversation(language, comments);
    return BaseFlowWidget<HevyMember>(
      steps: [...history, stage],
      onBack: back,
      builder: (context, current) {
        final theme = BaseThemeWidget.of(context);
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
        final source = routineLibrary;
        final routine = source.selected;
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
        final session = widget.session;
        final unit = session.unit;
        final recording = log;
        late final workout = recording.display(session.mass);
        final index = plan.position;
        final rest = current is HevyRest ? workout.entries[restIndex] : null;

        final community = current is HevyFeed || current is HevyDiscover;
        return BaseScaffoldWidget(
          controller: current is HevyComments ? conversationScroll : null,
          minimum: EdgeInsets.fromLTRB(
            20,
            47,
            20,
            tab != null
                ? 0
                : current is HevyPlans || current is HevyConfirm
                ? 12
                : secondary
                ? 15
                : 32,
          ),
          bottomNavigationBar: community
              ? CommunityDockWidget(
                  onSelect: (index) =>
                      go(const [HevyFeed(), HevyTrain(), HevyProfile()][index]),
                )
              : tab == null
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
          header: BaseActionBarWidget(
            children: [
              if (current is HevyConfirm)
                const SizedBox(
                  width: 48,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GymIconWidget(Icons.star, size: 30),
                  ),
                )
              else if (current is HevyComments)
                Theme(
                  data: Theme.of(context).copyWith(
                    actionIconTheme: ActionIconThemeData(
                      backButtonIconBuilder: (context) =>
                          const BaseIconWidget(BaseIconData.back, size: 32),
                    ),
                  ),
                  child: BackButton(onPressed: back),
                )
              else if (!large)
                BackButton(onPressed: back),
              Expanded(
                child: JourneyTextWidget(
                  heading,
                  community
                      ? 29
                      : large
                      ? 26
                      : 20,
                  32,
                  bold: true,
                  center: !large,
                  tracking: -.8,
                ),
              ),
              switch (current) {
                HevyFeed() => IconButton(
                  tooltip: copy.search,
                  style: IconButton.styleFrom(
                    backgroundColor: CommunityPalette.of(context).surface,
                    minimumSize: const Size.square(48),
                  ),
                  onPressed: () => go(const HevyDiscover()),
                  icon: const BaseIconWidget(BaseIconData.search, size: 28),
                ),
                HevyDiscover() => const SizedBox.shrink(),
                HevyExplore() => IconButton(
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  tooltip: copy.search,
                  onPressed: () => setState(() => searching = !searching),
                  icon: const Icon(Icons.search),
                ),
                HevyComments() => IconButton(
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  tooltip: copy.like,
                  isSelected: liked,
                  onPressed: like,
                  icon: HevyLikeWidget(liked: liked),
                ),
                HevyTrain() || HevyMeasures() => IconButton(
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  tooltip: current is HevyTrain ? copy.create : copy.measure,
                  onPressed: current is HevyTrain
                      ? () => edit(source, create: true)
                      : measure,
                  icon: const Icon(Icons.add),
                ),
                HevyRoutine() => IconButton(
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  tooltip: routine is RoutineTemplate
                      ? copy.nameCopy
                      : copy.edit,
                  focusNode: routineEditFocus,
                  onPressed: () => edit(source),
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
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  focusNode: current is HevyProfile ? preferencesFocus : null,
                  tooltip: current is HevyRest
                      ? copy.edit
                      : title(const HevyUnits()),
                  onPressed: current is HevyRest ? configureRest : preferences,
                  icon: const GymAdjustmentsWidget(),
                ),
                HevyExercise() => IconButton(
                  color: theme.colors.contentPrimary,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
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
                  onPressed: current is HevyPremium ? closePremium : resume,
                ),
              },
            ],
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: current is HevyFeed
                    ? 10
                    : current is HevyPlans
                    ? 15
                    : current is HevyComments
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
                  count: conversation.length,
                  person: ana,
                  unit: unit,
                ),
                HevyDiscover() => DiscoveryWidget(
                  photos: photos,
                  search: search,
                  focus: discoveryFocus,
                  following: following,
                  person: person,
                  joined: joined,
                  group: group,
                ),
                HevyComments() => CommentsWidget(
                  comments: conversation,
                  image: photos?.welcome,
                  person: ana,
                  profile: profile,
                ),
                HevyTrain() => RoutineListWidget(
                  routines: [
                    Routine(title(const HevyRoutine()), Movement.upper),
                    Routine(copy.lower, Movement.lower),
                    ...source.items,
                  ],
                  onSelect: (value) => open(source, value),
                  start: () => active
                      ? go(const HevyWorkout())
                      : start(Routine(title(const HevyWorkout()), [])),
                  create: () => edit(source, create: true),
                  explore: () => go(const HevyExplore()),
                  style: style,
                  photos: photos,
                  active: active,
                ),
                HevyExplore() => ExploreWidget(
                  photos: photos,
                  onSelect: (value) => open(source, value),
                  filter: filter,
                  onChange: (value) => setState(() => filter = value),
                  search: searching ? query : null,
                ),
                HevyRoutine() => RoutineDetailsWidget(
                  photos: photos,
                  routine: routine,
                  user: widget.username,
                  unit: unit,
                  seconds: routine.restSeconds,
                  profile: profile,
                  rest: () => configureRoutineRest(source),
                  select: select,
                ),
                HevyWorkout() => WorkoutLedgerWidget(
                  workout: workout,
                  volume: recording.volume(session.mass),
                  unit: unit,
                  elapsed: elapsed,
                  onChange: (index, sets) {
                    if (mounted &&
                        stage is HevyWorkout &&
                        identical(recording, log) &&
                        identical(session, widget.session)) {
                      update(index, sets);
                    }
                  },
                ),
                HevyRest() => GymTimerWidget(
                  alignCountdown: true,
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
                  feedback: (
                    restart: copy.restartRest,
                    running: const MemberRestStatusWidget.running(),
                    paused: const MemberRestStatusWidget.paused(),
                    completed: const MemberRestStatusWidget.completed(),
                  ),
                ),
                HevyPublish() => PublicationWidget(
                  workout: workout,
                  photos: photos,
                  unit: unit,
                  duration: elapsed(),
                  volume: sample
                      ? session.mass.display(3240).round()
                      : recording.volume(session.mass),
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
                  session: widget.session,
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
          footer: switch (current) {
            HevyComments() => CommentComposerWidget(
              compact:
                  MediaQuery.sizeOf(context).height -
                      MediaQuery.viewInsetsOf(context).bottom <
                  510,
              input: input,
              focus: commentFocus,
              onSubmit: send,
            ),
            HevyRoutine() => BaseStepActionsWidget(
              fixed: true,
              primary: copy.start,
              style: style,
              onPressed: () {
                if (stage is HevyRoutine &&
                    source == routineLibrary &&
                    !editingRoutine) {
                  start(routine);
                }
              },
              secondary: copy.duplicate,
              onSecondary: () => duplicate(source),
            ),
            HevyWorkout() => BaseStepActionsWidget(
              fixed: true,
              primary: copy.add,
              style: style,
              onPressed: add,
            ),
            HevyRest() => BaseStepActionsWidget(
              fixed: true,
              primary: copy.skip,
              style: style,
              onPressed: resume,
            ),
            HevyPublish() => BaseStepActionsWidget(
              fixed: true,
              primary: private ? copy.save : copy.publish,
              style: style,
              onPressed: () => save(private),
              secondary: private ? copy.visibility : copy.save,
              onSecondary: () =>
                  private ? setState(() => private = false) : save(true),
            ),
            HevyMeasures() => BaseStepActionsWidget(
              fixed: true,
              primary: copy.measure,
              style: style,
              onPressed: measure,
            ),
            HevyQuestions() => BaseStepActionsWidget(
              fixed: true,
              primary: copy.viewPlans,
              style: style,
              onPressed: plans,
              secondary: copy.later,
              onSecondary: closePremium,
            ),
            HevyPlans() || HevyConfirm() => Column(
              mainAxisSize: MainAxisSize.min,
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
            _ => null,
          },
        );
      },
    );
  }
}

final class RoutineNameWidget extends StatefulWidget {
  const RoutineNameWidget({
    super.key,
    required this.initial,
    required this.label,
    required this.template,
    this.action,
  });
  final String initial, label;
  final bool template;
  final String? action;
  @override
  State<RoutineNameWidget> createState() => _RoutineNameWidgetState();
}

final class _RoutineNameWidgetState extends State<RoutineNameWidget> {
  late String value = widget.initial;
  bool closed = false;

  void close(String? result) {
    if (!mounted || closed || ModalRoute.of(context)?.isCurrent != true) return;
    closed = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        header: true,
        child: JourneyTextWidget(widget.label, 22, 30, bold: true),
      ),
      if (widget.template) ...[
        const SizedBox(height: 8),
        JourneyTextWidget(
          MemberCopy.of(context).templateHint,
          15,
          21,
          muted: true,
        ),
      ],
      const SizedBox(height: 14),
      TextFormField(
        decoration: InputDecoration(
          labelText: MemberCopy.of(context).routineName,
        ),
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) {
          if (value.isNotEmpty) close(value);
        },
        initialValue: value,
        autofocus: true,
        maxLength: 40,
        onChanged: (text) => setState(() => value = text.trim()),
      ),
      const SizedBox(height: 16),
      BasePressButtonWidget(
        onPressed: value.isEmpty ? null : () => close(value),
        child: Text(
          widget.action ?? MaterialLocalizations.of(context).saveButtonLabel,
        ),
      ),
      TextButton(
        onPressed: () => close(null),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ],
  );
}
