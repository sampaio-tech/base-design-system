import 'package:flutter/foundation.dart';
import '../gym/workout_log.dart';

@immutable
final class HevyUnit {
  const HevyUnit(this.symbol, this.metricPerUnit);

  static const kilograms = HevyUnit('kg', 1);
  static const pounds = HevyUnit('lb', 0.45359237);
  static const centimeters = HevyUnit('cm', 1);

  final String symbol;
  final double metricPerUnit;

  double metric(num value) => value.toDouble() * metricPerUnit;
  double display(num value) => value / metricPerUnit;

  String format(double value, bool portuguese) {
    final shown = display(value).toStringAsFixed(1);
    final digits = this == centimeters && shown.endsWith('.0')
        ? shown.substring(0, shown.length - 2)
        : shown;
    return portuguese ? digits.replaceAll('.', ',') : digits;
  }
}

@immutable
final class HevySet {
  const HevySet(this.kilograms, this.repetitions, this.done);

  final double kilograms;
  final int repetitions;
  final bool done;

  WorkSet display(HevyUnit unit) => (
    weight: unit.display(kilograms).round(),
    repetitions: repetitions,
    done: done,
  );

  HevySet apply(WorkSet edit, HevyUnit unit) => HevySet(
    display(unit).weight == edit.weight ? kilograms : unit.metric(edit.weight),
    edit.repetitions,
    edit.done,
  );

  static List<HevySet> merge(
    List<HevySet> previous,
    List<WorkSet> edits,
    HevyUnit unit,
  ) => List.unmodifiable([
    for (final (index, edit) in edits.indexed)
      if (previous.isEmpty)
        HevySet(unit.metric(edit.weight), edit.repetitions, edit.done)
      else
        (index < previous.length ? previous[index] : previous.last).apply(
          edit,
          unit,
        ),
  ]);
}
