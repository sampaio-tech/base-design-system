import 'fonts.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'camera_setup_widget.dart';
import 'concept_widget.dart';
import 'copy.dart';
import 'fitness_choices_widget.dart';
import 'journey_widget.dart';
import 'lunch_plan.dart';
import 'meal_widget.dart';
import 'menu_measurement.dart';
import 'menu_setup_widget.dart';
import 'menu_routine.dart';
import 'menu_routine_widget.dart';
import 'profile_widget.dart';
import 'weight_selection.dart';

final class _FitnessName {
  const _FitnessName._(this.value);

  final String value;

  static _FitnessName? parse(String input) {
    final value = input.trim();
    return value.isEmpty ? null : _FitnessName._(value);
  }
}

final class GuidedSetupWidget extends StatefulWidget {
  const GuidedSetupWidget({
    super.key,
    required this.initial,
    required this.onExit,
    required this.onComplete,
    required this.onMenuPremium,
  });
  final int initial;
  final VoidCallback onExit;
  final ValueChanged<LunchPlan> onComplete;
  final ValueChanged<int?> onMenuPremium;
  @override
  State<GuidedSetupWidget> createState() => _GuidedSetupWidgetState();
}

final class _GuidedSetupWidgetState extends State<GuidedSetupWidget> {
  late List<int> history = [widget.initial];
  int get page => history.last;
  MealRoutine routine = const LocalMealRoutine.example();
  int? confirmedMealCount;
  late ReminderSelection reminderDraft = routine.reminders.selection;

  void decideReminders(ReminderDecision decision) {
    if (page != 11) return;
    routine = routine.update(reminders: decision);
    reminderDraft = decision.selection;
    next();
  }

