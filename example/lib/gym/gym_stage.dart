import 'package:flutter/material.dart';

@immutable
sealed class GymStage {
  const GymStage();
  static const order = <GymStage>[
    GymWelcome(),
    GymGoal(),
    GymChallenge(),
    GymMuscles(),
    GymExperience(),
    GymEquipment(),
    GymSchedule(),
    GymSummary(),
    GymReminders(),
    GymHome(),
    GymPrograms(),
    GymDay(),
    GymCatalog(),
    GymExercise(),
    GymRest(),
    GymFatigue(),
    GymMuscle(),
    GymWorkoutSummary(),
    GymProgress(),
    GymMeasurements(),
    GymAccount(),
    GymPremium(),
    GymCompare(),
    GymOffer(),
  ];
  int get position =>
      order.indexWhere((item) => item.runtimeType == runtimeType);
  GymStage get previous => order[position - 1];
  GymStage get next => order[position + 1];
}

final class GymWelcome extends GymStage {
  const GymWelcome();
}

sealed class GymQuestion extends GymStage {
  const GymQuestion();
  static const questions = <GymQuestion>[
    GymGoal(),
    GymChallenge(),
    GymMuscles(),
    GymExperience(),
    GymEquipment(),
  ];
  int get optionGroup =>
      questions.indexWhere((item) => item.runtimeType == runtimeType);
  bool get multiple => this is GymChallenge || this is GymMuscles;
}

final class GymGoal extends GymQuestion {
  const GymGoal();
}

final class GymChallenge extends GymQuestion {
  const GymChallenge();
}

final class GymMuscles extends GymQuestion {
  const GymMuscles();
}

final class GymExperience extends GymQuestion {
  const GymExperience();
}

final class GymEquipment extends GymQuestion {
  const GymEquipment();
}

final class GymSchedule extends GymStage {
  const GymSchedule();
}

final class GymSummary extends GymStage {
  const GymSummary();
}

final class GymReminders extends GymStage {
  const GymReminders();
}

sealed class GymTraining extends GymStage {
  const GymTraining();
}

final class GymHome extends GymTraining {
  const GymHome();
}

final class GymPrograms extends GymTraining {
  const GymPrograms();
}

final class GymDay extends GymTraining {
  const GymDay();
}

final class GymCatalog extends GymTraining {
  const GymCatalog();
}

final class GymExercise extends GymTraining {
  const GymExercise();
}

final class GymRest extends GymTraining {
  const GymRest();
}

sealed class GymReport extends GymTraining {
  const GymReport();
}

sealed class GymSubscription extends GymReport {
  const GymSubscription();
}

final class GymFatigue extends GymReport {
  const GymFatigue();
}

final class GymMuscle extends GymReport {
  const GymMuscle();
}

final class GymWorkoutSummary extends GymReport {
  const GymWorkoutSummary();
}

final class GymProgress extends GymReport {
  const GymProgress();
}

final class GymMeasurements extends GymReport {
  const GymMeasurements();
}

final class GymAccount extends GymReport {
  const GymAccount();
}

final class GymPremium extends GymSubscription {
  const GymPremium();
}

final class GymCompare extends GymSubscription {
  const GymCompare();
}

final class GymOffer extends GymSubscription {
  const GymOffer();
}

@immutable
sealed class GymSelection {
  const GymSelection();
  Set<int> selected(GymQuestion question);
  GymSelection choose(GymQuestion question, int value);
}

final class GymPreferences extends GymSelection {
  const GymPreferences._(
    this.goal,
    this.challenges,
    this.muscles,
    this.experience,
    this.equipment,
  );
  const GymPreferences() : this._(0, const {0, 1}, const {0, 1}, 1, 0);
  final int goal, experience, equipment;
  final Set<int> challenges, muscles;
  @override
  Set<int> selected(GymQuestion question) => switch (question) {
    GymGoal() => Set.unmodifiable({goal}),
    GymChallenge() => challenges,
    GymMuscles() => muscles,
    GymExperience() => Set.unmodifiable({experience}),
    GymEquipment() => Set.unmodifiable({equipment}),
  };
  @override
  GymPreferences choose(GymQuestion question, int value) {
    Set<int> toggle(Set<int> current) => Set.unmodifiable(
      current.contains(value)
          ? ({...current}..remove(value))
          : {...current, value},
    );
    return GymPreferences._(
      question is GymGoal ? value : goal,
      question is GymChallenge ? toggle(challenges) : challenges,
      question is GymMuscles ? toggle(muscles) : muscles,
      question is GymExperience ? value : experience,
      question is GymEquipment ? value : equipment,
    );
  }
}

@immutable
sealed class TrainingMedia {
  const TrainingMedia();
  ImageProvider<Object>? exercise(int index);
}

final class WorkoutPhotos extends TrainingMedia {
  const WorkoutPhotos({
    this.squat,
    this.pullUp,
    this.bench,
    this.deadlift,
    this.row,
    this.curl,
    this.pulldown,
    this.home,
    this.running,
  });
  final ImageProvider<Object>? squat,
      pullUp,
      bench,
      deadlift,
      row,
      curl,
      pulldown,
      home,
      running;
  @override
  ImageProvider<Object>? exercise(int index) => switch (index) {
    0 => squat,
    1 => pullUp,
    2 => bench,
    3 => deadlift,
    4 => row,
    5 => curl,
    6 => pulldown,
    _ => null,
  };
}
