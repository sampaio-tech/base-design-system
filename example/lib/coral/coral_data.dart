import 'package:flutter/material.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart';
import '../macros/macros_copy.dart';

sealed class CoralStage {
  const CoralStage(this.english, this.portuguese);
  final String english, portuguese;
  static const family = 'MacroSecret Coral';
  static const order = [
    CoralDiary(),
    CoralWelcome(),
    CoralGoal(),
    CoralPreferences(),
    CoralSearch(),
    CoralPortion(),
    CoralSummary(),
  ];
}

final class CoralDiary extends CoralStage {
  const CoralDiary() : super('Diary', 'Diário');
}

final class CoralWelcome extends CoralStage {
  const CoralWelcome() : super('Welcome', 'Boas-vindas');
}

final class CoralGoal extends CoralStage {
  const CoralGoal() : super('Goal', 'Objetivo');
}

final class CoralPreferences extends CoralStage {
  const CoralPreferences() : super('Preferences', 'Preferências');
}

final class CoralSearch extends CoralStage {
  const CoralSearch() : super('Search food', 'Buscar alimento');
}

final class CoralPortion extends CoralStage {
  const CoralPortion() : super('Portion', 'Porção');
}

final class CoralSummary extends CoralStage {
  const CoralSummary() : super('Daily summary', 'Resumo diário');
}

sealed class CoralChoice {
  const CoralChoice(this.english, this.portuguese);
  final String english, portuguese;
  String label(Copy copy) => copy(english, portuguese);
}

final class CoralObjective extends CoralChoice {
  const CoralObjective._(super.english, super.portuguese);
  static const maintain = CoralObjective._('Maintain weight', 'Manter o peso');
  static const options = [
    CoralObjective._('Lose weight', 'Perder peso'),
    maintain,
    CoralObjective._('Gain weight', 'Ganhar peso'),
  ];
}

final class CoralMetric extends CoralChoice {
  const CoralMetric._(super.english, super.portuguese);
  static const calories = CoralMetric._('Calories', 'Calorias');
  static const macros = CoralMetric._('Macronutrients', 'Macronutrientes');
  static const water = CoralMetric._('Water', 'Água');
  static const weight = CoralMetric._('Weight', 'Peso');
  static const options = [calories, macros, water, weight];
}

final class CoralFilter extends CoralChoice {
  const CoralFilter._(super.english, super.portuguese);
  static const recent = CoralFilter._('Recent', 'Recentes');
  static const saved = CoralFilter._('Saved', 'Salvos');
  static const personal = CoralFilter._('My items', 'Meus itens');
  static const options = [recent, saved, personal];
}

@immutable
final class CoralTotals {
  const CoralTotals(this.calories, this.nutrients);
  final double calories;
  final Nutrition? nutrients;
  List<double> get shares {
    final values = nutrients?.energy;
    if (values == null) return const [];
    final sum = values.reduce((a, b) => a + b);
    if (sum <= 0) return const [];
    return List.unmodifiable(values.map((value) => value * 100 / sum));
  }
}

@immutable
final class CoralSession {
  const CoralSession._(
    this.day,
    this.journal,
    this.objective,
    this.visible,
    this.saved,
    this.personal,
  );

  static final today = DateUtils.dateOnly(DateTime.now());
  static const meals = [Breakfast(), Lunch(), Snacks(), Dinner()];
  static const pancakes = Food(
    'Pancakes with fruit',
    '',
    2,
    'unit',
    Nutrition(320, 0, 0, 0),
    Illustration.bowl,
  );
  static const coffee = Food(
    'Coffee with milk',
    '',
    200,
    'ml',
    Nutrition(90, 0, 0, 0),
    Illustration.cup,
  );
  static const rice = Food(
    'Rice and beans',
    '',
    280,
    'g',
    Nutrition(360, 0, 0, 0),
    Illustration.bowl,
  );
  static const chicken = Food(
    'Grilled chicken',
    '',
    130,
    'g',
    Nutrition(210, 0, 0, 0),
    Illustration.dinner,
  );
  static const yogurt = Food(
    'Greek yogurt',
    '',
    170,
    'g',
    Nutrition(150, 18, 15, 2),
    Illustration.milk,
  );
  static const catalog = [yogurt, chicken, rice, coffee, pancakes];
  static const combinations = [
    (pancakes, coffee, Nutrition(410, 52, 19, 14)),
    (rice, chicken, Nutrition(570, 58, 53, 14)),
  ];

