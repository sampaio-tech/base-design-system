import 'fonts.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'concept_widget.dart';
import 'copy.dart';
import 'journey_widget.dart';
import 'meal_widget.dart';
import 'profile_widget.dart';

final class GuidedSetupWidget extends StatefulWidget {
  const GuidedSetupWidget({
    super.key,
    required this.initial,
    required this.onExit,
    required this.onComplete,
  });
  final int initial;
  final VoidCallback onExit, onComplete;
  @override
  State<GuidedSetupWidget> createState() => _GuidedSetupWidgetState();
}

final class _GuidedSetupWidgetState extends State<GuidedSetupWidget> {
  late int page = widget.initial;
  String name = 'Lucas';
  Map<int, Set<int>> choices = const {};
  Map<(int, int), String> edits = const {};
  Map<int, int> values = const {};
  Set<int> imperial = const {};
  Set<int> days = const {0, 1, 2, 3};
  int day = 12, month = 6, year = 1996, height = 175, weight = 70;
  bool metric = true;
  void previous() {
    if (page == 1) {
      widget.onExit();
    } else {
      setState(() => page--);
    }
  }

  void next() {
    if (page == 12) {
      widget.onComplete();
    } else {
      setState(() => page++);
    }
  }

  Future<void> revise(int index, String title, String value) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => RevisionWidget(title: title, value: value),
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
        '${copy.yourWeek}, $name',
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
        copy.whatWeightDoYouWantToMaintain,
        copy.slideTheRulerToChooseYourTarget,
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
      23 => (copy.diary, copy.diarySettingsTitle, copy.diarySettingsHint),
      24 => (
        copy.firstPhoto,
        copy.checkBeforeSaving,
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
      32 => (copy.setupMyFood, copy.whatDoYouLikeToEat, copy.frequentFoodsHint),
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
      35 => (
        copy.myPlan,
        copy.wantReminders,
        copy.chooseWhichNotificationsMatter,
      ),
      _ => (copy.myPlan, copy.aDayYourWay, copy.personalPlanHint),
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
      23 => copy.diarySettings,
      28 => (copy.genderOptions.split(';')..removeAt(2)).join(';'),
      32 => copy.foodChoices,
      35 => copy.reminderChoices,
      _ => '',
    };
    final hints = switch (number) {
      9 || 26 => copy.examples,
      15 => copy.trainingFrequencyHints,
      23 => copy.diarySettingHints,
      35 => copy.reminderHints,
      _ => '',
    };
    final selected =
        choices[page] ??
        switch (number) {
          3 => {0, 3, 4},
          4 || 6 || 23 => {0, 1},
          7 || 14 || 15 || 19 || 25 || 28 => {1},
          9 || 21 || 26 => {2},
          32 => {0, 2, 3, 5},
          35 => {1, 2},
          _ => {0},
        };
    final multiple = const [3, 4, 6, 23, 32, 35].contains(number);
    void select(int index) {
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
      8 || 35 => copy.notNow,
      24 => copy.logManually,
      _ => null,
    };
    final primary = switch (number) {
      1 || 13 => copy.start,
      5 => copy.illTryIt,
      8 => copy.useTheseDays,
      12 => copy.startMyWeek,
      24 => copy.photographMyPlate,
      36 => copy.openMyPlan,
      _ => copy.next,
    };
    final value =
        values[page] ??
        switch (number) {
          11 || 33 => 4,
          30 => 175,
          34 => 12,
          _ => 70,
        };
    final useImperial = imperial.contains(page);
    final note = switch (number) {
      2 => copy.youChooseWhichHabitsToTrack,
      8 =>
        days.length == 4
            ? copy.fourLunchesSelectedYouCanChangeDays
            : '${days.length} ${copy.days}',
      11 => value == 4 ? copy.weeklyGoalHint : '$value ${copy.days}',
      16 => copy.photoReviewHint,
      20 =>
        value == weight
            ? copy.theSelectedValueEqualsYourCurrentWeight
            : '$value kg',
      23 => copy.manualEntryIsAlwaysAvailable,
      25 => copy.goalEditingHint,
      29 => copy.weightHistoryHint,
      30 => value == 175 ? copy.heightConversion : '$value cm',
      34 => copy.youCanChangeMealTimesAndFoods,
      35 => copy.reminderPermissionHint,
      36 => copy.mealEditingHint,
      _ => null,
    };
    final items = switch (number) {
      10 => copy.personalDataLabels.split(';'),
      12 => [copy.goal, copy.setupPlanning, copy.setupHabit],
      24 => copy.sampleFoodNames.split(';'),
      33 || 36 => copy.mealNames.split(';').take(values[9] ?? 4).toList(),
      _ => const <String>[],
    };
    final times = ['07h30', '12h30', '16h00', '20h00', '21h00', '22h00'];
    final descriptions = switch (number) {
      10 => [name, copy.june, '175 cm', '70 kg'],
      12 => [
        copy.priorityChoices.split(';')[(choices[3] ?? {0}).firstOrNull ?? 0],
        days.length == 4
            ? copy.fourLunchesPerWeek
            : '${days.length} ${copy.days}',
        copy.habitChoices.split(';')[(choices[6] ?? {1}).lastOrNull ?? 1],
      ],
      24 => copy.photoPortions.split(';'),
      36 => copy.mealExamples.split(';'),
      _ => times,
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
      23 => [Icons.camera_alt, Icons.check_circle, Icons.directions_run],
      24 => [Icons.breakfast_dining, Icons.apple],
      33 || 36 => [
        Icons.local_cafe,
        Icons.rice_bowl,
        Icons.bakery_dining,
        Icons.egg,
        Icons.apple,
        Icons.local_drink,
      ],
      35 => [Icons.water_drop, Icons.local_cafe, Icons.rice_bowl],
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
      19 ||
      25 => [Icons.local_fire_department, Icons.track_changes, Icons.bolt],
      22 || 31 => [
        Icons.rice_bowl,
        Icons.egg,
        Icons.apple,
        Icons.lunch_dining,
        Icons.local_drink,
        Icons.grass,
      ],
      32 => [
        Icons.egg,
        Icons.lunch_dining,
        Icons.rice_bowl,
        Icons.apple,
        Icons.bakery_dining,
        Icons.local_drink,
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) previous();
      },
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.paddingOf(context).top.clamp(44, double.infinity),
            20,
            secondary == null ? 38 : 26,
          ),
          child: CustomScrollView(
            key: ValueKey(page),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (welcome) ...[
                      const SizedBox(height: 12),
                      JourneyTextWidget(concept.title, 24, 30, bold: true),
                      const SizedBox(height: 34),
                      const MealWidget(compact: false),
                      const SizedBox(height: 24),
                    ] else ...[
                      SetupProgressWidget(page: page, onPrevious: previous),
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
                        initialValue: name,
                        style: displayStyle(context, colors, 38),
                        onChanged: (value) => setState(() => name = value),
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
                    if (number == 24)
                      AspectRatio(
                        aspectRatio: 350 / 228,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: 350,
                              child: MealWidget(compact: false, plain: true),
                            ),
                          ),
                        ),
                      ),
                    if (number == 8 || number == 12)
                      WeekWidget(
                        title: copy.thisWeek,
                        days: days,
                        onSelect: (index) => setState(
                          () => days = days.contains(index)
                              ? ({...days}..remove(index))
                              : {...days, index},
                        ),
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
                                return label[0].toUpperCase() +
                                    label.substring(1);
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
                        selected: metric ? 0 : 1,
                        onChange: (index) =>
                            setState(() => metric = index == 0),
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
                              label: (v) => metric
                                  ? '$v cm'
                                  : '${(v / 2.54).toStringAsFixed(1)} in',
                              onChange: (value) => height = value,
                            ),
                          ),
                          Expanded(
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              start: 20,
                              end: 350,
                              value: weight,
                              label: (v) => metric
                                  ? '$v kg'
                                  : '${(v * 2.20462).toStringAsFixed(1)} lb',
                              onChange: (value) => weight = value,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (number == 29 || number == 30)
                      UnitWidget(
                        labels:
                            (number == 29 ? copy.weightUnits : copy.heightUnits)
                                .split(';'),
                        selected: useImperial ? 1 : 0,
                        onChange: (index) => setState(() {
                          if (index == 1) {
                            imperial = Set.unmodifiable({...imperial, page});
                          } else {
                            imperial = Set.unmodifiable(
                              {...imperial}..remove(page),
                            );
                          }
                        }),
                      ),
                    if (number == 33)
                      UnitWidget(
                        labels: const ['3', '4', '5', '6'],
                        selected: value - 3,
                        onChange: (index) => setState(
                          () => values = Map.unmodifiable({
                            ...values,
                            page: index + 3,
                          }),
                        ),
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
                          54,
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
                        unit: switch (number) {
                          11 => copy.days,
                          30 => useImperial ? 'in' : 'cm',
                          34 => copy.weeks,
                          _ => useImperial ? 'lb' : 'kg',
                        },
                        factor: useImperial
                            ? number == 30
                                  ? 1 / 2.54
                                  : 2.20462
                            : 1,
                        maximum: number == 11
                            ? 7
                            : number == 34
                            ? 52
                            : 300,
                        step: number == 34 ? 2 : 1,
                        onChange: (result) => setState(
                          () => values = Map.unmodifiable({
                            ...values,
                            page: result,
                          }),
                        ),
                      ),
                    if (const [22, 31, 32].contains(number))
                      ChoiceGridWidget(
                        labels: options.split(';'),
                        selected: selected,
                        multiple: multiple,
                        icons: icons,
                        onChange: select,
                      )
                    else if (options.isNotEmpty)
                      for (final (index, label)
                          in options.split(';').indexed) ...[
                        if (number == 23 || number == 35)
                          ProfileLineWidget(
                            title: label,
                            detail: hints.split(';')[index],
                            icon: icons[index],
                            active: selected.contains(index),
                            onTap: () => select(index),
                          )
                        else ...[
                          OptionWidget(
                            title: label,
                            multiple: multiple,
                            detail: hints.isEmpty
                                ? null
                                : hints.split(';')[index],
                            icon: icons[index],
                            selected: selected.contains(index),
                            onTap: () => select(index),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    for (final (index, item) in items.indexed)
                      ProfileLineWidget(
                        icon: icons[index],
                        title: number == 36
                            ? '${edits[(9, index)] ?? times[index]} · $item'
                            : item,
                        detail: edits[(page, index)] ?? descriptions[index],
                        onTap: () => revise(
                          index,
                          item,
                          edits[(page, index)] ?? descriptions[index],
                        ),
                      ),
                    if (number == 24)
                      Row(
                        children: [
                          Expanded(
                            child: JourneyTextWidget(
                              copy.estimatedTotal,
                              16,
                              23,
                            ),
                          ),
                          const JourneyTextWidget(
                            '360 kcal',
                            22,
                            28,
                            bold: true,
                          ),
                        ],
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
                  ],
                ),
              ),
              BaseStepActionsWidget(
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
                onPressed: number == 2 && name.trim().isEmpty ? null : next,
                secondary: secondary,
                onSecondary: welcome ? widget.onExit : next,
              ),
            ],
          ),
        ),
      ),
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
  });
  final String title;
  final Set<int> days;
  final ValueChanged<int> onSelect;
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
          Row(
            children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Semantics(
                    selected: days.contains(i),
                    button: true,
                    child: InkWell(
                      onTap: () => onSelect(i),
                      child: Column(
                        children: [
                          JourneyTextWidget(initials[(i + 1) % 7], 14, 20),
                          const SizedBox(height: 8),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: days.contains(i)
                                ? colors.contentPrimary
                                : colors.backgroundSecondary,
                            child: days.contains(i)
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: colors.contentInverse,
                                  )
                                : JourneyTextWidget('${i + 2}', 14, 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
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
