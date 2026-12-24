import 'package:flutter/material.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart'
    show Breakfast, Entry, Food, Journal, Lunch, Nutrition;

part 'health_activity.dart';

typedef HealthRoute = ({HealthPresentation presentation, HealthStage stage});

sealed class HealthPresentation {
  const HealthPresentation(this.name, this.prefix);
  final String name, prefix;
  static const order = [HealthStandard(), HealthIcons()];
}

final class HealthStandard extends HealthPresentation {
  const HealthStandard() : super('MacroSecret Saúde', 'health');
}

final class HealthIcons extends HealthPresentation {
  const HealthIcons() : super('MacroSecret Saúde Icons', 'healthIcons');
}

sealed class HealthStage {
  const HealthStage(this.english, this.portuguese);
  final String english, portuguese;
  static const order = [
    HealthHome(),
    HealthIntake(),
    HealthActions(),
    HealthFavorites(),
    HealthManual(),
    HealthReview(),
    WeeklyOverview(),
    CalorieReport(),
    MacronutrientReport(),
    HealthLibrary(),
    HealthMedals(),
    HealthChallenge(),
    HealthCamera(),
    HealthAnalysis(),
    HealthTextEntry(),
    HealthEnergy(),
    HealthHeart(),
    HealthVoice(),
  ];
}

final class HealthHome extends HealthStage {
  const HealthHome() : super('Home', 'Início');
}

final class HealthIntake extends HealthStage {
  const HealthIntake() : super('Daily intake', 'Consumo diário');
}

final class HealthActions extends HealthStage {
  const HealthActions() : super('Quick actions', 'Ações rápidas');
}

final class HealthFavorites extends HealthStage {
  const HealthFavorites() : super('My favorites', 'Meus favoritos');
}

final class HealthManual extends HealthStage {
  const HealthManual() : super('Manual entry', 'Registro manual');
}

final class HealthReview extends HealthStage {
  const HealthReview() : super('Meal review', 'Revisão da refeição');
}

sealed class HealthReport extends HealthStage {
  const HealthReport(super.english, super.portuguese);
}

final class WeeklyOverview extends HealthReport {
  const WeeklyOverview() : super('Weekly overview', 'Visão semanal');
}

final class CalorieReport extends HealthReport {
  const CalorieReport() : super('Calories', 'Calorias');
}

final class MacronutrientReport extends HealthReport {
  const MacronutrientReport() : super('Macronutrients', 'Macronutrientes');
}

final class HealthCamera extends HealthStage {
  const HealthCamera() : super('Camera preview', 'Câmera');
}

final class HealthAnalysis extends HealthStage {
  const HealthAnalysis() : super('Example analysis', 'Análise de exemplo');
}

final class HealthTextEntry extends HealthStage {
  const HealthTextEntry() : super('Text entry', 'Registro por texto');
}

final class HealthEnergy extends HealthStage {
  const HealthEnergy() : super('Energy', 'Energia');
}

final class HealthHeart extends HealthStage {
  const HealthHeart() : super('Heart health', 'Saúde do coração');
}

final class HealthVoice extends HealthStage {
  const HealthVoice() : super('Voice', 'Voz');
}

@immutable
final class HealthDraft {
  const HealthDraft(this.day, this.description);
  final DateTime day;
  final String description;
}

sealed class LoggingMethod {
  const LoggingMethod();
}

final class PhotoMethod extends LoggingMethod {
  const PhotoMethod();
}

final class VoiceMethod extends LoggingMethod {
  const VoiceMethod();
}

final class FavoritesMethod extends LoggingMethod {
  const FavoritesMethod();
}

@immutable
final class HealthSession {
  const HealthSession._(this.day, this.journal, this.favorites, this.activity);
  final ActivityHistory activity;
  HealthSession withActivity(ActivityHistory value) =>
      HealthSession._(day, journal, favorites, value);
  final List<HealthProduct> favorites;
  static final today = DateUtils.dateOnly(DateTime.now());
  static const goal = 2000;
  static const foods = [
    Food(
      'Greek yogurt',
      '',
      170,
      'g',
      Nutrition(150, 15, 12, 2),
      Illustration.milk,
    ),
    Food('Banana', '', 1, '', Nutrition(100, 30, 1, 0), Illustration.apple),
    Food(
      'Grilled chicken',
      '',
      150,
      'g',
      Nutrition(320, 8, 45, 12),
      Illustration.dinner,
    ),
  ];
  static const meals = [Breakfast(), Lunch()];
  factory HealthSession.seed() {
    var journal = const Journal.empty();
    for (final food in foods) {
      final meal = food == foods.last ? const Lunch() : const Breakfast();
      journal = journal.add(Entry(today, meal, food, food.quantity));
    }
    return HealthSession._(
      today,
      journal,
      List.unmodifiable([
        HealthProduct.pancakes,
        for (final food in foods) HealthProduct.known(food),
        const HealthProduct.partial('Scrambled eggs', 2, 'unit', 156),
        const HealthProduct.partial('Whole wheat bread', 1, 'slice', 68),
        const HealthProduct.partial('Brown rice', 100, 'g', 124),
      ]),
      ActivityHistory.seed(),
    );
  }
  final DateTime day;
  final Journal journal;
  Nutrition get total => journal.total(day);
  HealthSession select(DateTime value) =>
      HealthSession._(DateUtils.dateOnly(value), journal, favorites, activity);
  HealthSession save(Journal draft) =>
      HealthSession._(day, draft, favorites, activity);

