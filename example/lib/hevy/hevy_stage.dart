import 'package:flutter/material.dart';
import '../gym/workout_log.dart';
import 'hevy_units.dart';

@immutable
sealed class HevyStage {
  const HevyStage();
  static const order = <HevyStage>[
    HevyWelcome(),
    HevyRegistration(),
    HevyUnits(),
    HevyHealth(),
    HevySets(),
    HevyProgress(),
    HevyFeed(),
    HevyDiscover(),
    HevyComments(),
    HevyTrain(),
    HevyExplore(),
    HevyRoutine(),
    HevyWorkout(),
    HevyRest(),
    HevyPublish(),
    HevyProfile(),
    HevyExercise(),
    HevyMeasures(),
    HevyPlans(),
    HevyQuestions(),
    HevyConfirm(),
  ];
  int get position =>
      order.indexWhere((item) => item.runtimeType == runtimeType);
}

final class HevyWelcome extends HevyStage {
  const HevyWelcome();
}

final class HevyRegistration extends HevyStage {
  const HevyRegistration();
}

final class HevyUnits extends HevyStage {
  const HevyUnits();
}

final class HevyHealth extends HevyStage {
  const HevyHealth();
}

final class HevySets extends HevyStage {
  const HevySets();
}

final class HevyProgress extends HevyStage {
  const HevyProgress();
}

typedef HevyPhotos = ({
  ImageProvider<Object>? welcome,
  ImageProvider<Object>? providerIcon,
  ImageProvider<Object>? bench,
  ImageProvider<Object>? row,
  ImageProvider<Object>? running,
  ImageProvider<Object>? strength,
  ImageProvider<Object>? home,
  ImageProvider<Object>? curl,
});

@immutable
sealed class HevySession {
  const HevySession();
}

final class TrainingIntroduction extends HevySession {
  const TrainingIntroduction({
    this.pounds = false,
    this.miles = false,
    this.inches = false,
    this.workouts = true,
    this.pulse = false,
    this.weight = false,
  }) : _sets = const [
         HevySet(60, 8, true),
         HevySet(60, 8, true),
         HevySet(60, 8, false),
       ];
  const TrainingIntroduction._(
    this.pounds,
    this.miles,
    this.inches,
    this.workouts,
    this.pulse,
    this.weight,
    this._sets,
  );
  final bool pounds, miles, inches, workouts, pulse, weight;
  final List<HevySet> _sets;
  HevyUnit get mass => pounds ? HevyUnit.pounds : HevyUnit.kilograms;
  HevyUnit length(String inch) =>
      inches ? HevyUnit(inch, 2.54) : HevyUnit.centimeters;
  String get unit => mass.symbol;
  int get previous => mass.display(55).round();
  List<WorkSet> get sets =>
      List.unmodifiable(_sets.map((set) => set.display(mass)));
  TrainingIntroduction change({
    bool? pounds,
    bool? miles,
    bool? inches,
    bool? workouts,
    bool? pulse,
    bool? weight,
    List<WorkSet>? sets,
  }) {
    final target = pounds ?? this.pounds;
    return TrainingIntroduction._(
      target,
      miles ?? this.miles,
      inches ?? this.inches,
      workouts ?? this.workouts,
      pulse ?? this.pulse,
      weight ?? this.weight,
      sets == null ? _sets : HevySet.merge(_sets, sets, mass),
    );
  }

  WorkSet? get best => sets
      .where((s) => s.done)
      .fold<WorkSet?>(
        null,
        (current, next) =>
            current == null || next.weight > current.weight ? next : current,
      );
}

sealed class HevyMember extends HevyStage {
  const HevyMember();
}

sealed class HevyPremium extends HevyMember {
  const HevyPremium();
}

final class HevyFeed extends HevyMember {
  const HevyFeed();
}

final class HevyDiscover extends HevyMember {
  const HevyDiscover();
}

final class HevyComments extends HevyMember {
  const HevyComments();
}

final class HevyTrain extends HevyMember {
  const HevyTrain();
}

final class HevyExplore extends HevyMember {
  const HevyExplore();
}

final class HevyRoutine extends HevyMember {
  const HevyRoutine();
}

final class HevyWorkout extends HevyMember {
  const HevyWorkout();
}

final class HevyRest extends HevyMember {
  const HevyRest();
}

final class HevyPublish extends HevyMember {
  const HevyPublish();
}

final class HevyProfile extends HevyMember {
  const HevyProfile();
}

final class HevyExercise extends HevyMember {
  const HevyExercise();
}

final class HevyMeasures extends HevyMember {
  const HevyMeasures();
}

final class HevyPlans extends HevyPremium {
  const HevyPlans();
}

final class HevyQuestions extends HevyPremium {
  const HevyQuestions();
}

final class HevyConfirm extends HevyPremium {
  const HevyConfirm();
}
