import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/concept_widget.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';

final class JourneyGroupWidget extends StatelessWidget {
  const JourneyGroupWidget({
    super.key,
    required this.concept,
    required this.onOpen,
  });
  final Concept concept;
  final void Function(Concept, JourneyStep) onOpen;

  static const steps = <JourneyStep>[
    Welcome(),
    Name(),
    Username(),
    Profile(4),
    Profile(5),
    Profile(6),
    Profile(7),
    Profile(8),
    Profile(9),
    Profile(10),
    Profile(11),
    Profile(12),
    Benefits(),
    Comparison(),
    Trial(),
  ];

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final titles = <String>[
      ...switch (concept) {
        MacroSecret() => [
          copy.welcome,
          copy.nameLabel,
          copy.userLabel,
          copy.birth,
          copy.gender,
          copy.goalTitle,
          copy.activity,
          copy.measureTitle,
          copy.tracking,
          copy.review,
          copy.log,
          copy.record,
        ],
        Fitness() => [
          copy.oneHabitAtATime,
          copy.whatIsYourName,
          copy.whereWillYouStart,
          copy.whatGetsInTheWay,
          copy.busyDaysCallForSimpleChoices,
          copy.whatDoYouWantToPractice,
          copy.doYouUsuallyPlanYourMeals,
          copy.wantToPlanYourWeekHere,
          copy.howActiveAreYouOutsideWorkouts,
          copy.checkYourDetails,
          copy.howManyDaysWillYouLog,
          copy.personalPlan,
        ],
        Camera() => [
          copy.startWithAPhoto,
          copy.whatIsYourGender,
          copy.trainingFrequencyTitle,
          copy.haveYouUsedAFoodDiary,
          copy.whatIsYourHeightAndWeight,
          copy.whatIsYourDateOfBirth,
          copy.whatDoYouWantToAchieve,
          copy.whatWeightDoYouWantToMaintain,
          copy.whatMakesLoggingHard,
          copy.doYouFollowADiet,
          copy.diarySettingsTitle,
          copy.checkBeforeSaving,
        ],
        Menu() => [
          copy.whatIsYourGoal,
          copy.whatIsYourActivityRoutine,
          copy.birth,
          copy.whatIsYourSex,
          copy.whatDoYouWeighToday,
          copy.howTallAreYou,
          copy.whatIsYourEatingStyle,
          copy.whatDoYouLikeToEat,
          copy.howManyMealsPerDay,
          copy.whenShouldWeReviewYourPlan,
          copy.wantReminders,
          copy.aDayYourWay,
        ],
      },
      concept.headline(copy),
      copy.comparison,
      copy.trial,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseSectionHeaderWidget(title: concept.title),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (index, label) in [
              (0, copy.onboardingFlow),
              (12, copy.subscriptionFlow),
            ])
              FilledButton.tonal(
                key: ValueKey('${concept.title}/start/$index'),
                onPressed: () => onOpen(concept, steps[index]),
                child: Text(label),
              ),
          ],
        ),
        ExpansionTile(
          key: PageStorageKey(concept.title),
          title: Text(copy.screenIndex),
          tilePadding: EdgeInsets.zero,
          children: [
            for (final (index, step) in steps.indexed)
              ListTile(
                key: ValueKey('${concept.title}/screen/$index'),
                leading: Text('${index + 1}'),
                title: Text(titles[index].replaceAll('\n', ' ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(concept, step),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
