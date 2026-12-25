import 'package:flutter/foundation.dart';

@immutable
sealed class ReminderDecision {
  const ReminderDecision();
  ReminderSelection get selection;
}

final class SuggestedReminders extends ReminderDecision {
  const SuggestedReminders();
  @override
  ReminderSelection get selection =>
      const ReminderSelection(water: false, meals: true, review: true);
}

final class DeferredReminders extends ReminderDecision {
  const DeferredReminders();
  @override
  ReminderSelection get selection =>
      const ReminderSelection(water: false, meals: false, review: false);
}

final class ReminderSelection extends ReminderDecision {
  const ReminderSelection({
    required this.water,
    required this.meals,
    required this.review,
  });
  final bool water, meals, review;
  @override
  ReminderSelection get selection => this;
  List<bool> get flags => [water, meals, review];
  ReminderSelection toggle(int index) => ReminderSelection(
    water: index == 0 ? !water : water,
    meals: index == 1 ? !meals : meals,
    review: index == 2 ? !review : review,
  );
}

@immutable
sealed class RoutineMeal {
  const RoutineMeal(this.id, this.minutes, [this.food])
    : assert(id >= 0 && id < 6),
      assert(minutes >= 0 && minutes < 1440);
  final int id, minutes;
  final String? food;
  String get time => format(minutes);
  static String format(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}h${(minutes % 60).toString().padLeft(2, '0')}';

  static int? parse(String input) {
    final match = RegExp(
      r'^([01]?\d|2[0-3])[hH:]?([0-5]\d)$',
    ).firstMatch(input.trim());
    if (match == null) return null;
    return int.parse(match[1]!) * 60 + int.parse(match[2]!);
  }
}

final class ScheduledMeal extends RoutineMeal {
  const ScheduledMeal(super.id, super.minutes, [super.food]);
}

@immutable
sealed class MealRoutine {
  const MealRoutine();
  int get count;
  int get weeks;
  ReminderDecision get reminders;
  List<RoutineMeal> get meals;

  List<RoutineMeal> get ordered => meals.take(count).toList()
    ..sort(
      (a, b) => a.minutes == b.minutes
          ? a.id.compareTo(b.id)
          : a.minutes.compareTo(b.minutes),
    );

  MealRoutine update({
    int? count,
    int? weeks,
    RoutineMeal? meal,
    ReminderDecision? reminders,
  }) => LocalMealRoutine._(
    count ?? this.count,
    weeks ?? this.weeks,
    reminders ?? this.reminders,
    meal == null
        ? meals
        : List<RoutineMeal>.unmodifiable([
            for (final current in meals)
              if (current.id == meal.id) meal else current,
          ]),
  );
}

final class LocalMealRoutine extends MealRoutine {
  const LocalMealRoutine.example()
    : this._(4, 12, const SuggestedReminders(), const [
        ScheduledMeal(0, 450),
        ScheduledMeal(1, 750),
        ScheduledMeal(2, 960),
        ScheduledMeal(3, 1200),
        ScheduledMeal(4, 1260),
        ScheduledMeal(5, 1320),
      ]);

  const LocalMealRoutine._(this.count, this.weeks, this.reminders, this.meals)
    : assert(count >= 3 && count <= 6),
      assert(weeks >= 2 && weeks <= 52 && weeks % 2 == 0);

  @override
  final int count, weeks;
  @override
  final ReminderDecision reminders;
  @override
  final List<RoutineMeal> meals;
}
