import 'package:flutter/material.dart';
import '../hevy/member_activity.dart';

@immutable
sealed class StrongStage {
  const StrongStage();
  static const order = <StrongStage>[
    StrongWelcome(),
    StrongAccount(),
    StrongHealth(),
    StrongTrain(),
    StrongTutorial(),
    StrongPicker(),
    StrongRoutine(),
    StrongWorkout(),
    StrongRest(),
    StrongWarmup(),
    StrongPlates(),
    StrongMaximum(),
    StrongLibrary(),
    StrongExercise(),
    StrongChart(),
    StrongFinish(),
    StrongHistory(),
    StrongProfile(),
    StrongBenefits(),
    StrongComparison(),
    StrongReview(),
  ];
  int get position =>
      order.indexWhere((item) => item.runtimeType == runtimeType);
}

final class StrongWelcome extends StrongStage {
  const StrongWelcome();
}

final class StrongAccount extends StrongStage {
  const StrongAccount();
}

final class StrongHealth extends StrongStage {
  const StrongHealth();
}

final class StrongTrain extends StrongStage {
  const StrongTrain();
}

final class StrongTutorial extends StrongStage {
  const StrongTutorial();
}

final class StrongPicker extends StrongStage {
  const StrongPicker();
}

final class StrongRoutine extends StrongStage {
  const StrongRoutine();
}

final class StrongWorkout extends StrongStage {
  const StrongWorkout();
}

final class StrongRest extends StrongStage {
  const StrongRest();
}

final class StrongWarmup extends StrongStage {
  const StrongWarmup();
}

final class StrongPlates extends StrongStage {
  const StrongPlates();
}

final class StrongMaximum extends StrongStage {
  const StrongMaximum({this.source});
  final ({Movement exercise, StrengthTarget target})? source;
}

final class StrongLibrary extends StrongStage {
  const StrongLibrary();
}

final class StrongExercise extends StrongStage {
  const StrongExercise({this.completed});
  final LoggedMovement? completed;
}

final class StrongChart extends StrongStage {
  const StrongChart();
}

final class StrongFinish extends StrongStage {
  const StrongFinish();
}

final class StrongHistory extends StrongStage {
  const StrongHistory();
}

final class StrongProfile extends StrongStage {
  const StrongProfile();
}

final class StrongBenefits extends StrongStage {
  const StrongBenefits();
}

final class StrongComparison extends StrongStage {
  const StrongComparison();
}

final class StrongReview extends StrongStage {
  const StrongReview();
}

typedef StrongPhotos = ({
  ImageProvider<Object>? deadlift,
  ImageProvider<Object>? bench,
  ImageProvider<Object>? row,
  ImageProvider<Object>? curl,
  ImageProvider<Object>? squat,
  ImageProvider<Object>? pull,
  ImageProvider<Object>? pulldown,
  ImageProvider<Object>? google,
  ImageProvider<Object>? facebook,
});

@immutable
sealed class StrongData {
  const StrongData();
}

final class ExerciseCatalog extends StrongData {
  const ExerciseCatalog(this.photos);
  final StrongPhotos? photos;
  static const squat = Movement(4, 60, 8),
      deadlift = Movement(5, 80, 6),
      pulldown = Movement(6, 40, 10);
  static const all = [...Movement.upper, squat, Movement.pull, deadlift];
  static const library = [
    squat,
    Movement.pull,
    Movement.bench,
    deadlift,
    Movement.row,
    Movement.curl,
    pulldown,
  ];
  ImageProvider<Object>? image(Movement move) => [
    photos?.bench,
    photos?.row,
    photos?.curl,
    photos?.pull,
    photos?.squat,
    photos?.deadlift,
    photos?.pulldown,
  ][move.index];
  int equipment(Movement move) => move == Movement.pull
      ? 1
      : move == pulldown
      ? 2
      : 0;
}

final class StrengthTarget extends StrongData {
  const StrengthTarget({this.weight = 60, this.repetitions = 8});
  final int weight, repetitions;
  bool get canEstimate => weight > 0 && repetitions > 0;
  int get maximum => (weight * (1 + repetitions / 30)).round();
  int get side => (weight - 20) ~/ 2;
  List<({int mass, int count})> get plates {
    var remaining = side;
    final result = <({int mass, int count})>[];
    for (final mass in [15, 10, 5, 2, 1]) {
      if (remaining >= mass) result.add((mass: mass, count: remaining ~/ mass));
      remaining %= mass;
    }
    return List.unmodifiable(result);
  }

  StrengthTarget change({int? weight, int? repetitions}) => StrengthTarget(
    weight: weight ?? this.weight,
    repetitions: repetitions ?? this.repetitions,
  );
}

sealed class StrongResult extends StrongData {
  const StrongResult(this.workout, this.duration);
  final MemberWorkout workout;
  final Duration duration;
  int get minutes => duration.inMinutes;
  int get volume => workout.volume;
}

final class StrongExample extends StrongResult {
  const StrongExample(super.workout, super.duration);
}

final class StrongCompletion extends StrongResult {
  const StrongCompletion._(super.workout, super.duration, this.finishedAt);

  factory StrongCompletion(
    MemberWorkout workout,
    Duration duration,
    DateTime finishedAt,
  ) {
    final confirmed = MemberWorkout(workout.name, [
      for (final entry in workout.entries)
        if (entry.sets.any((item) => item.done))
          (
            move: entry.move,
            sets: entry.sets.where((item) => item.done).toList(),
          ),
    ]);
    if (confirmed.entries.isEmpty) {
      throw StateError('A completed set is required.');
    }
    return StrongCompletion._(confirmed, duration, finishedAt.toLocal());
  }

  final DateTime finishedAt;
}
