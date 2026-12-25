import 'gym_stage.dart';
import 'package:flutter/material.dart';

@immutable
sealed class GymCopy {
  const GymCopy();
  static GymCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseGymCopy()
      : const EnglishGymCopy();
  bool get portuguese;
  String get start => portuguese ? 'Montar meu plano' : 'Build my plan';
  String get explore => portuguese ? 'Explorar treinos' : 'Explore workouts';
  String get login => portuguese ? 'Entrar' : 'Sign in';
  String get banner => portuguese ? 'Seu plano de academia' : 'Your gym plan';
  String get skip => portuguese ? 'Pular' : 'Skip';
  String get plan => portuguese ? 'Seu plano' : 'Your plan';
  String get reminders => portuguese ? 'Lembretes' : 'Reminders';
  String get progress => portuguese ? 'de' : 'of';
  String get duration => portuguese ? 'Tempo por treino' : 'Workout duration';
  String get cardio => portuguese ? 'Incluir cardio' : 'Include cardio';
  String get weekly => portuguese ? 'No plano semanal' : 'In the weekly plan';
  String get alert =>
      portuguese ? 'Avisar 15 minutos antes' : 'Remind me 15 minutes before';
  String get weeklyReport => portuguese ? 'Resumo da semana' : 'Weekly summary';
  String get sunday => portuguese ? 'Todo domingo' : 'Every Sunday';
  String get health =>
      portuguese ? 'Conectar dados de saúde' : 'Connect health data';
  String get training => portuguese ? 'Treino' : 'Workout';
  String get edit => portuguese ? 'Editar plano' : 'Edit plan';
  String get demo => portuguese
      ? 'Demonstração local. Nenhuma conta, notificação ou serviço externo será ativado.'
      : 'Local demo. No account, notifications or external services will be activated.';
  String get saved => portuguese
      ? 'Preferências salvas nesta sessão'
      : 'Preferences saved for this session';
  String get frequency => portuguese ? '3 dias por semana' : '3 days a week';
  String get session => portuguese ? 'por sessão' : 'per session';
  String get easyGoal => portuguese ? 'Ganho de massa' : 'Muscle gain';
  String get priority => portuguese ? 'Prioridade para' : 'Focus on';
  String get and => portuguese ? ' e ' : ' and ';
  String cardioDay(String day) =>
      portuguese ? ', com cardio na $day' : ', with cardio on $day';
  List<String> get entries => portuguese
      ? const [
          'Boas-vindas',
          'Objetivo',
          'Desafio',
          'Músculos',
          'Experiência',
          'Equipamentos',
          'Agenda',
          'Resumo',
          'Lembretes',
          'Meu plano',
          'Programas',
          'Detalhes do dia',
          'Catálogo',
          'Demonstração',
          'Descanso',
          'Fadiga muscular',
          'Peito',
          'Resumo',
          'Progresso',
          'Medidas',
          'Perfil',
          'Mais com Gym WP Pro',
          'Compare os planos',
          'Um ano de treinos',
        ]
      : const [
          'Welcome',
          'Goal',
          'Challenge',
          'Muscles',
          'Experience',
          'Equipment',
          'Schedule',
          'Summary',
          'Reminders',
          'My plan',
          'Programs',
          'Day details',
          'Catalog',
          'Exercise',
          'Rest',
          'Muscle fatigue',
          'Chest',
          'Summary',
          'Progress',
          'Measurements',
          'Profile',
          'More with Gym WP Pro',
          'Compare plans',
          'A year of workouts',
        ];
  List<String> get questions => portuguese
      ? const [
          'Como você quer\ntreinar?',
          'Qual é seu objetivo\nprincipal?',
          'O que dificulta sua\nrotina?',
          'Quais regiões quer\npriorizar?',
          'Há quanto tempo você\ntreina?',
          'Onde você vai treinar?',
          'Quais dias funcionam\npara você?',
          'Seu plano',
          'Receba um aviso antes\ndo treino',
        ]
      : const [
          'How do you want to train?',
          'What is your main goal?',
          'What gets in the way?',
          'Which areas do you want to target?',
          'How long have you trained?',
          'Where will you train?',
          'Which days work for you?',
          'Your plan',
          'Get a reminder before your workout',
        ];
  List<String> get hints => portuguese
      ? const [
          'Escolha o objetivo, os equipamentos e os dias\nque cabem na sua semana.',
          'Vamos usar essa escolha para organizar seu\nplano.',
          'Marque as opções que fazem sentido para\nvocê.',
          'Escolha uma ou mais regiões.',
          'Escolha a opção mais próxima da sua rotina.',
          'O local aparece no resumo e não altera os exercícios do exemplo.',
          'Defina três dias para começar.',
        ]
      : const [
          'Choose a goal, equipment and days that fit your week.',
          'We’ll use your goal to organize your plan.',
          'Select the options that apply to you.',
          'Choose one or more areas.',
          'Pick the option closest to your routine.',
          'Location is shown in the summary and does not change the sample exercises.',
          'Pick three days to get started.',
        ];
  String sampleEquipment(Iterable<String> tools) {
    final label = portuguese
        ? 'Exemplo sem adaptação ao local'
        : 'Sample exercises are not tailored to the location';
    return "$label\n${tools.toSet().join(' · ')}";
  }