  factory CoralSession.seed() {
    var journal = const Journal.empty();
    for (final (meal, food) in const [
      (Breakfast(), pancakes),
      (Breakfast(), coffee),
      (Lunch(), rice),
      (Lunch(), chicken),
      (Snacks(), yogurt),
    ]) {
      journal = journal.add(Entry(today, meal, food, food.quantity));
    }
    return CoralSession._(
      today,
      journal,
      CoralObjective.maintain,
      const {CoralMetric.calories, CoralMetric.macros},
      const <Food>{},
      const [],
    );
  }

  final DateTime day;
  final Journal journal;
  final CoralObjective? objective;
  final Set<CoralMetric> visible;
  final Set<Food> saved;
  final List<Food> personal;

  CoralSession update({
    DateTime? date,
    Journal? entries,
    Set<CoralMetric>? metrics,
    Set<Food>? favorites,
    List<Food>? created,
  }) => CoralSession._(
    date == null ? day : DateUtils.dateOnly(date),
    entries ?? journal,
    objective,
    metrics == null ? visible : Set.unmodifiable(metrics),
    favorites == null ? saved : Set.unmodifiable(favorites),
    created == null ? personal : List.unmodifiable(created),
  );

  CoralSession select(CoralObjective? value) =>
      CoralSession._(day, journal, value, visible, saved, personal);

  CoralSession toggle(CoralMetric metric) => update(
    metrics: visible.contains(metric)
        ? ({...visible}..remove(metric))
        : {...visible, metric},
  );

  CoralSession bookmark(Food food) => update(
    favorites: saved.contains(food)
        ? ({...saved}..remove(food))
        : {...saved, food},
  );

  CoralSession move(Entry item, Meal? target) =>
      item.day != day || target == item.meal || !journal.entries.contains(item)
      ? this
      : update(entries: journal.move(item, target));

  CoralSession save(Entry item, {Entry? replacing}) {
    if (item.day != day || !item.amount.isFinite || item.amount <= 0) {
      return this;
    }
    if (replacing != null &&
        (replacing.day != day || !journal.entries.contains(replacing))) {
      return this;
    }
    final base = replacing == null ? journal : journal.move(replacing, null);
    return update(entries: base.add(item));
  }

  CoralTotals totals([Meal? meal]) {
    final entries = journal.items(day, meal);
    final actual = journal.total(day, meal);
    var combined = actual;
    for (final (first, second, pair) in combinations) {
      final left = entries.where((item) => item.food == first);
      final right = entries.where((item) => item.food == second);
      if (left.isEmpty && right.isEmpty) continue;
      if (left.length != right.length ||
          left.any((item) => item.amount != first.quantity) ||
          right.any((item) => item.amount != second.quantity)) {
        return CoralTotals(actual.calories, null);
      }
      combined +=
          Nutrition(0, pair.carbohydrate, pair.protein, pair.fat) *
          left.length.toDouble();
    }
    return CoralTotals(actual.calories, combined);
  }

  static bool partial(Food food) =>
      combinations.any((pair) => pair.$1 == food || pair.$2 == food);

  Iterable<Food> foods(CoralFilter filter) {
    if (filter == CoralFilter.saved) return saved;
    if (filter == CoralFilter.personal) return personal;
    return <Food>{
      for (final item in journal.entries.reversed) item.food,
      ...catalog,
    };
  }
}

String foodName(Copy copy, Food food) {
  if (!copy.portuguese || !CoralSession.catalog.contains(food)) {
    return food.name;
  }
  return switch (food.name) {
    'Pancakes with fruit' => 'Panquecas com frutas',
    'Coffee with milk' => 'Café com leite',
    'Rice and beans' => 'Arroz e feijão',
    'Grilled chicken' => 'Frango grelhado',
    'Greek yogurt' => 'Iogurte grego',
    _ => food.name,
  };
}

String mealName(Copy copy, Meal meal) =>
    meal is Snacks ? copy('Snack', 'Lanche') : copy.meal(meal);
String foodAmount(Copy copy, Food food, double value) {
  final number = copy.number(value);
  if (food.unit == 'unit') {
    return '$number ${value == 1 ? copy("unit", "unidade") : copy("units", "unidades")}';
  }
  final quantity = '$number ${food.unit}';
  if (value != food.quantity) return quantity;
  if (food == CoralSession.yogurt) {
    return '${copy("1 cup", "1 pote")} · $quantity';
  }
  if (food == CoralSession.rice) {
    return '${copy("1 plate", "1 prato")} · $quantity';
  }
  return quantity;
}