  HealthSession record(Entry entry, HealthProduct? source, bool starred) {
    if (entry.day != day) throw StateError('Selected day changed');
    final product = source != null && source.food == entry.food
        ? source
        : HealthProduct.known(entry.food);
    final existing = favorites.contains(source);
    return HealthSession._(
      day,
      journal.add(entry),
      List.unmodifiable([
        for (final item in favorites)
          if (item != source) item else if (starred) product,
        if (!existing && starred) product,
      ]),
      activity,
    );
  }
}

@immutable
final class HealthCopy {
  const HealthCopy(this.portuguese);
  factory HealthCopy.of(BuildContext context) =>
      HealthCopy(Localizations.localeOf(context).languageCode == 'pt');
  final bool portuguese;
  String call(String english, String translation) =>
      portuguese ? translation : english;
  String food(Food item) => name(item.name);
  String name(String value) => call(value, switch (value) {
    'Pancakes with berries' => 'Panquecas com frutas',
    'Scrambled eggs' => 'Ovos mexidos',
    'Whole wheat bread' => 'Pão integral',
    'Brown rice' => 'Arroz integral',
    'Greek yogurt' => 'Iogurte grego',
    'Grilled chicken' => 'Frango grelhado',
    _ => value,
  });
  String decimal(double value) {
    final digits = value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    return portuguese ? digits.replaceAll('.', ',') : digits;
  }

  String unit(String value, double amount) => switch (value) {
    'g' => 'g',
    'slice' => amount == 1 ? call('slice', 'fatia') : call('slices', 'fatias'),
    _ => amount == 1 ? call('unit', 'unidade') : call('units', 'unidades'),
  };

  String number(num value) => value.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}${call(",", ".")}',
  );
  String energy(num value) => '${number(value)} kcal';
  String get cancel => call('Cancel', 'Cancelar');
  String get add => call('Log food', 'Registrar alimento');
  String get favorites => call('Favorites', 'Favoritos');
  String get today => call('Today', 'Hoje');
  String get preview => call('Demo', 'Demonstração');
  String get report => call('Food report', 'Relatório alimentar');
  String get unavailable => call(
    'This preview only shows sample data. No services or sensors are connected.',
    'Esta demonstração usa dados de exemplo. Não há serviços ou sensores conectados.',
  );
}

@immutable
final class HealthProduct {
  const HealthProduct.partial(
    this.name,
    this.quantity,
    this.unit,
    this.calories,
  ) : food = null;
  HealthProduct.known(Food value)
    : food = value,
      name = value.name,
      quantity = value.quantity,
      unit = value.unit,
      calories = value.nutrition.calories;
  final String name, unit;
  final double quantity, calories;
  final Food? food;
  static const components = [
    ('Pancakes with berries', 'Pancakes', 'Panquecas', 140, 340),
    ('Berries', 'Berries', 'Frutas vermelhas', 40, 20),
  ];
  static final pancakes = HealthProduct.known(
    const Food(
      'Pancakes with berries',
      '',
      180,
      'g',
      Nutrition(360, 54, 13.5, 10),
      Illustration.bowl,
    ),
  );
  static final manual = HealthProduct.known(
    const Food(
      'Greek yogurt',
      '',
      170,
      'g',
      Nutrition(150, 20, 12, 4),
      Illustration.milk,
    ),
  );
}

double? portionNumber(String input, {bool allowZero = false}) {
  final value = input.trim();
  if (!RegExp(r'^\d{1,6}([.,]\d{1,3})?$').hasMatch(value)) return null;
  final parsed = double.parse(value.replaceAll(',', '.'));
  return parsed > 0 || allowZero ? parsed : null;
}
