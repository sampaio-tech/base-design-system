import 'package:flutter/material.dart';

@immutable
final class HealthSamples {
  const HealthSamples(this.day);

  final DateTime day;

  HealthReading? forDate(DateTime selected) =>
      DateUtils.isSameDay(day, selected) ? const HealthReading() : null;

  List<DateTime> week(DateTime selected) => List.unmodifiable([
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
      DateTime(
        selected.year,
        selected.month,
        selected.day - selected.weekday + weekday,
      ),
  ]);
}

@immutable
final class HealthReading {
  const HealthReading();

  final int morningPoints = 62;
  final int afternoonPoints = 43;
  final int beatsPerMinute = 78;
  final int restingBeatsPerMinute = 72;
  final int oxygenPercent = 98;
  final int variabilityMilliseconds = 83;
  final String pressure = '120/80';
  final int glucose = 98;
  final TimeOfDay energyTime = const TimeOfDay(hour: 16, minute: 0);
  final TimeOfDay heartTime = const TimeOfDay(hour: 9, minute: 35);
}