  List<String> get experience => portuguese
      ? const [
          'Pouca experiência com os\nmovimentos',
          'Conheço os exercícios básicos',
          'Costumo planejar minhas séries',
        ]
      : const [
          'Little experience with the movements',
          'I know the basic exercises',
          'I usually plan my sets',
        ];
  List<List<String>> get options => portuguese
      ? const [
          [
            'Ganhar massa muscular',
            'Ganhar força',
            'Melhorar o condicionamento',
            'Reduzir peso',
          ],
          [
            'Pouco tempo',
            'Não sei quais exercícios fazer',
            'Não vejo meu progresso',
            'Falta de motivação',
          ],
          ['Peito', 'Costas', 'Braços', 'Pernas', 'Abdômen'],
          ['Estou começando', 'Já tenho prática', 'Treino há bastante tempo'],
          ['Academia completa', 'Academia do prédio', 'Em casa'],
        ]
      : const [
          [
            'Build muscle',
            'Gain strength',
            'Improve conditioning',
            'Lose weight',
          ],
          [
            'Not enough time',
            'Unsure which exercises to do',
            'No visible progress',
            'Lack of motivation',
          ],
          ['Chest', 'Back', 'Arms', 'Legs', 'Abs'],
          ['Just starting', 'Some experience', 'Experienced'],
          ['Full gym', 'Building gym', 'Home'],
        ];
  List<String> get days => portuguese
      ? const [
          'Segunda-feira',
          'Terça-feira',
          'Quarta-feira',
          'Quinta-feira',
          'Sexta-feira',
          'Sábado',
          'Domingo',
        ]
      : const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
  List<String> get workouts => portuguese
      ? const ['Superiores', 'Inferiores', 'Corpo inteiro']
      : const ['Upper body', 'Lower body', 'Full body'];
  List<String> get details => portuguese
      ? const ['Peito, costas e braços', 'Pernas e glúteos', 'Força e cardio']
      : const [
          'Chest, back and arms',
          'Legs and glutes',
          'Strength and cardio',
        ];
  String action(GymStage stage) => switch (stage) {
    GymWelcome() => start,
    GymSchedule() => portuguese ? 'Gerar meu plano' : 'Generate my plan',
    GymSummary() => portuguese ? 'Usar este plano' : 'Use this plan',
    GymReminders() => portuguese ? 'Salvar preferências' : 'Save preferences',
    _ => portuguese ? 'Continuar' : 'Continue',
  };
}

final class EnglishGymCopy extends GymCopy {
  const EnglishGymCopy();
  @override
  bool get portuguese => false;
}

final class PortugueseGymCopy extends GymCopy {
  const PortugueseGymCopy();
  @override
  bool get portuguese => true;
}
