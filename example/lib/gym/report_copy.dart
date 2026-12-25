import 'package:flutter/material.dart';

@immutable
sealed class ReportCopy {
  const ReportCopy();
  static ReportCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseReportCopy()
      : const EnglishReportCopy();
  bool get portuguese;
  String get workoutSummary =>
      portuguese ? "Resumo do treino" : "Workout summary";
  String get more =>
      portuguese ? "Mais com Gym WP Pro" : "More with Gym WP Pro";
  String get compare => portuguese ? "Compare os planos" : "Compare plans";
  String get offer => portuguese ? "Um ano de treinos" : "A year of workouts";
  String get estimate => portuguese
      ? "Exemplo de fadiga após o treino de segunda-feira."
      : "Example of fatigue after Monday’s workout.";
  String get estimateNote => portuguese
      ? "Níveis ilustrativos, sem cálculo de fadiga."
      : "Illustrative levels, no fatigue calculation.";
  List<String> get groups => portuguese
      ? const ["Peito e bíceps", "Costas e ombros", "Pernas e abdômen"]
      : const ["Chest and biceps", "Back and shoulders", "Legs and abs"];
  List<String> get muscleNames => portuguese
      ? const ["Peito", "Costas", "Pernas"]
      : const ["Chest", "Back", "Legs"];
  List<String> get levels => portuguese
      ? const ["Alta", "Moderada", "Baixa"]
      : const ["High", "Moderate", "Low"];
  String get fatigue => portuguese ? "Fadiga estimada" : "Estimated fatigue";
  String get last =>
      portuguese ? "Última sessão · Segunda-feira" : "Last session · Monday";
  String get volume => portuguese ? "Volume por sessão" : "Volume per session";
  List<String> get weeks => portuguese
      ? const ["22 mai", "29 mai", "5 jun", "12 jun"]
      : const ["May 22", "May 29", "Jun 5", "Jun 12"];
  String get recent => portuguese ? "Último volume" : "Last volume";
  String get illustrative => portuguese
      ? "Os valores ilustram o histórico de carga registrado."
      : "Values illustrate logged weight history.";
  String get history => portuguese ? "Ver histórico" : "View history";
  List<String> get totals => portuguese
      ? const ["Duração", "Volume", "Séries"]
      : const ["Duration", "Volume", "Sets"];
  String get repetitions => portuguese ? "Repetições" : "Repetitions";
  String get save => portuguese ? "Salvar treino" : "Save workout";
  String get saved => portuguese
      ? "Treino salvo nesta sessão"
      : "Workout saved for this session";
  String get period => portuguese ? "Últimas 6 semanas" : "Last 6 weeks";
  String get workouts => portuguese ? "treinos" : "workouts";
  String workoutCount(int count) =>
      count == 1 ? (portuguese ? '1 treino' : '1 workout') : '$count $workouts';
  String get combined =>
      portuguese ? 'Total com exemplos' : 'Total including samples';
  String breakdown(int sample, int local) => portuguese
      ? '$sample de exemplo + $local nesta sessão'
      : '$sample examples + $local this session';
  String get samplePeriod =>
      portuguese ? 'Exemplo · Últimas 6 semanas' : 'Sample · Last 6 weeks';
  List<String> get dates => portuguese
      ? const ["4 mai", "11", "18", "25", "1 jun", "8"]
      : const ["May 4", "11", "18", "25", "Jun 1", "8"];
  String get evolution =>
      portuguese ? "Evolução da carga" : "Weight progression";
  List<String> get axis => portuguese
      ? const ["1 mai", "22 mai", "12 jun"]
      : const ["May 1", "May 22", "Jun 12"];
  String get measure => portuguese ? "Medidas corporais" : "Body measurements";
  String get body => portuguese ? "Peso corporal" : "Body weight";
  String get records => portuguese ? "Registros" : "Records";
  List<String> get days => portuguese
      ? const ["12 de junho", "5 de junho"]
      : const ["June 12", "June 5"];
  String get photos => portuguese ? "Fotos de progresso" : "Progress photos";
  String get add => portuguese ? "Adicionar medida" : "Add measurement";
  String get preferences => portuguese ? "Preferências" : "Preferences";
  List<String> get settings => portuguese
      ? const ["Objetivo", "Tempo por treino", "Experiência", "Agenda"]
      : const ["Goal", "Workout duration", "Experience", "Schedule"];
  String get mass => portuguese ? "Massa muscular" : "Muscle gain";
  String get level => portuguese ? "Intermediário" : "Intermediate";
  String get account => portuguese ? "Conta" : "Account";
  String get health => portuguese ? "Dados de saúde" : "Health data";
  List<String> get features => portuguese
      ? const [
          "Registrar treinos",
          "Histórico",
          "Planos personalizados",
          "Fadiga muscular",
          "Treinos exclusivos",
        ]
      : const [
          "Log workouts",
          "History",
          "Personalized plans",
          "Muscle fatigue",
          "Exclusive workouts",
        ];
  String get renew => portuguese
      ? "R\$ 119,40 cobrados hoje. Renovação automática anual até o cancelamento."
      : "R\$ 119.40 billed today. Renews annually until canceled.";
  String get monthly => portuguese
      ? "R\$ 19,90 cobrados hoje. Renovação automática mensal até o cancelamento."
      : "R\$ 19.90 billed today. Renews monthly until canceled.";
  String get month => portuguese ? "Por mês" : "Per month";
  String get subscribe =>
      portuguese ? "Assinar plano anual" : "Subscribe annually";
  String get subscribeMonthly =>
      portuguese ? "Assinar plano mensal" : "Subscribe monthly";
  String get annual => portuguese ? "Plano anual" : "Annual plan";
  String get example =>
      portuguese ? "Oferta ilustrativa" : "Illustrative offer";
  String get special => portuguese ? "R\$ 89,40" : "R\$ 89.40";
  String get equivalent => portuguese
      ? "Equivale a R\$ 7,45 por mês"
      : "Equivalent to R\$ 7.45 per month";
  String get terms => portuguese
      ? "Uma cobrança de R\$ 89,40 hoje. Renovação automática pelo mesmo valor a cada ano até o cancelamento."
      : "One charge of R\$ 89.40 today. Renews automatically for the same amount each year until canceled.";
  String get restore => portuguese ? "Restaurar" : "Restore";
  String get accept =>
      portuguese ? "Assinar por R\$ 89,40" : "Subscribe for R\$ 89.40";
  String get skip => portuguese ? "Continuar grátis" : "Continue free";
  String get local => portuguese
      ? "Dados fictícios nesta demonstração local. Nenhum dado de saúde será lido ou enviado. Nenhuma cobrança será feita."
      : "Fictional data in this local demo. No health data is read or sent. No payment is made.";
  String get review => portuguese ? "Revisar treino" : "Review workout";
  String get now => portuguese ? "Nesta sessão" : "This session";
  String get pro => "Gym WP Pro";
  String quantity(int value) => value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => "${m[1]}${portuguese ? '.' : ','}",
  );
  String get sampleWeight => portuguese ? 'Exemplo' : 'Sample';
  String get entryOrder => portuguese
      ? 'Nesta sessão · por ordem de registro'
      : 'This session · in entry order';
  String scale(double low, double high) => portuguese
      ? 'Mín. ${weight(low)} · Máx. ${weight(high)}'
      : 'Min. ${weight(low)} · Max. ${weight(high)}';
  String entry(int number) => portuguese ? 'Registro $number' : 'Entry $number';
  String weightChart(List<double> values) {
    if (values.isEmpty) {
      return '$body · $sampleWeight. ${days.last}: ${weight(72.1)}. '
          '${days.first}: ${weight(72.4)}';
    }
    return [
      '$body · $entryOrder',
      for (final (index, value) in values.indexed)
        '${entry(index + 1)}: ${weight(value)}',
    ].join('. ');
  }

  String weight(double value) =>
      "${value.toString().replaceAll('.', portuguese ? ',' : '.')} kg";
  String summary(int count, int reps) => portuguese
      ? "$count ${count == 1 ? 'série' : 'séries'} · $reps ${reps == 1 ? 'repetição' : 'repetições'}"
      : "$count ${count == 1 ? 'set' : 'sets'} · $reps ${reps == 1 ? 'rep' : 'reps'}";
}

final class PortugueseReportCopy extends ReportCopy {
  const PortugueseReportCopy();
  @override
  bool get portuguese => true;
}

final class EnglishReportCopy extends ReportCopy {
  const EnglishReportCopy();
  @override
  bool get portuguese => false;
}
