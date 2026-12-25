import 'package:flutter/material.dart';
import 'copy.dart';
import 'lunch_plan.dart';

@immutable
sealed class Concept {
  const Concept(this.title);
  final String title;
  static Concept of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ConceptWidget>()?.concept ??
      const MacroSecret();
  String headline(JourneyCopy copy) => switch (this) {
    MacroSecret() => copy.benefits,
    Fitness() =>
      copy.portuguese
          ? 'Planeje a semana do\nseu jeito'
          : 'Plan the week\nyour way',
    Camera() =>
      copy.portuguese
          ? 'Da foto ao diário em\npoucos toques'
          : 'From photo to diary\nin a few taps',
    Menu() =>
      copy.portuguese
          ? 'Um cardápio que cabe\nna sua rotina'
          : 'A menu that fits\nyour routine',
  };
  List<String> features(JourneyCopy copy) => switch (this) {
    MacroSecret() => [
      copy.manual,
      copy.summary,
      copy.photo,
      copy.voice,
      copy.weekly,
    ],
    Fitness() =>
      copy.portuguese
          ? [
              'Diário alimentar',
              'Registro de água',
              'Plano de refeições',
              'Metas por refeição',
              'Análise de hábitos',
            ]
          : [
              'Food diary',
              'Water log',
              'Meal plan',
              'Meal goals',
              'Habit analysis',
            ],
    Camera() => [
      copy.manual,
      ...copy.portuguese
          ? [
              'Calorias do dia',
              'Análise por foto',
              'Ajuste de porções',
              'Macros por prato',
            ]
          : [
              'Daily calories',
              'Photo analysis',
              'Portion adjustment',
              'Macros per plate',
            ],
    ],
    Menu() =>
      copy.portuguese
          ? [
              'Diário alimentar',
              'Registro de água',
              'Cardápio semanal',
              'Trocas de alimentos',
              'Lista de compras',
            ]
          : [
              'Food diary',
              'Water log',
              'Weekly menu',
              'Food swaps',
              'Shopping list',
            ],
  };
  (String, String) timeline(
    JourneyCopy copy, {
    LunchPlan lunchPlan = const PendingLunchPlan(),
  }) => switch (this) {
    MacroSecret() => (copy.todayDetail, copy.sixDetail),
    Fitness() => (
      switch (lunchPlan) {
        PendingLunchPlan() => copy.lunchExample,
        DeferredLunchPlan() => copy.lunchesDeferred,
        ConfirmedLunchPlan(:final days) => copy.chosenLunches(days.length),
      },
      copy.portuguese
          ? 'Confira quantos almoços você registrou e ajuste o plano.'
          : 'Review your lunch log and adjust the plan.',
    ),
    Camera() =>
      copy.portuguese
          ? (
              'Tire uma foto e confira os alimentos identificados.',
              'Compare as estimativas com as porções que você ajustou.',
            )
          : (
              'Take a photo and review the items.',
              'Compare estimates with your adjusted servings.',
            ),
    Menu() =>
      copy.portuguese
          ? (
              'Monte um cardápio com quatro refeições por dia.',
              'Troque um ingrediente e confira a lista de compras atualizada.',
            )
          : (
              'Plan four meals per day.',
              'Swap an ingredient and review your shopping list.',
            ),
  };
}

final class MacroSecret extends Concept {
  const MacroSecret({this.photograph}) : super('MacroSecret');
  final ImageProvider<Object>? photograph;
}

final class Fitness extends Concept {
  const Fitness() : super('MyFitnessPal');
}

final class Camera extends Concept {
  const Camera({this.photograph}) : super('Cal AI');
  final ImageProvider<Object>? photograph;
}

final class Menu extends Concept {
  const Menu() : super('Alimente-se');
}

final class ConceptWidget extends InheritedWidget {
  const ConceptWidget({super.key, required super.child, required this.concept});
  final Concept concept;
  @override
  bool updateShouldNotify(ConceptWidget oldWidget) =>
      concept != oldWidget.concept;
}
