import 'package:flutter/foundation.dart';
import '../gym/workout_log.dart';
import 'hevy_units.dart';
import 'member_activity.dart';

typedef HevyMovementLog = ({Movement move, List<HevySet> sets});

@immutable
final class HevyWorkoutLog {
  const HevyWorkoutLog._(this.name, this.entries);

  factory HevyWorkoutLog.start(Routine routine, {int completed = 0}) {
    final seed = MemberWorkout.start(routine, 'kg', completed: completed);
    return HevyWorkoutLog._(
      seed.name,
      List.unmodifiable([
        for (final entry in seed.entries)
          (
            move: entry.move,
            sets: List<HevySet>.unmodifiable([
              for (final set in entry.sets)
                HevySet(set.weight.toDouble(), set.repetitions, set.done),
            ]),
          ),
      ]),
    );
  }

  final String name;
  final List<HevyMovementLog> entries;

  int volume(HevyUnit unit) {
    final kilograms = entries
        .expand((entry) => entry.sets)
        .where((set) => set.done)
        .fold<double>(0, (sum, set) => sum + set.kilograms * set.repetitions);
    return unit.display(kilograms).round();
  }

  MemberWorkout display(HevyUnit unit) => MemberWorkout(name, [
    for (final entry in entries)
      (
        move: entry.move,
        sets: [for (final set in entry.sets) set.display(unit)],
      ),
  ]);

  HevyWorkoutLog update(int index, List<WorkSet> edits, HevyUnit unit) {
    final entry = entries[index];
    final updated = (
      move: entry.move,
      sets: HevySet.merge(entry.sets, edits, unit),
    );
    return HevyWorkoutLog._(
      name,
      List.unmodifiable([...entries]..[index] = updated),
    );
  }

  HevyWorkoutLog add(Movement move) => HevyWorkoutLog._(
    name,
    List.unmodifiable([
      ...entries,
      (
        move: move,
        sets: List<HevySet>.unmodifiable([
          HevySet(move.weight.toDouble(), move.repetitions, false),
        ]),
      ),
    ]),
  );
}
