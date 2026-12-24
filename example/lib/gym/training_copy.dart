import 'package:flutter/material.dart';

@immutable
sealed class TrainingCopy {
  const TrainingCopy();
  static TrainingCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseTrainingCopy()
      : const EnglishTrainingCopy();
  bool get portuguese;
  String get myPlan => portuguese ? 'Meu plano' : 'My plan';
  String get start => portuguese ? 'Começar treino' : 'Start workout';
  String get begin => portuguese ? 'Iniciar treino' : 'Begin workout';
  String get fatigue =>
      portuguese ? 'Ver fadiga muscular' : 'View muscle fatigue';
  String get today => portuguese ? 'Hoje' : 'Today';
  String get days => portuguese ? '3 dias' : '3 days';
  String get week => portuguese ? 'Semana' : 'Week';
  String get workout => portuguese ? 'Treino' : 'Workout';
  String get mass => portuguese ? 'Massa' : 'Mass';
  String get search => portuguese ? 'Buscar exercício' : 'Search exercises';
  String get programs => portuguese ? 'Buscar treino' : 'Search workouts';
  String get sets => portuguese ? 'Séries de trabalho' : 'Working sets';
  String get add => portuguese ? 'Adicionar série' : 'Add set';
  String get complete => portuguese ? 'Concluir série' : 'Finish set';
  String get rest => portuguese ? 'Descanso' : 'Rest';
  String get timer => portuguese ? 'Intervalo' : 'Rest timer';
  String get resume => portuguese ? 'Retomar exercício' : 'Resume exercise';
  String get pause => portuguese ? 'Pausar' : 'Pause';
  String get play => portuguese ? 'Retomar' : 'Resume';
  String get remaining => portuguese ? 'Restante' : 'Remaining';
  String get swap => portuguese ? 'Trocar exercício' : 'Replace exercise';
  String get favorite => portuguese ? 'Favorito' : 'Favorite';
  String get frontView => portuguese ? 'Frente' : 'Front';
  String get backView => portuguese ? 'Costas' : 'Back';
  String setCount(int total) => portuguese
      ? "$total ${total == 1 ? 'série' : 'séries'}"
      : "$total ${total == 1 ? 'set' : 'sets'}";
  String planCount(int exercises, int total) => portuguese
      ? '$exercises exercícios · ${setCount(total)}'
      : '$exercises exercises · ${setCount(total)}';
  String get empty => portuguese ? 'Nenhum resultado' : 'No results';
  String get bar => portuguese ? 'Barra' : 'Barbell';
  String get equipment => portuguese ? 'Equipamento' : 'Equipment';
  String get completed => portuguese ? 'Séries concluídas' : 'Completed sets';
  String get set => portuguese ? 'Série' : 'Set';
  String get outOf => portuguese ? 'de' : 'of';
  String get change => portuguese ? 'Alterar' : 'Change';
  List<String> get tabs => portuguese
      ? const ['Plano', 'Treinos', 'Exercícios', 'Progresso', 'Perfil']
      : const ['Plan', 'Workouts', 'Exercises', 'Progress', 'Profile'];
  List<String> get filters => portuguese
      ? const ['Todos', 'Força', 'Cardio']
      : const ['All', 'Strength', 'Cardio'];
  List<String> get catalog => portuguese
      ? const ['Todos', 'Músculo', 'Equipamento']
      : const ['All', 'Muscle', 'Equipment'];
  List<String> get titles => portuguese
      ? const ['Força com barra', 'Treino em casa', 'Corrida e resistência']
      : const ['Barbell strength', 'Home workout', 'Running and endurance'];
  List<String> get hints => portuguese
      ? const [
          'Academia · 4 semanas',
          'Peso corporal · 3 semanas',
          'Ao ar livre · 6 semanas',
        ]
      : const ['Gym · 4 weeks', 'Bodyweight · 3 weeks', 'Outdoors · 6 weeks'];
  List<String> get exercises => portuguese
      ? const [
          'Agachamento livre',
          'Barra fixa',
          'Supino reto',
          'Levantamento terra',
          'Remada curvada',
          'Rosca direta',
          'Puxada alta',
        ]
      : const [
          'Squat',
          'Pull-up',
          'Bench press',
          'Deadlift',
          'Bent-over row',
          'Biceps curl',
          'Lat pulldown',
        ];
  List<String> get muscles => portuguese
      ? const [
          'Quadríceps',
          'Costas',
          'Peito',
          'Posteriores',
          'Costas',
          'Bíceps',
          'Costas',
        ]
      : const [
          'Quadriceps',
          'Back',
          'Chest',
          'Hamstrings',
          'Back',
          'Biceps',
          'Back',
        ];
  List<String> get tools => portuguese
      ? const [
          'Barra',
          'Peso corporal',
          'Barra',
          'Barra',
          'Halteres',
          'Barra',
          'Polia',
        ]
      : const [
          'Barbell',
          'Bodyweight',
          'Barbell',
          'Barbell',
          'Dumbbells',
          'Barbell',
          'Cable',
        ];
  List<String> get columns => portuguese
      ? const ['Série', 'Anterior', 'kg', 'Reps']
      : const ['Set', 'Previous', 'kg', 'Reps'];
}

final class EnglishTrainingCopy extends TrainingCopy {
  const EnglishTrainingCopy();
  @override
  bool get portuguese => false;
}

final class PortugueseTrainingCopy extends TrainingCopy {
  const PortugueseTrainingCopy();
  @override
  bool get portuguese => true;
}
