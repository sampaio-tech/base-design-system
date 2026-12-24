import 'package:flutter/foundation.dart';

typedef WorkSet = ({int weight, int repetitions, bool done});
typedef ExerciseEntry = ({int day, int exercise, List<WorkSet> sets});

@immutable
sealed class WorkoutHistory {
  const WorkoutHistory();
  List<WorkSet> read(int day, int exercise);
  WorkoutHistory write(int day, int exercise, List<WorkSet> sets);
}

final class WorkoutLog extends WorkoutHistory {
  const WorkoutLog() : entries = const [];
  const WorkoutLog._(this.entries);
  final List<ExerciseEntry> entries;
  static const loads = [40, 0, 60, 60, 40, 20, 30];
  @override
  List<WorkSet> read(int day, int exercise) {
    for (final entry in entries) {
      if (entry.day == day && entry.exercise == exercise) {
        return entry.sets;
      }
    }
    return List.unmodifiable(
      List<WorkSet>.generate(
        3,
        (_) => (
          weight: loads[exercise],
          repetitions: exercise == 2 ? 8 : 10,
          done: false,
        ),
      ),
    );
  }

  @override
  WorkoutLog write(int day, int exercise, List<WorkSet> sets) => WorkoutLog._(
    List.unmodifiable(<ExerciseEntry>[
      for (final entry in entries)
        if (entry.day != day || entry.exercise != exercise) entry,
      (day: day, exercise: exercise, sets: List<WorkSet>.unmodifiable(sets)),
    ]),
  );
}
