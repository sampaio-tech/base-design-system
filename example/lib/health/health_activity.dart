part of 'health_data.dart';

sealed class ActivityStage extends HealthStage {
  const ActivityStage(super.english, super.portuguese);
}

final class HealthLibrary extends ActivityStage {
  const HealthLibrary() : super('Workout library', 'Biblioteca de treinos');
}

final class HealthMedals extends ActivityStage {
  const HealthMedals() : super('Medals', 'Medalhas');
}

final class HealthChallenge extends ActivityStage {
  const HealthChallenge() : super('Weekly challenge', 'Desafio semanal');
}

sealed class ActivityCategory {
  const ActivityCategory(this.english, this.portuguese);
  final String english, portuguese;
  static const all = [
    RunningCategory(),
    StrengthCategory(),
    MobilityCategory(),
  ];
}

final class RunningCategory extends ActivityCategory {
  const RunningCategory() : super('Running', 'Corrida');
}

final class StrengthCategory extends ActivityCategory {
  const StrengthCategory() : super('Strength', 'Força');
}

final class MobilityCategory extends ActivityCategory {
  const MobilityCategory() : super('Mobility', 'Mobilidade');
}

@immutable
final class HealthWorkout {
  const HealthWorkout(
    this.english,
    this.portuguese,
    this.category,
    this.minutes, {
    this.speed = false,
  });
  final String english, portuguese;
  final ActivityCategory category;
  final int? minutes;
  final bool speed;

  static const outdoor = HealthWorkout(
    'Outdoor run',
    'Corrida ao ar livre',
    RunningCategory(),
    null,
  );
  static const featured = [
    HealthWorkout('Easy run', 'Corrida leve', RunningCategory(), 25),
    HealthWorkout(
      'Short intervals',
      'Intervalos curtos',
      RunningCategory(),
      18,
      speed: true,
    ),
    HealthWorkout(
      'Active recovery',
      'Recuperação ativa',
      MobilityCategory(),
      15,
    ),
  ];

  String details(HealthCopy copy) {
    final duration = minutes;
    if (duration == null) return copy(category.english, category.portuguese);
    final level = speed
        ? copy('Intermediate', 'Intermediário')
        : copy('Beginner', 'Iniciante');
    return '$duration min · $level';
  }
}

@immutable
final class ActivityHistory {
  const ActivityHistory._(this.selected, this.completed, this.favorite);
  factory ActivityHistory.seed() => ActivityHistory._(
    DateTime(2025, 6, 7),
    Map<DateTime, HealthWorkout?>.unmodifiable({
      for (var day = 2; day <= 6; day++) DateTime(2025, 6, day): null,
    }),
    false,
  );

  final DateTime selected;
  final Map<DateTime, HealthWorkout?> completed;
  final bool favorite;
  DateTime get monday =>
      DateUtils.addDaysToDate(selected, 1 - selected.weekday);
  List<DateTime> get days => List<DateTime>.unmodifiable(
    List.generate(7, (index) => DateUtils.addDaysToDate(monday, index)),
  );
  int get progress => days.where(completed.containsKey).length;
  bool get recorded => completed.containsKey(selected);
  bool get unlocked => progress == 7;
  bool get earned => completed.keys
      .where((day) => day.weekday == DateTime.monday)
      .any((day) => select(day).unlocked);

  ActivityHistory select(DateTime date) =>
      ActivityHistory._(DateUtils.dateOnly(date), completed, favorite);
  ActivityHistory shift(int weeks) =>
      select(DateUtils.addDaysToDate(selected, weeks * 7));
  ActivityHistory toggleFavorite() =>
      ActivityHistory._(selected, completed, !favorite);
  ActivityHistory confirm(HealthWorkout workout) => recorded
      ? this
      : ActivityHistory._(
          selected,
          Map.unmodifiable({...completed, selected: workout}),
          favorite,
        );
}
