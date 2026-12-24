import 'package:flutter/widgets.dart';
import 'macros_data.dart';
import 'illustration.dart';

final class Copy {
  const Copy(this.portuguese);
  factory Copy.of(BuildContext context) =>
      Copy(Localizations.localeOf(context).languageCode == 'pt');
  final bool portuguese;
  String call(String english, String translated) =>
      portuguese ? translated : english;
  String number(num value) {
    final text = value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
    return portuguese ? text.replaceAll('.', ',') : text;
  }

  String integer(int value) => value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}${call(",", ".")}',
  );
  String meal(Meal meal) => call(meal.english, meal.portuguese);
  List<String> get labels => portuguese
      ? ['Carboidratos', 'Proteínas', 'Gorduras']
      : ['Carbs', 'Protein', 'Fat'];
  List<String> get days => portuguese
      ? ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb']
      : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  String month(DateTime value) => (portuguese
      ? [
          'Janeiro',
          'Fevereiro',
          'Março',
          'Abril',
          'Maio',
          'Junho',
          'Julho',
          'Agosto',
          'Setembro',
          'Outubro',
          'Novembro',
          'Dezembro',
        ]
      : [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December',
        ])[value.month - 1];
  String get today => call('Today', 'Hoje');
  String date(DateTime value) => call(
    '${month(value).substring(0, 3)} ${value.day}',
    '${value.day} de ${month(value).substring(0, 3).toLowerCase()}.',
  );
  String get more => call('More options', 'Mais opções');
  String get add => call('Add', 'Adicionar');
  String get addFood => call('Add food', 'Adicionar alimento');
  String get search => call('Search', 'Procurar');
  String get edit => call('Edit', 'Editar');
  String get save => call('Save', 'Salvar');
  String get calories => call('Calories', 'Calorias');
  String get ofTotal => call('of', 'de');
  String get adjust => call('Edit macronutrients', 'Editar macronutrientes');
  String get distribution =>
      call('Meal distribution', 'Distribuição das refeições');
  String get changeMeals =>
      call('Edit meal distribution', 'Editar distribuição das refeições');
  String get other =>
      call('Other nutrient goals', 'Outras metas de nutrientes');
  String get goal => call('Calorie goal', 'Meta de calorias');
  String get weight => call('Weight', 'Peso');
  String get water => call('Water goal', 'Meta de água');
  String get analysis => call('Analysis', 'Análise');
  String get settings => call('Diary settings', 'Configurações do diário');
  String get usual => call('Default', 'Por padrão');
  String get quantity => call('Amount', 'Quantidade');
  String get move => call('Move to', 'Mover para');
  String get remove => call('Remove', 'Remover');
  String get coffee => call('Coffee', 'Café');
  String get options => call('Day menu', 'Menu do dia');
  String get calendar => call('Calendar', 'Calendário');
  String get servings => call('servings', 'porções');
  String unit(String value) => value == 'g'
      ? call('grams', 'gramas')
      : value == 'ml'
      ? call('milliliters', 'mililitros')
      : servings;
  String summary(Nutrition value) => [
    '${number(value.calories)} kcal',
    for (final (index, grams) in value.grams.indexed)
      '${labels[index]} · ${number(grams)} g',
  ].join('\n');
  Food get rice => Food(
    call('Cooked rice', 'Arroz cozido'),
    call('Rice', 'Arroz'),
    180,
    'g',
    const Nutrition(216.7, 38.6, 3.2, 5.5),
    Illustration.rice,
  );
  List<Food> get library => [
    Food(
      call('Filter coffee', 'Café coado'),
      call('1 cup', '1 xícara'),
      150,
      'ml',
      const Nutrition(3, .5, .2, 0),
      Illustration.cup,
    ),
    Food(
      call('Espresso coffee', 'Café expresso'),
      call('1 shot', '1 dose'),
      30,
      'ml',
      const Nutrition(2, .3, .1, 0),
      Illustration.beans,
    ),
    Food(
      call('Coffee with milk', 'Café com leite'),
      call('1 cup', '1 xícara'),
      200,
      'ml',
      const Nutrition(63, 5, 4, 3),
      Illustration.milk,
    ),
    Food(
      call('Coffee with sugar', 'Café com açúcar'),
      call('1 cup', '1 xícara'),
      150,
      'ml',
      const Nutrition(23, 5.5, .2, 0),
      Illustration.sugar,
    ),
    Food(
      'Cappuccino',
      call('1 cup', '1 xícara'),
      180,
      'ml',
      const Nutrition(96, 11, 4, 4),
      Illustration.coffee,
    ),
    Food(
      call('Instant coffee', 'Café solúvel'),
      call('1 teaspoon', '1 colher de chá'),
      2,
      'g',
      const Nutrition(6, 1, .5, 0),
      Illustration.beans,
    ),
    rice,
    Food(
      call('Apple', 'Maçã'),
      call('1 fruit', '1 fruta'),
      100,
      'g',
      const Nutrition(52, 14, .3, .2),
      Illustration.apple,
    ),
  ];
  Journal example(DateTime day) => const Journal.empty()
      .add(
        Entry(
          day,
          const Breakfast(),
          Food(
            coffee,
            coffee,
            500,
            'ml',
            const Nutrition(75, 12.5, 3.5, 1),
            Illustration.coffee,
          ),
          500,
        ),
      )
      .add(
        Entry(
          day,
          const Lunch(),
          Food(
            call('Watermelon energy drink', 'Energético de melancia'),
            call('Drink', 'Bebida'),
            500,
            'ml',
            const Nutrition(190, 45.2, 0, 0),
            Illustration.can,
          ),
          500,
        ),
      );
}
