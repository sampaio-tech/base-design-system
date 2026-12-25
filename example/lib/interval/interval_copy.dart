import 'package:flutter/material.dart';

sealed class IntervalCopy {
  const IntervalCopy();
  static IntervalCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseIntervalCopy()
      : const EnglishIntervalCopy();
  bool get portuguese;
  List<String> get entries => portuguese
      ? const [
          "Rotinas",
          "Prévia",
          "Aquecimento",
          "Esforço",
          "Recuperação",
          "Volta à calma",
          "Em pausa",
          "Controles",
          "Encerramento",
          "Conclusão",
          "Tempos",
          "Atividade",
          "Boas-vindas",
          "Modalidade",
          "Avisos",
          "Início",
          "Rotina selecionada",
          "Nova rotina",
          "Duração",
          "Aparência",
          "Ajustes",
          "Aquecimento",
          "Esforço",
          "Recuperação",
          "Treino pausado",
          "Volta à calma",
          "Resumo",
          "Calendário",
          "Semana",
          "Widgets",
          "Benefícios",
          "Comparação",
          "Revisão",
        ]
      : const [
          "Routines",
          "Preview",
          "Warm-up",
          "Work",
          "Recovery",
          "Cooldown",
          "Paused",
          "Controls",
          "End",
          "Completed",
          "Times",
          "Activity",
          "Welcome",
          "Sports",
          "Alerts",
          "Home",
          "Selected routine",
          "New routine",
          "Duration",
          "Appearance",
          "Settings",
          "Warm-up",
          "Work",
          "Recovery",
          "Paused",
          "Cooldown",
          "Summary",
          "Calendar",
          "Week",
          "Widgets",
          "Benefits",
          "Comparison",
          "Review",
        ];
  List<String> get phases => portuguese
      ? const [
          "Aquecimento",
          "Esforço",
          "Recuperação",
          "Volta à calma",
          "Pausa entre ciclos",
        ]
      : const [
          "Warm-up",
          "Work",
          "Recovery",
          "Cooldown",
          "Break between cycles",
        ];
  List<String> get sports => portuguese
      ? const ["Tabata", "Corrida", "Circuito", "Natação", "Boxe"]
      : const ["Tabata", "Running", "Circuit", "Swimming", "Boxing"];
  List<String> get tabs => portuguese
      ? const ["Treinos", "Histórico", "Ajustes"]
      : const ["Workouts", "History", "Settings"];
  String get preview =>
      portuguese ? "Watch · Prévia em Flutter" : "Watch · Flutter preview";
  String get demo => portuguese
      ? "Demonstração local silenciosa com dados ilustrativos. Sem acesso ao dispositivo, sincronização ou compras."
      : "Silent local demo with sample data. No device access, syncing or purchases.";
  String get paused => portuguese ? "Em pausa" : "Paused";
  String get round => portuguese ? "Série" : "Set";
  String get cycle => portuguese ? "Ciclo" : "Cycle";
  String get rounds => portuguese ? "Séries" : "Sets";
  String get cycles => portuguese ? "Ciclos" : "Cycles";
  String get work => portuguese ? "Esforços" : "Work intervals";
  String get samplePulse => portuguese ? 'BPM · exemplo' : 'BPM · sample';
  String get unavailablePulse =>
      portuguese ? 'BPM não medido' : 'BPM not measured';
  String get bpm => portuguese ? "BPM médios" : "Avg BPM";
  String get time => portuguese ? "Tempo total" : "Total time";
  String get other => portuguese ? "Outras fases" : "Other phases";
  String get start => portuguese ? "Iniciar" : "Start";
  List<String> get controls => portuguese
      ? const ["Anterior", "Próxima", "Encerrar", "Retomar"]
      : const ["Previous", "Next", "End", "Resume"];
  String get end => portuguese ? "Encerrar treino?" : "End workout?";
  String get resume => portuguese ? "Continuar" : "Continue";
  String get done => portuguese ? "Concluído" : "Completed";
  String get summary => portuguese ? "Resumo" : "Summary";
  String get week => portuguese ? "Semana" : "Week";
  String get duration => portuguese ? "Duração" : "Duration";
  String get close => portuguese ? "Fechar" : "Close";
  String get welcome => portuguese
      ? "Cada intervalo no seu ritmo"
      : "Every interval at your pace";
  String get intro => portuguese
      ? "Defina os tempos de esforço e recuperação. O timer avisa quando é hora de trocar."
      : "Set your work and recovery times. The timer tells you when to switch.";
  String get setup => portuguese ? "Configurar treino" : "Set up workout";
  String get ready => portuguese ? "Usar rotina pronta" : "Use a preset";
  String get your => portuguese ? "Seu treino" : "Your workout";
  String get skip => portuguese ? "Pular" : "Skip";
  String get question =>
      portuguese ? "Como você costuma treinar?" : "How do you normally train?";
  String get choose => portuguese
      ? "Escolha as atividades que quer ver primeiro."
      : "Choose the activities you want to see first.";
  String get prefs => portuguese ? "Preferências" : "Preferences";
  String get alerts => portuguese
      ? "Como avisar quando a fase mudar?"
      : "How should we signal a phase change?";
  List<String> get toggles => portuguese
      ? const [
          "Sinal sonoro",
          "Vibração",
          "Contagem falada",
          "Pausar no descanso",
          "Manter tela ligada",
        ]
      : const [
          "Sound cue",
          "Vibration",
          "Spoken countdown",
          "Rest pause",
          "Keep screen on",
        ];
  List<String> get details => portuguese
      ? const [
          "Um toque a cada mudança",
          "Alerta no pulso",
          "Últimos três segundos",
          "Retomar manualmente",
          "Durante a contagem",
        ]
      : const [
          "One tone per change",
          "Wrist alert",
          "Last three seconds",
          "Resume manually",
          "During countdown",
        ];
  String get tone => portuguese ? "Som do intervalo" : "Interval sound";
  List<String> get sounds =>
      portuguese ? const ["Bipe curto", "Sino"] : const ["Short beep", "Bell"];
  String get healthNote => portuguese
      ? "Se quiser ver os batimentos no relógio, autorize o acesso no app Saúde."
      : "To see your heart rate on your watch, allow access in the Health app.";
  String get finish => portuguese ? "Concluir" : "Finish";
  String get sampleWeek => portuguese ? 'Semana de exemplo' : 'Sample week';
  String get sampleRecords => portuguese ? 'Exemplos' : 'Samples';
  String get localRecords => portuguese ? 'Nesta sessão' : 'This session';
  String get unclassified =>
      portuguese ? 'Sem modalidade' : 'No sport selected';
  String get previousMonth => portuguese ? 'Mês anterior' : 'Previous month';
  String get nextMonth => portuguese ? 'Próximo mês' : 'Next month';
  String workoutCount(int count) => count == 1
      ? (portuguese ? '1 treino' : '1 workout')
      : '$count ${tabs.first.toLowerCase()}';
  String shortDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return portuguese ? '$day/$month' : '$month/$day';
  }

  String get types => portuguese ? "Modalidades" : "Sports";
  String get my => portuguese ? "Minhas rotinas" : "My routines";
  String get edit => portuguese ? "Editar" : "Edit";
  String get begin => portuguese ? "Iniciar treino" : "Start workout";
  String get build => portuguese ? "Monte seu timer" : "Build your timer";
  List<String> get modes =>
      portuguese ? const ["Simples", "Avançado"] : const ["Simple", "Advanced"];
  String get name => portuguese ? "Nome" : "Name";
  String get per => portuguese ? "Séries por ciclo" : "Sets per cycle";
  String get save => portuguese ? "Salvar" : "Save";
  String get saveRoutine => portuguese ? "Salvar rotina" : "Save routine";
  String get howLong =>
      portuguese ? "Quanto tempo por\nsérie?" : "How long per set?";
  String get sample => portuguese ? "Prévia de uma série" : "Set preview";
  String get apply => portuguese ? "Aplicar" : "Apply";
  String get colors => portuguese ? "Cores" : "Colors";
  List<String> get palette => portuguese
      ? const ["Laranja", "Verde", "Lilás", "Azul"]
      : const ["Orange", "Green", "Lilac", "Blue"];
  List<String> get appearance => portuguese
      ? const ["Claro", "Escuro", "Sistema"]
      : const ["Light", "Dark", "System"];
  String get saveColors => portuguese ? "Salvar cores" : "Save colors";
  String get phaseColors => portuguese ? "Cores das fases" : "Phase colors";
  String get during => portuguese ? "Durante o treino" : "During workout";
  String get sound => portuguese ? "Alertas sonoros" : "Sound alerts";
  String get change => portuguese ? "Ao mudar de fase" : "On phase change";
  String get connections => portuguese ? "Conexões · demo" : "Demo connections";
  String get health => portuguese ? "Saúde" : "Health";
  String get noAccess => portuguese ? "Sem acesso" : "No access";
  String get watchPreview => portuguese ? "Prévia" : "Preview";
  String get playlistSample => portuguese ? "Exemplo" : "Sample";
  String get elapsed => portuguese ? "Decorrido" : "Elapsed";
  String get remaining => portuguese ? "Restante" : "Remaining";
  String get next => portuguese ? "A seguir" : "Up next";
  String get last => portuguese ? "Fim do treino" : "End of workout";
  String get playlist => portuguese ? "Playlist de treino" : "Workout playlist";
  String get completed => portuguese ? "Treino concluído" : "Workout complete";
  String get combined =>
      portuguese ? "Aquecimento e volta à calma" : "Warm-up and cooldown";
  String get record => portuguese ? "Salvar no histórico" : "Save to history";
  String get share => portuguese ? "Compartilhar" : "Share";
  String get month => portuguese ? "Junho de 2026" : "June 2026";
  String get weekly => portuguese ? "Resumo semanal" : "Weekly summary";
  String get dates => portuguese ? "1 a 7 de junho" : "June 1–7";
  String get daysOff => portuguese ? "Dias livres" : "Rest days";
  String get activities => portuguese ? "Atividades" : "Activities";
  String get widgets =>
      portuguese ? "Treinos na tela de início" : "Workouts on your home screen";
  String get size => portuguese
      ? "Escolha o tamanho para ver uma prévia."
      : "Choose a size for a preview.";
  List<String> get sizes =>
      portuguese ? const ["Pequeno", "Médio"] : const ["Small", "Medium"];
  String get show => portuguese ? "Mostrar no widget" : "Show on widget";
  List<String> get choices => portuguese
      ? const ["Últimos 7 dias", "Rotina favorita"]
      : const ["Last 7 days", "Favorite routine"];
  String get use => portuguese ? "Usar este widget" : "Use this widget";
  String get more => portuguese
      ? "Mais opções para seus treinos"
      : "More options for your workouts";
  List<String> get features => portuguese
      ? const [
          "Timer básico",
          "Alertas sonoros",
          "Rotinas ilimitadas",
          "Histórico completo",
          "Todos os temas",
        ]
      : const [
          "Basic timer",
          "Sound alerts",
          "Unlimited routines",
          "Full history",
          "All themes",
        ];
  String get custom => portuguese ? "Temas personalizados" : "Custom themes";
  String get compare => portuguese ? "Escolha seu plano" : "Choose your plan";
  String previewPlan(bool annual) => portuguese
      ? (annual ? 'Ver plano anual' : 'Ver plano mensal')
      : (annual ? 'View annual plan' : 'View monthly plan');
  String get review => portuguese ? 'Plano de exemplo' : 'Sample plan';
  String get sampleTotal => portuguese ? 'Total ilustrativo' : 'Sample total';
  String get how => portuguese ? 'Como funciona' : 'How it works';
  String billing(bool annual) => portuguese
      ? 'Neste exemplo, a renovação seria ${annual ? "anual" : "mensal"} até o cancelamento.'
      : 'In this example, the plan would renew ${annual ? "annually" : "monthly"} until cancelled.';
  String get cancellationExample => portuguese
      ? 'Em caso de cancelamento, o acesso continuaria até o fim do período pago.'
      : 'If cancelled, access would continue until the end of the paid period.';
  String get reset => portuguese ? "Reiniciar" : "Reset";
  String get remove => portuguese ? "Remover" : "Remove";
  String get pause => portuguese ? "Pausar" : "Pause";
  String get weekday => portuguese ? "STQQSSD" : "MTWTFSS";
  String progress(String time, String total) => portuguese
      ? 'Você completou $time de $total.'
      : 'You completed $time of $total.';
  String span(int seconds) => portuguese
      ? '${seconds ~/ 60} min e ${seconds % 60} s'
      : '${seconds ~/ 60} min ${seconds % 60} s';
  String scope(int rounds) => portuguese
      ? 'A duração se aplica às $rounds séries de cada ciclo.'
      : 'Applies to all $rounds sets of each cycle.';
  String estimate(int cycles, int seconds) => portuguese
      ? 'Com $cycles ciclos, aquecimento e volta à calma, seu treino dura ${span(seconds)}.'
      : 'Including $cycles cycles, warm-up and cooldown, the workout takes ${span(seconds)}.';
}

final class EnglishIntervalCopy extends IntervalCopy {
  const EnglishIntervalCopy();
  @override
  bool get portuguese => false;
}

final class PortugueseIntervalCopy extends IntervalCopy {
  const PortugueseIntervalCopy();
  @override
  bool get portuguese => true;
}
