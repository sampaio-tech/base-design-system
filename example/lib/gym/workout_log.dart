import 'package:flutter/foundation.dart';

typedef WorkSet = ({int weight, int repetitions, bool done});
typedef WorkoutSlot = ({int week, int day});
typedef ExerciseKey = ({WorkoutSlot slot, int exercise});
typedef SetKey = ({int exercise, int index});

@immutable
sealed class WorkoutHistory {
  const WorkoutHistory();
  List<WorkSet> read(int exercise);
  WorkoutHistory write(int exercise, List<WorkSet> sets);
}

@immutable
final class WorkoutRecord {
  WorkoutRecord._(Map<SetKey, WorkSet> completed, this.minutes)
    : sets = Map.unmodifiable(completed);

  final Map<SetKey, WorkSet> sets;
  final int minutes;
  int get repetitions =>
      sets.values.fold(0, (sum, item) => sum + item.repetitions);
  int get volume =>
      sets.values.fold(0, (sum, item) => sum + item.repetitions * item.weight);
}

final class WorkoutLog extends WorkoutHistory {
  const WorkoutLog()
    : slot = (week: 1, day: 0),
      _drafts = const {},
      records = const {},
      sample = false;

  const WorkoutLog._(this.slot, this._drafts, this.records, this.sample);

  factory WorkoutLog.preview({required bool summary}) {
    const initial = WorkoutLog();
    return WorkoutLog._(
      initial.slot,
      Map.unmodifiable({
        for (final exercise in summary ? const [2, 4, 5] : const [5])
          (slot: initial.slot, exercise: exercise): List<WorkSet>.unmodifiable([
            for (final (index, item) in initial.read(exercise).indexed)
              (
                weight: item.weight,
                repetitions: item.repetitions,
                done: summary || index == 0,
              ),
          ]),
      }),
      initial.records,
      summary,
    );
  }

  static const loads = [40, 0, 60, 60, 40, 20, 30];
  static const weeklySample = [2, 3, 3, 2, 4, 1];
  static final sampleCount = weeklySample.fold<int>(
    0,
    (sum, count) => sum + count,
  );
  final WorkoutSlot slot;
  final Map<ExerciseKey, List<WorkSet>> _drafts;
  final Map<WorkoutSlot, WorkoutRecord> records;
  final bool sample;

  int get total => sampleCount + records.length;

  WorkoutLog select(WorkoutSlot next) =>
      slot == next ? this : WorkoutLog._(next, _drafts, records, false);

  @override
  List<WorkSet> read(int exercise) =>
      _drafts[(slot: slot, exercise: exercise)] ??
      List<WorkSet>.unmodifiable(
        List<WorkSet>.generate(
          3,
          (_) => (
            weight: loads[exercise],
            repetitions: exercise == 2 ? 8 : 10,
            done: false,
          ),
        ),
      );

  @override
  WorkoutLog write(int exercise, List<WorkSet> sets) {
    if (listEquals(read(exercise), sets)) return this;
    return WorkoutLog._(
      slot,
      Map.unmodifiable({
        ..._drafts,
        (slot: slot, exercise: exercise): List<WorkSet>.unmodifiable(sets),
      }),
      records,
      false,
    );
  }

  Map<SetKey, WorkSet> get completed => Map.unmodifiable({
    for (final entry in _drafts.entries)
      if (entry.key.slot == slot)
        for (final (index, item) in entry.value.indexed)
          if (item.done) (exercise: entry.key.exercise, index: index): item,
  });

  bool get saved => mapEquals(records[slot]?.sets, completed);

  WorkoutRecord review(int minutes) {
    final previous = records[slot];
    final current = completed;
    if (previous != null && mapEquals(previous.sets, current)) return previous;
    return WorkoutRecord._(current, sample ? 42 : minutes);
  }

  WorkoutLog save(int minutes) {
    final record = review(minutes);
    if (record.sets.isEmpty || identical(records[slot], record)) return this;
    return WorkoutLog._(
      slot,
      _drafts,
      Map.unmodifiable({...records, slot: record}),
      sample,
    );
  }
}
