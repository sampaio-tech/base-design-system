import 'package:flutter/material.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart'
    show Breakfast, Entry, Food, Journal, Lunch, Nutrition;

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
  static const order = [HealthHome(), HealthIntake(), HealthActions()];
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
  const HealthSession(this.day, this.journal);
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
    return HealthSession(today, journal);
  }
  final DateTime day;
  final Journal journal;
  Nutrition get total => journal.total(day);
  HealthSession select(DateTime value) =>
      HealthSession(DateUtils.dateOnly(value), journal);
  HealthSession save(Journal draft) => HealthSession(day, draft);
}

@immutable
final class HealthCopy {
  const HealthCopy(this.portuguese);
  factory HealthCopy.of(BuildContext context) =>
      HealthCopy(Localizations.localeOf(context).languageCode == 'pt');
  final bool portuguese;
  String call(String english, String translation) =>
      portuguese ? translation : english;
  String food(Food item) => call(item.name, switch (item.name) {
    'Greek yogurt' => 'Iogurte grego',
    'Grilled chicken' => 'Frango grelhado',
    _ => item.name,
  });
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
