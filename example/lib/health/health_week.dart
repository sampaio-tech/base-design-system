import 'package:flutter/material.dart';
import '../macros/macros_data.dart' show Breakfast, Journal, Lunch, Nutrition;
import 'health_data.dart';

@immutable
final class HealthDay {
  const HealthDay(this.date, this.total, this.breakfast, this.lunch);
  final DateTime date;
  final Nutrition? total;
  final double breakfast, lunch;
  double? get balance =>
      total == null ? null : total!.calories - HealthSession.goal;
}

@immutable
final class HealthWeek {
  const HealthWeek._(this.selected, this.days, this.total, this.count);
  final DateTime selected;
  final List<HealthDay> days;
  final Nutrition total;
  final int count;

  factory HealthWeek.from(Journal journal, DateTime focus) {
    final selected = DateUtils.dateOnly(focus);
    final monday = DateUtils.addDaysToDate(selected, 1 - selected.weekday);
    final days = <HealthDay>[];
    var total = Nutrition.zero;
    var count = 0;
    for (var index = 0; index < 7; index++) {
      final date = DateUtils.addDaysToDate(monday, index);
      final entries = journal.items(date);
      Nutrition? subtotal;
      var breakfast = 0.0;
      var lunch = 0.0;
      for (final entry in entries) {
        final value = entry.value;
        subtotal = (subtotal ?? Nutrition.zero) + value;
        if (entry.meal is Breakfast) breakfast += value.calories;
        if (entry.meal is Lunch) lunch += value.calories;
      }
      if (subtotal != null) {
        total = total + subtotal;
        count++;
      }
      days.add(HealthDay(date, subtotal, breakfast, lunch));
    }
    return HealthWeek._(selected, List.unmodifiable(days), total, count);
  }

  HealthDay get current => days[selected.weekday - 1];
  Nutrition? get average => count == 0 ? null : total * (1 / count);
  double? get balance =>
      count == 0 ? null : total.calories - count * HealthSession.goal;

  double? share(int index) {
    final energy = total.energy;
    final sum = energy.reduce((first, second) => first + second);
    return sum > 0 ? 100 * energy[index] / sum : null;
  }

  static bool selectable(DateTime date) =>
      (date.year - HealthSession.today.year).abs() <= 1;

  DateTime? adjacent(int weeks) {
    final date = DateUtils.addDaysToDate(selected, weeks * 7);
    if (selectable(date)) return date;
    final boundary = weeks < 0
        ? DateTime(HealthSession.today.year - 1)
        : DateTime(HealthSession.today.year + 1, 12, 31);
    return days.first.date.isAfter(boundary) ||
            days.last.date.isBefore(boundary)
        ? boundary
        : null;
  }
}
