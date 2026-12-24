import 'package:flutter/foundation.dart';
import 'illustration.dart';

sealed class MacrosStage {
  const MacrosStage(this.english, this.portuguese);
  final String english, portuguese;
  static const order = [
    Diary(),
    Calendar(),
    DayMenu(),
    DailyGoals(),
    MealGoals(),
    AddOptions(),
    Profile(),
    FoodSearch(),
    LoggedDay(),
    Portion(),
  ];
}

final class Diary extends MacrosStage {
  const Diary() : super('Food diary', 'Diário alimentar');
}

final class Calendar extends MacrosStage {
  const Calendar() : super('Calendar', 'Calendário');
}

final class DayMenu extends MacrosStage {
  const DayMenu() : super('Day menu', 'Menu do dia');
}

final class DailyGoals extends MacrosStage {
  const DailyGoals() : super('Daily goals', 'Metas diárias');
}

final class MealGoals extends MacrosStage {
  const MealGoals() : super('Meal goals', 'Metas por refeição');
}

final class AddOptions extends MacrosStage {
  const AddOptions() : super('Add food', 'Adicionar alimento');
}

final class Profile extends MacrosStage {
  const Profile() : super('Profile', 'Perfil');
}

final class FoodSearch extends MacrosStage {
  const FoodSearch() : super('Food search', 'Busca de alimentos');
}

final class LoggedDay extends MacrosStage {
  const LoggedDay() : super('Logged meals', 'Diário com refeições');
}

final class Portion extends MacrosStage {
  const Portion() : super('Rice portion', 'Porção de arroz');
}

sealed class Meal {
  const Meal(this.english, this.portuguese, this.icon);
  final String english, portuguese;
  final Illustration icon;
  static const all = [Breakfast(), Lunch(), Dinner(), Snacks()];
}

final class Breakfast extends Meal {
  const Breakfast() : super('Breakfast', 'Café da manhã', Illustration.cup);
}

final class Lunch extends Meal {
  const Lunch() : super('Lunch', 'Almoço', Illustration.bowl);
}

final class Dinner extends Meal {
  const Dinner() : super('Dinner', 'Jantar', Illustration.dinner);
}

final class Snacks extends Meal {
  const Snacks() : super('Snacks', 'Lanches', Illustration.apple);
}

sealed class Shelf {
  const Shelf(this.english, this.portuguese);
  final String english, portuguese;
  static const all = [MyFoods(), Recipes(), Library()];
}

final class MyFoods extends Shelf {
  const MyFoods() : super('My foods', 'Meus alimentos');
}

final class Recipes extends Shelf {
  const Recipes() : super('My recipes', 'Minhas receitas');
}

final class Library extends Shelf {
  const Library() : super('Library', 'Biblioteca');
}

@immutable
final class Nutrition {
  const Nutrition(this.calories, this.carbohydrate, this.protein, this.fat);
  final double calories, carbohydrate, protein, fat;
  static const zero = Nutrition(0, 0, 0, 0);
  List<double> get grams => [carbohydrate, protein, fat];
  List<double> get energy => [carbohydrate * 4, protein * 4, fat * 9];
  Nutrition operator +(Nutrition other) => Nutrition(
    calories + other.calories,
    carbohydrate + other.carbohydrate,
    protein + other.protein,
    fat + other.fat,
  );
  Nutrition operator *(double ratio) => Nutrition(
    calories * ratio,
    carbohydrate * ratio,
    protein * ratio,
    fat * ratio,
  );
}

@immutable
final class Food {
  const Food(
    this.name,
    this.category,
    this.quantity,
    this.unit,
    this.nutrition,
    this.icon, {
    this.shelf = const Library(),
  });
  final String name, category, unit;
  final double quantity;
  final Nutrition nutrition;
  final Illustration icon;
  final Shelf shelf;
  Food renamed(String value) =>
      Food(value, category, quantity, unit, nutrition, icon, shelf: shelf);
}

@immutable
final class Entry {
  const Entry(this.day, this.meal, this.food, this.amount);
  final DateTime day;
  final Meal meal;
  final Food food;
  final double amount;
  Nutrition get value => food.nutrition * (amount / food.quantity);
}

@immutable
final class Journal {
  const Journal.empty() : entries = const [];
  Journal._(Iterable<Entry> values) : entries = List.unmodifiable(values);
  final List<Entry> entries;
  Iterable<Entry> items(DateTime day, [Meal? meal]) => entries.where(
    (item) => item.day == day && (meal == null || item.meal == meal),
  );
  Nutrition total(DateTime day, [Meal? meal]) => items(
    day,
    meal,
  ).fold(Nutrition.zero, (total, item) => total + item.value);
  Journal add(Entry item) => Journal._([...entries, item]);
  Journal move(Entry item, Meal? destination) => Journal._([
    for (final current in entries)
      if (current != item)
        current
      else if (destination != null)
        Entry(item.day, destination, item.food, item.amount),
  ]);
  Journal copy(DateTime source, DateTime target) => source == target
      ? this
      : Journal._([
          ...entries,
          for (final item in items(source))
            Entry(target, item.meal, item.food, item.amount),
        ]);
}

@immutable
final class Targets {
  const Targets.defaults()
    : calories = 2102,
      macros = const [50, 20, 30],
      meals = const [25, 25, 25, 25];
  Targets._(this.calories, List<int> split, List<int> distribution)
    : macros = List.unmodifiable(split),
      meals = List.unmodifiable(distribution);
  final int calories;
  final List<int> macros, meals;
  Targets update({int? energy, List<int>? split, List<int>? distribution}) {
    final next = Targets._(
      energy ?? calories,
      split ?? macros,
      distribution ?? meals,
    );
    if (next.calories <= 0 ||
        next.macros.length != 3 ||
        next.meals.length != 4 ||
        [next.meals, next.macros].any(
          (values) =>
              values.any((v) => v < 0) || values.reduce((a, b) => a + b) != 100,
        )) {
      throw ArgumentError('Invalid nutrition targets');
    }
    return next;
  }

  List<int> get grams => [
    (calories * macros[0] / 400).round(),
    (calories * macros[1] / 400).round(),
    (calories * macros[2] / 900).round(),
  ];
  List<int> get portions {
    final whole = [for (final percent in meals) calories * percent ~/ 100];
    final order = [0, 1, 2, 3]
      ..sort((a, b) {
        final difference =
            calories * meals[b] % 100 - calories * meals[a] % 100;
        return difference == 0 ? a - b : difference;
      });
    for (final index in order.take(calories - whole.reduce((a, b) => a + b))) {
      whole[index]++;
    }
    return whole;
  }
}