  _FitnessName name = const _FitnessName._('Lucas');
  String? nameDraft;
  _FitnessName? get pendingName =>
      nameDraft == null ? name : _FitnessName.parse(nameDraft!);
  Map<int, Set<int>> choices = const {};
  Map<(int, int), String> edits = const {};
  Map<int, int> values = const {};
  MenuWeight? confirmedWeight;
  MenuHeight? confirmedHeight;
  MenuMeasurement? measurementDraft;
  late LunchPlan lunchDecision = widget.initial > 8 && widget.initial < 12
      ? const DeferredLunchPlan()
      : const PendingLunchPlan();
  late final LunchPlan sampleLunches = const LunchSelection.suggested()
      .confirm();
  LunchPlan get lunchPlan =>
      widget.initial == 12 && lunchDecision is PendingLunchPlan
      ? sampleLunches
      : lunchDecision;
  late LunchSelection lunchDraft = lunchPlan.draft;
  bool editingLunches = false;
  bool editingName = false;
  final nameReviewFocus = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );
  final lunchSummaryFocus = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );
  final lunchDayFocus = List.generate(7, (_) => FocusNode());

  @override
  void dispose() {
    nameReviewFocus.dispose();
    lunchSummaryFocus.dispose();
    for (final node in lunchDayFocus) {
      node.dispose();
    }
    super.dispose();
  }

  void chooseLunches(LunchPlan decision) {
    if (page != 8) return;
    lunchDecision = decision;
    lunchDraft = decision.draft;
    next();
  }

  Future<void> editLunches(BuildContext origin, [int? day]) async {
    if (editingLunches || page != 12) return;
    editingLunches = true;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      final draft = lunchPlan.draft;
      final result = await BaseAdaptiveSheetWidget.show<LunchPlan>(
        origin,
        preferredHeight: MediaQuery.sizeOf(origin).width < 388 ? 530 : 430,
        child: LunchEditorWidget(
          initial: day == null ? draft : draft.toggle(day),
        ),
      );
      if (!mounted || !origin.mounted || page != 12 || result == null) return;
      setState(() {
        lunchDecision = result;
        lunchDraft = result.draft;
      });
    } finally {
      editingLunches = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !origin.mounted || page != 12) return;
          if (ModalRoute.of(origin)?.isCurrent != true) return;
          final target = day == null
              ? lunchSummaryFocus.traversalDescendants.firstOrNull
              : lunchDayFocus[day];
          target?.requestFocus();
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

  int day = 12, month = 6, year = 1996, height = 175;
  WeightSelection weight = const WeightSelection.example();

  void advanceWeightStep(int expectedPage) {
    if (page != expectedPage || (page == 8 && !weight.matchesGoal)) return;
    next();
  }

  void confirmName() {
    final confirmed = pendingName;
    if (page != 2 || confirmed == null) return;
    name = confirmed;
    nameDraft = null;
    next();
  }

  void confirmMeasurement(int expectedPage, MenuMeasurement selection) {
    if (page != expectedPage) return;
    switch (measurementDraft ?? selection) {
      case final MenuWeight selectedWeight:
        confirmedWeight = selectedWeight;
      case final MenuHeight selectedHeight:
        confirmedHeight = selectedHeight;
    }
    measurementDraft = null;
    next();
  }

  void previous() {
    measurementDraft = null;
    if (page == 2 && Concept.of(context) is Fitness) nameDraft = null;
    if (page == 11 && Concept.of(context) is Menu) {
      reminderDraft = routine.reminders.selection;
    }
    if (page == 8 && Concept.of(context) is Fitness) {
      lunchDraft = lunchPlan.draft;
    }
    if (page == 1) {
      widget.onExit();
    } else {
      setState(
        () => history = history.length > 1
            ? history.sublist(0, history.length - 1)
            : [page - 1],
      );
    }
  }

  void next() {
    if (page == 12) {
      widget.onComplete(lunchDecision);
    } else {
      setState(() => history = [...history, page + 1]);
    }
  }

  Future<void> reviseName(BuildContext origin, String title) async {
    if (editingName || page != 10) return;
    editingName = true;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      final result = await BaseAdaptiveSheetWidget.show<String>(
        origin,
        preferredHeight: 288,
        child: RevisionWidget(title: title, value: name.value),
      );
      if (!mounted || !origin.mounted || page != 10 || result == null) return;
      final confirmed = _FitnessName.parse(result);
      if (confirmed != null) setState(() => name = confirmed);
    } finally {
      editingName = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !origin.mounted || page != 10 || editingName) return;
          if (ModalRoute.of(origin)?.isCurrent != true) return;
          nameReviewFocus.traversalDescendants.firstOrNull?.requestFocus();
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

  Future<void> revise(int index, String title, String value) async {
    final result = await BaseAdaptiveSheetWidget.show<String>(
      context,
      preferredHeight: 288,
      child: RevisionWidget(title: title, value: value),
    );
    if (mounted && result != null && result.trim().isNotEmpty) {
      setState(
        () =>
            edits = Map.unmodifiable({...edits, (page, index): result.trim()}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseFlowWidget<int>(
      steps: history,
      onBack: previous,
      builder: (context, page) {
        final copy = JourneyCopy.of(context);
        final colors = BaseThemeWidget.of(context).colors;
        final concept = Concept.of(context);
        final fitness = concept is Fitness;
        final camera = concept is Camera;
        final number =
            page +
            (fitness
                ? 0
                : camera
                ? 12
                : 24);
        if (concept is Menu && (page == 11 || page == 12)) {
          return MenuRoutineWidget(
            page: page,
            routine: routine,
            draft: reminderDraft,
            onPrevious: previous,
            onToggle: (index) =>
                setState(() => reminderDraft = reminderDraft.toggle(index)),
            onDecision: decideReminders,
            onSave: (meal) =>
                setState(() => routine = routine.update(meal: meal)),
            onPremium: () {
              if (this.page != 12) return;
              widget.onMenuPremium(confirmedMealCount);
            },
            onFinish: widget.onExit,
          );
        }
        final welcome = number == 1 || number == 13;
        final (section, title, detail) = switch (number) {
          1 => ('', copy.oneHabitAtATime, copy.weeklyHabitHint),
          2 => (
            copy.aboutYou,
            copy.whatIsYourName,
            copy.wellUseYourFirstNameToPersonalize,
          ),
          3 => (
            copy.setupGoals,
            copy.whereWillYouStart,
            copy.chooseUpToThreePriorities,
          ),
          4 => (
            copy.habits,
            copy.whatGetsInTheWay,
            copy.selectEverythingThatAffectsYourRoutine,
          ),
          5 => (
            copy.habits,
            copy.busyDaysCallForSimpleChoices,
            copy.lunchPlanningHint,
          ),
          6 => (
            copy.yourWeek,
            copy.whatDoYouWantToPractice,
            copy.chooseHabitsToAddToYourList,
          ),
          7 => (
            copy.setupPlanning,
            copy.doYouUsuallyPlanYourMeals,
            copy.thinkOfTheLastFourWeeks,
          ),
          8 => (
            copy.setupPlanning,
            copy.wantToPlanYourWeekHere,
            copy.chooseWhichDaysToPlanLunch,
          ),
          9 => (
            copy.profile,
            copy.howActiveAreYouOutsideWorkouts,
            copy.considerYourCommuteAndWork,
          ),
          10 => (
            copy.profile,
            copy.checkYourDetails,
            copy.theseDetailsHelpSetUpYourProfile,
          ),
          11 => (copy.yourWeek, copy.howManyDaysWillYouLog, copy.frequencyHint),
          12 => (
            copy.personalPlan,
            '${copy.yourWeek}, ${name.value}',
            copy.hereIsWhatYouChoseToTrack,
          ),
          13 => ('', copy.startWithAPhoto, copy.photoWelcomeHint),
          14 => (
            copy.profile,
            copy.whatIsYourGender,
            copy.chooseAnOptionForYourProfile,
          ),
          15 => (
            copy.routine,
            copy.trainingFrequencyTitle,
            copy.thinkOfATypicalWeek,
          ),
          16 => (
            copy.yourHistory,
            copy.haveYouUsedAFoodDiary,
            copy.weCanTailorYourFirstTips,
          ),
          17 => (
            copy.profile,
            copy.whatIsYourHeightAndWeight,
            copy.chooseYourPreferredUnits,
          ),
          18 => (
            copy.profile,
            copy.whatIsYourDateOfBirth,
            copy.adjustTheColumnsToChooseADate,
          ),
          19 => (
            copy.yourFocus,
            copy.whatDoYouWantToAchieve,
            copy.chooseYourMainGoal,
          ),
          20 => (
            copy.yourFocus,
            copy.weightTitle(weight.goal),
            copy.weightDescription(weight),
          ),
          21 => (
            copy.routine,
            copy.whatMakesLoggingHard,
            copy.chooseTheMainChallenge,
          ),
          22 => (
            copy.preferences,
            copy.doYouFollowADiet,
            copy.chooseTheClosestMatchToYourDiet,
          ),
          23 => (copy.diary, copy.cameraDiaryTitle, copy.diarySettingsHint),
          24 => (
            copy.firstPhoto,
            copy.reviewPortions,
            copy.sampleMealDescription,
          ),
          25 => (
            copy.myProfile,
            copy.whatIsYourGoal,
            copy.startWithWhatYouWantToTrack,
          ),
          26 => (
            copy.myProfile,
            copy.whatIsYourActivityRoutine,
            copy.includeStandingAndCommuting,
          ),
          27 => (copy.myProfile, copy.birth, copy.chooseYourDateOfBirth),
          28 => (copy.myProfile, copy.whatIsYourSex, copy.answeringIsOptional),
          29 => (
            copy.myProfile,
            copy.whatDoYouWeighToday,
            copy.useYourMostRecentMeasurement,
          ),
          30 => (
            copy.myProfile,
            copy.howTallAreYou,
            copy.chooseAUnitAndAdjustTheRuler,
          ),
          31 => (
            copy.setupMyFood,
            copy.whatIsYourEatingStyle,
            copy.chooseTheStyleThatFitsYourRoutine,
          ),
          32 => (
            copy.setupMyFood,
            copy.whatDoYouLikeToEat,
            copy.frequentFoodsHint,
          ),
          33 => (
            copy.setupMyFood,
            copy.howManyMealsPerDay,
            copy.adjustTheTimeForEachMeal,
          ),
          34 => (
            copy.myPlan,
            copy.whenShouldWeReviewYourPlan,
            copy.chooseWhenToReviewYourChoices,
          ),
          _ => throw StateError('Unexpected setup page $page'),
        };
        final options = switch (number) {
          3 => copy.priorityChoices,
          4 => copy.obstacleChoices,
          6 => copy.habitChoices,
          7 => copy.planningFrequencyChoices,
          9 || 26 => copy.levels,
          14 => copy.genderOptions,
          15 => copy.workoutFrequencyOptions,
          16 => copy.foodDiaryExperienceChoices,
          19 || 25 => copy.goals,
          21 => copy.loggingObstacleChoices,
          22 || 31 => copy.dietaryChoices,
          28 => (copy.genderOptions.split(';')..removeAt(2)).join(';'),
          32 => copy.foodChoices,
          _ => '',
        };
        final hints = switch (number) {
          9 || 26 => copy.examples,
          15 => copy.trainingFrequencyHints,
          _ => '',
        };
        final selected =
            choices[page] ??
            switch (number) {
              3 => {0, 3, 4},
              4 || 6 || 23 => {0, 1},
              7 || 14 || 15 || 25 || 28 => {1},
              19 => {weight.goal.index},
              9 || 21 || 26 => {2},
              32 => {0, 2, 3, 5},
              _ => {0},
            };
        final multiple = const [3, 4, 6, 23, 32].contains(number);
        void select(int index) {
          if (number == 19) {
            setState(() => weight = weight.withGoal(WeightGoal.options[index]));
            return;
          }
          final result = multiple ? {...selected} : <int>{};
          if (!result.remove(index)) {
            if (number == 3 && result.length >= 3) {
              return;
            }
            if (number == 4) {
              if (index == 4) {
                result.clear();
              } else {
                result.remove(4);
              }
            }
            result.add(index);
          }
          setState(
            () => choices = Map.unmodifiable({
              ...choices,
              page: Set<int>.unmodifiable(result),
            }),
          );
        }

        final secondary = switch (number) {
          1 || 13 => copy.account,
          8 => copy.notNow,
          24 => copy.manualHelp,
          _ => null,
        };
        final primary = switch (number) {
          1 || 13 => copy.start,
          5 => copy.illTryIt,
          8 => copy.useTheseDays,
          12 => copy.startMyWeek,
          24 => copy.viewPlans,
          _ => copy.next,
        };
        final measurement = switch ((number, measurementDraft)) {
          (29, final MenuWeight draft) => draft,
          (30, final MenuHeight draft) => draft,
          (29, _) => confirmedWeight ?? const MenuWeight(),
          (30, _) => confirmedHeight ?? const MenuHeight(),
          _ => null,
        };
        final value =
            measurement?.amount ??
            values[page] ??
            switch (number) {
              11 => 4,
              20 => weight.position,
              34 => routine.weeks,
              _ => 70,
            };
        final useImperial = measurement?.imperial ?? false;
        String measurementAt(double position) => measurement is MenuHeight
            ? copy.imperialHeight(position.toInt())
            : copy.measurementDecimal(MenuWeight.pounds(position.toInt()), 1);
        String measurementTick(double position) => measurement is MenuHeight
            ? copy.imperialHeight(position.toInt(), compact: true)
            : measurementAt(position);

        String weightAt(double position) => weight.display(
          WeightSelection.kilogramsAt(position.toInt()),
          portuguese: copy.portuguese,
        );
        double weightSize() {
          if (number != 20 && !useImperial) return 54;
          final label = TextPainter(
            text: TextSpan(
              text: useImperial
                  ? measurementAt(value.toDouble())
                  : weightAt(weight.position.toDouble()),
              style: displayStyle(context, colors, 54),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final available = (MediaQuery.sizeOf(context).width - 40) / 2;
          final ratio = available / label.width;
          label.dispose();
          return ratio < 1 ? 54 * ratio - .5 : 54;
        }

        final note = switch (number) {
          2 => copy.youChooseWhichHabitsToTrack,
          8 =>
            lunchDraft.days.length == 4
                ? copy.fourLunchesSelectedYouCanChangeDays
                : copy.lunchSummary(lunchDraft.days.length),
          11 => value == 4 ? copy.weeklyGoalHint : '$value ${copy.days}',
          16 => copy.photoReviewHint,
          20 => copy.weightNote(weight),
          29 => copy.weightSessionHint(confirmedWeight),
          30 => copy.heightConversion(value),
          34 => copy.youCanChangeMealTimesAndFoods,
          _ => null,
        };
        final items = switch (number) {
          10 => copy.personalDataLabels.split(';'),
          12 => [copy.goal, copy.setupPlanning, copy.setupHabit],
          24 => copy.sampleFoodNames.split(';'),
          33 => copy.mealNames.split(';').take(routine.count).toList(),
          _ => const <String>[],
        };
        final descriptions = switch (number) {
          10 => [name.value, copy.june, '175 cm', '70 kg'],
          12 => [
            copy.priorityChoices.split(';')[(choices[3] ?? {0}).firstOrNull ??
                0],
            copy.lunchSummary(lunchPlan.days.length),
            copy.habitChoices.split(';')[(choices[6] ?? {1}).lastOrNull ?? 1],
          ],
          24 => copy.photoPortions.split(';'),
          _ => const <String>[],
        };
        final icons = switch (number) {
          4 => [
            Icons.bolt,
            Icons.description,
            Icons.schedule,
            Icons.track_changes,
            Icons.check_circle,
          ],
          6 => [
            Icons.rice_bowl,
            Icons.water_drop,
            Icons.apple,
            Icons.directions_run,
          ],
          7 => [
            Icons.description,
            Icons.local_cafe,
            Icons.rice_bowl,
            Icons.check_circle,
          ],
          8 => [Icons.rice_bowl],
          10 => [
            Icons.description,
            Icons.favorite,
            Icons.monitor_heart,
            Icons.track_changes,
          ],
          12 => [Icons.track_changes, Icons.rice_bowl, Icons.water_drop],
          15 => [Icons.description, Icons.directions_run, Icons.bolt],
          16 => [Icons.description, Icons.bar_chart],
          21 => [
            Icons.bolt,
            Icons.rice_bowl,
            Icons.description,
            Icons.track_changes,
          ],
          3 => [
            Icons.track_changes,
            Icons.local_fire_department,
            Icons.bolt,
            Icons.rice_bowl,
            Icons.water_drop,
          ],
          9 || 26 => [
            Icons.description,
            Icons.directions_run,
            Icons.monitor_heart,
            Icons.bolt,
          ],
          14 ||
          28 => [Icons.favorite, Icons.favorite, Icons.star, Icons.description],
          19 => [Icons.local_fire_department, Icons.track_changes, Icons.bolt],
          22 || 31 => [
            Icons.rice_bowl,
            Icons.egg,
            Icons.apple,
            Icons.lunch_dining,
            Icons.local_drink,
            Icons.grass,
          ],
          _ => [
            Icons.description,
            Icons.water_drop,
            Icons.track_changes,
            Icons.directions_run,
            Icons.check_circle,
            Icons.bar_chart,
          ],
        };
        if (concept is Menu && (page == 1 || page == 8 || page == 9)) {
          return MenuSetupWidget(
            page: page,
            section: section,
            title: title,
            description: detail,
            labels: page == 9 ? items : options.split(';'),
            selected: selected,
            onSelect: select,
            onPrevious: previous,
            onNext: () {
              if (this.page != page) return;
              if (page == 9) confirmedMealCount = routine.count;
              next();
            },
            times: [
              for (final (index, _) in items.indexed) routine.meals[index].time,
            ],
            onCount: (count) =>
                setState(() => routine = routine.update(count: count)),
            onTime: (index, time) {
              final minutes = RoutineMeal.parse(time);
              if (minutes == null) return;
              final meal = ScheduledMeal(
                index,
                minutes,
                routine.meals[index].food,
              );
              setState(() => routine = routine.update(meal: meal));
            },
          );
        }
        if (concept is Camera && (page == 1 || page == 11 || page == 12)) {
          return CameraSetupWidget(
            page: page,
            concept: concept,
            section: section,
            title: title,
            description: detail,
            primary: primary,
            secondary: secondary,
            selected: selected,
            onToggle: select,
            onPrevious: previous,
            onNext: next,
            onExit: widget.onExit,
            portions: [
              for (final (index, item) in items.indexed)
                (
                  name: item,
                  amount: edits[(page, index)] ?? descriptions[index],
                ),
            ],
            onEdit: revise,
          );
        }
        if (fitness && (page == 3 || page == 4 || page == 6)) {
          return FitnessChoicesWidget(
            page: page,
            section: section,
            title: title,
            description: detail,
            labels: options.split(';'),
            symbols: icons,
            selected: selected,
            onSelect: select,
            onPrevious: previous,
            onNext: next,
          );
        }
        return BaseScaffoldWidget(
          minimum: EdgeInsets.fromLTRB(
            20,
            44,
            20,
            MediaQuery.viewInsetsOf(context).bottom > 0
                ? 8
                : secondary == null
                ? 38
                : 26,
          ),
          header: welcome
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    JourneyTextWidget(concept.title, 24, 30, bold: true),
                  ],
                )
              : SetupProgressWidget(page: page, onPrevious: previous),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (welcome) ...[
                const SizedBox(height: 34),
                const MealWidget(compact: false),
                const SizedBox(height: 24),
              ] else ...[
                const SizedBox(height: 8),
                JourneyTextWidget(section, 14, 20, muted: true),
                const SizedBox(height: 19),
              ],
              if (const [3, 20, 29, 34].contains(number))
                CompactQuestionWidget(title)
              else
                JourneyTextWidget(
                  title,
                  welcome ? 38 : 32,
                  welcome ? 40 : 36,
                  bold: true,
                ),
              const SizedBox(height: 12),
              JourneyTextWidget(detail, 16, 23, muted: true),
              const SizedBox(height: 25),
              if (number == 2) const SizedBox(height: 14),
              if (number == 2)
                TextFormField(
                  decoration: InputDecoration(
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        width: 2,
                        color: colors.contentPrimary,
                      ),
                    ),
                  ),
                  key: ObjectKey(name),
                  initialValue: nameDraft ?? name.value,
                  style: displayStyle(context, colors, 38),
                  onChanged: (value) => setState(() => nameDraft = value),
                ),
              if (number == 5) ...[
                const MealWidget(compact: false, planning: true),
                const SizedBox(height: 22),
                JourneyTextWidget(
                  copy.youCanStartWithJustOneMeal,
                  16,
                  23,
                  muted: true,
                ),
              ],
              if (number == 8 || number == 12)
                WeekWidget(
                  title: copy.thisWeek,
                  days: number == 8 ? lunchDraft.days : lunchPlan.days,
                  dayFocus: number == 12 ? lunchDayFocus : null,
                  onSelect: (index) {
                    if (number == 12) {
                      editLunches(context, index);
                    } else {
                      setState(() => lunchDraft = lunchDraft.toggle(index));
                    }
                  },
                ),
              if (number == 18 || number == 27) ...[
                const SizedBox(height: 6),
                BaseWheelGroupWidget(
                  children: [
                    Expanded(
                      flex: 3,
                      child: BaseValueWheelWidget(
                        style: wheelStyle(context),
                        key: ValueKey((month, year)),
                        start: 1,
                        end: DateUtils.getDaysInMonth(year, month),
                        value: day,
                        onChange: (value) => day = value,
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: BaseValueWheelWidget(
                        style: wheelStyle(context),
                        start: 1,
                        end: 12,
                        value: month,
                        label: (value) {
                          final label = MaterialLocalizations.of(context)
                              .formatMonthYear(DateTime(2000, value))
                              .split(' ')
                              .first;
                          return label[0].toUpperCase() + label.substring(1);
                        },
                        onChange: (value) => setState(() {
                          month = value;
                          day = day.clamp(
                            1,
                            DateUtils.getDaysInMonth(year, month),
                          );
                        }),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: BaseValueWheelWidget(
                        style: wheelStyle(context),
                        start: 1900,
                        end: DateTime.now().year,
                        value: year,
                        onChange: (value) => setState(() {
                          year = value;
                          day = day.clamp(
                            1,
                            DateUtils.getDaysInMonth(year, month),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ],
              if (number == 17) ...[
                UnitWidget(
                  labels: [copy.metric, 'Imperial'],
                  selected: weight.metric ? 0 : 1,
                  onChange: (index) =>
                      setState(() => weight = weight.withMetric(index == 0)),
                ),
                const SizedBox(height: 24),
                BaseWheelGroupWidget(
                  children: [
                    Expanded(
                      child: BaseValueWheelWidget(
                        style: wheelStyle(context),
                        start: 60,
                        end: 250,
                        value: height,
                        label: (v) => weight.metric
                            ? '$v cm'
                            : '${(v / 2.54).toStringAsFixed(1)} in',
                        onChange: (value) => height = value,
                      ),
                    ),
                    Expanded(
                      child: BaseValueWheelWidget(
                        style: wheelStyle(context),
                        start: WeightSelection.minimum,
                        end: WeightSelection.maximum,
                        value: weight.reference,
                        label: (value) => copy.weightLabel(weight, value),
                        onChange: (value) =>
                            weight = weight.withReference(value),
                      ),
                    ),
                  ],
                ),
              ],
              if (measurement != null)
                UnitWidget(
                  labels: (number == 29 ? copy.weightUnits : copy.heightUnits)
                      .split(';'),
                  selected: useImperial ? 1 : 0,
                  onChange: (index) => setState(() {
                    measurementDraft = measurement.update(imperial: index == 1);
                  }),
                ),
              if (const [11, 20, 29, 30, 34].contains(number))
                BaseRulerWidget(
                  layout: number == 29 || number == 30
                      ? const BaseUnitRulerLayout()
                      : const BaseStandaloneRulerLayout(),
                  activeColor: Concept.of(context) is Fitness
                      ? Colors.green
                      : Concept.of(context) is Camera
                      ? Colors.deepPurpleAccent
                      : Colors.orange,
                  valueStyle: displayStyle(
                    context,
                    colors,
                    weightSize(),
                  ).copyWith(height: 64 / 54),
                  unitStyle: displayStyle(
                    context,
                    colors,
                    22,
                  ).copyWith(height: 28 / 22),
                  tickStyle: TextStyle(
                    fontFamily: BaseThemeWidget.of(
                      context,
                    ).typography.familyFor(BaseTextRole.labelMedium),
                    fontFamilyFallback: const ['Inter'],
                    color: colors.contentPrimary,
                    fontSize: 14,
                    height: 22 / 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w500,
                  ),
                  value: value,
                  formatValue: useImperial
                      ? measurementAt
                      : number == 20
                      ? weightAt
                      : null,
                  formatTick: useImperial
                      ? measurementTick
                      : number == 20
                      ? weightAt
                      : null,
                  unit: switch (number) {
                    20 => weight.unit,
                    11 => copy.days,
                    30 => useImperial ? copy.inchUnit : 'cm',
                    34 => copy.weeks,
                    _ => useImperial ? 'lb' : 'kg',
                  },
                  factor: 1,
                  maximum: number == 20
                      ? WeightSelection.rulerPositions
                      : number == 11
                      ? 7
                      : number == 34
                      ? 52
                      : 300,
                  step: number == 34 ? 2 : 1,
                  onChange: (result) => setState(() {
                    if (measurement != null) {
                      measurementDraft = measurement.update(amount: result);
                    } else if (number == 20) {
                      weight = weight.moveTo(result);
                    } else if (number == 34) {
                      routine = routine.update(weeks: result);
                    } else {
                      values = Map.unmodifiable({...values, page: result});
                    }
                  }),
                ),
              if (const [22, 31].contains(number))
                ChoiceGridWidget(
                  labels: options.split(';'),
                  selected: selected,
                  multiple: multiple,
                  icons: icons,
                  onChange: select,
                )
              else if (options.isNotEmpty)
                for (final (index, label) in options.split(';').indexed) ...[
                  OptionWidget(
                    title: label,
                    multiple: multiple,
                    detail: hints.isEmpty ? null : hints.split(';')[index],
                    icon: icons[index],
                    selected: selected.contains(index),
                    onTap: () => select(index),
                  ),
                  const SizedBox(height: 10),
                ],
              for (final (index, item) in items.indexed)
                if (number == 10 && index == 0)
                  Focus(
                    focusNode: nameReviewFocus,
                    child: ProfileLineWidget(
                      icon: icons[index],
                      title: item,
                      detail: name.value,
                      onTap: () => reviseName(context, item),
                    ),
                  )
                else if (number == 12 && index == 1)
                  Focus(
                    focusNode: lunchSummaryFocus,
                    child: ProfileLineWidget(
                      icon: icons[index],
                      title: item,
                      detail: descriptions[index],
                      onTap: () => editLunches(context),
                    ),
                  )
                else
                  ProfileLineWidget(
                    icon: icons[index],
                    title: item,
                    detail: edits[(page, index)] ?? descriptions[index],
                    onTap: () => revise(
                      index,
                      item,
                      edits[(page, index)] ?? descriptions[index],
                    ),
                  ),
              if (note != null)
                ProfileNoteWidget(
                  text: note,
                  icon: switch (number) {
                    20 => Icons.track_changes,
                    29 => Icons.bar_chart,
                    _ => Icons.description,
                  },
                ),
              if (number == 20 &&
                  (weight.goal is! MaintainWeight || !weight.matchesGoal))
                TextButton(
                  onPressed: previous,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: CameraAppearance.theme(
                      context,
                    ).colors.accent,
                  ),
                  child: Text(copy.reviewWeightGoal),
                ),
            ],
          ),
          footer: BaseStepActionsWidget(
            fixed: true,
            style: primaryActionStyle(
              context,
              const TextStyle(
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: ['Inter'],
                fontSize: 18,
              ),
            ),
            secondaryStyle: TextStyle(
              fontFamily: 'UberMoveText-Medium',
              fontSize: 15,
              decoration: TextDecoration.underline,
              color: colors.contentPrimary,
            ),
            primary: primary,
            onPressed: switch (number) {
              2 => pendingName == null ? null : confirmName,
              29 || 30 => () => confirmMeasurement(page, measurement!),
              20 when !weight.matchesGoal => null,
              19 || 20 => () => advanceWeightStep(page),
              8 when lunchDraft.days.isEmpty => null,
              8 => () => chooseLunches(lunchDraft.confirm()),
              _ => next,
            },
            secondary: secondary,
            onSecondary: number == 8
                ? () => chooseLunches(const DeferredLunchPlan())
                : welcome
                ? widget.onExit
                : next,
          ),
        );
      },
    );
  }
}

final class UnitWidget extends StatelessWidget {
  const UnitWidget({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChange,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) => BaseUnitSelectorWidget<int>(
    options: [
      for (final (index, label) in labels.indexed) (value: index, label: label),
    ],
    selected: selected,
    onChange: onChange,
    style: const TextStyle(fontFamily: 'UberMoveText-Medium'),
  );
}

final class WeekWidget extends StatelessWidget {
  const WeekWidget({
    super.key,
    required this.title,
    required this.days,
    required this.onSelect,
    this.dayFocus,
  });
  final String title;
  final Set<int> days;
  final ValueChanged<int> onSelect;
  final List<FocusNode>? dayFocus;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final initials = MaterialLocalizations.of(context).narrowWeekdays;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 6),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: JourneyTextWidget(title, 16, 22)),
                const Icon(Icons.calendar_month, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 7 * 48 ? 7 : 4;
              return Column(
                children: [
                  for (int start = 0; start < 7; start += columns)
                    Row(
                      children: [
                        for (int i = start; i < start + columns && i < 7; i++)
                          Expanded(
                            child: LunchDayWidget(
                              index: i,
                              initial: initials[(i + 1) % 7],
                              selected: days.contains(i),
                              onTap: () => onSelect(i),
                              focusNode: dayFocus?[i],
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

final class LunchDayWidget extends StatelessWidget {
  const LunchDayWidget({
    super.key,
    required this.index,
    required this.initial,
    required this.selected,
    required this.onTap,
    this.focusNode,
  });

  final int index;
  final String initial;
  final bool selected;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      container: true,
      label: JourneyCopy.of(context).lunchDay(index),
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        focusNode: focusNode,
        child: ExcludeSemantics(
          child: Column(
            children: [
              JourneyTextWidget(initial, 14, 20),
              const SizedBox(height: 8),
              CircleAvatar(
                radius: 18,
                backgroundColor: selected
                    ? colors.contentPrimary
                    : colors.backgroundSecondary,
                child: selected
                    ? Icon(Icons.check, size: 16, color: colors.contentInverse)
                    : JourneyTextWidget('${index + 2}', 14, 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class LunchEditorWidget extends StatefulWidget {
  const LunchEditorWidget({super.key, required this.initial});

  final LunchSelection initial;

  @override
  State<LunchEditorWidget> createState() => _LunchEditorWidgetState();
}

final class _LunchEditorWidgetState extends State<LunchEditorWidget> {
  late LunchSelection draft = widget.initial;
  bool closing = false;

  void finish(LunchPlan? result) {
    if (closing || ModalRoute.of(context)?.isCurrent != true) return;
    closing = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: JourneyTextWidget(copy.planLunches, 24, 30, bold: true),
        ),
        const SizedBox(height: 16),
        WeekWidget(
          title: copy.thisWeek,
          days: draft.days,
          onSelect: (day) => setState(() => draft = draft.toggle(day)),
        ),
        const SizedBox(height: 16),
        JourneyTextWidget(copy.lunchSummary(draft.days.length), 16, 22),
        BaseStepActionsWidget(
          fixed: true,
          style: primaryActionStyle(
            context,
            const TextStyle(
              fontFamily: 'UberMoveText-Medium',
              fontFamilyFallback: ['Inter'],
              fontSize: 18,
            ),
          ),
          primary: draft.days.isEmpty ? copy.deferLunches : copy.saveLunchDays,
          onPressed: () => finish(draft.confirm()),
          secondary: copy.cancelLunchEdit,
          onSecondary: () => finish(null),
        ),
      ],
    );
  }
}

final class ChoiceGridWidget extends StatelessWidget {
  const ChoiceGridWidget({
    super.key,
    required this.labels,
    required this.selected,
    required this.icons,
    required this.onChange,
    required this.multiple,
  });
  final List<String> labels;
  final List<IconData> icons;
  final Set<int> selected;
  final ValueChanged<int> onChange;
  final bool multiple;
  @override
  Widget build(BuildContext context) => BaseChoiceGridWidget<int>(
    choices: [
      for (final (index, label) in labels.indexed)
        BaseIconChoice(
          value: index,
          label: JourneyTextWidget(label, 16, 22),
          leading: ProfileIconWidget(icons[index], size: 40),
        ),
    ],
    selected: selected,
    onChange: onChange,
    multiple: multiple,
  );
}

final class CompactQuestionWidget extends StatelessWidget {
  const CompactQuestionWidget(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const size = 32.0;
      final scaler = MediaQuery.textScalerOf(context);
      final measurement = TextPainter(
        text: TextSpan(
          text: text,
          style: displayStyle(
            context,
            BaseThemeWidget.of(context).colors,
            size,
          ),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final width = measurement.width;
      measurement.dispose();
      final ratio = constraints.maxWidth / width;
      final fit = scaler.scale(size) <= size && ratio < 1 && ratio >= .93;
      return JourneyTextWidget(
        text,
        fit ? size * ratio - .15 : size,
        36,
        bold: true,
      );
    },
  );
}
