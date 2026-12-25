import 'package:flutter/material.dart';

@immutable
sealed class ServerCopy {
  const ServerCopy();
  String money(int cents, {bool precise = false}) {
    final amount = cents.abs();
    final whole = (amount ~/ 100).toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}${portuguese ? "." : ","}',
    );
    return '${cents < 0 ? "− " : ""}R\$ $whole${precise || amount % 100 != 0 ? "${portuguese ? "," : "."}${(amount % 100).toString().padLeft(2, "0")}" : ""}';
  }

  String date(DateTime day) => portuguese
      ? '${day.day} de ${months[day.month - 1]}'
      : '${months[day.month - 1]} ${day.day}';
  String month(DateTime day) {
    final label = months[day.month - 1];
    return '${label[0].toUpperCase()}${label.substring(1)}${portuguese ? " de" : ""} ${day.year}';
  }

  String range(DateTime day, int start, int end) => portuguese
      ? '$start a $end de ${months[day.month - 1]}'
      : '${months[day.month - 1]} $start–$end';
  String fullDate(DateTime day) =>
      portuguese ? '${date(day)} de ${day.year}' : '${date(day)}, ${day.year}';

  String scheduleRange(DateTime start, DateTime end) {
    if (start.year != end.year) {
      return portuguese
          ? '${fullDate(start)} a ${fullDate(end)}'
          : '${fullDate(start)} – ${fullDate(end)}';
    }
    return start.month == end.month
        ? range(start, start.day, end.day)
        : '${date(start)} – ${date(end)}';
  }

  String span(int start, int end) => portuguese
      ? '${time(start, true)} às ${time(end, true)}'
      : '${time(start, false)}–${time(end, false)}';
  String time(int minute, [bool short = false]) => short && minute % 60 == 0
      ? '${minute ~/ 60}h'
      : '${(minute ~/ 60).toString().padLeft(2, "0")}:${(minute % 60).toString().padLeft(2, "0")}';
  String duration(int minutes) => minutes % 60 == 0
      ? '${minutes ~/ 60}'
      : '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, "0")}';
  String get noHours => portuguese ? 'Sem horas' : 'No hours logged';
  String get tipsOnly => portuguese
      ? 'Somente gorjetas. Sem horas registradas, o salário não entra no total.'
      : 'Tips only. Without logged hours, wages are excluded from the total.';
  String get requireSource => portuguese
      ? 'Selecione gorjetas em dinheiro, no cartão ou horas de trabalho.'
      : 'Select cash tips, card tips or work hours.';
  String get requireTips => portuguese
      ? 'Informe as gorjetas recebidas para registrar um turno sem horas.'
      : 'Enter tips received to log a shift without hours.';
  String get missingSlip => portuguese ? 'Não informado' : 'Not entered';
  String get partialPay => portuguese
      ? 'Há turnos sem horas. O salário total e a diferença estão indisponíveis.'
      : 'Some shifts have no hours. Total pay and the difference are unavailable.';
  String get timedOnly => portuguese
      ? 'Horas e média por hora consideram apenas turnos com horários registrados.'
      : 'Hours and hourly averages include only shifts with logged times.';
  String jobHint(int rate) => portuguese
      ? 'Cada turno de 6 horas soma ${money(rate * 6)} de salário às gorjetas.'
      : 'A six-hour shift adds ${money(rate * 6)} in wages to tips.';
  String get alreadyDeducted =>
      portuguese ? 'Repasse já descontado' : 'Tip-out already deducted';
  String breakdown(int gross, int share, int net) =>
      '${money(gross, precise: true)} − ${money(share, precise: true)} = ${money(net, precise: true)}';
  String get illustrative =>
      portuguese ? 'Estimativa ilustrativa' : 'Illustrative estimate';
  String sampleBasis(int count, int average) {
    if (count == 0) return empty;
    if (portuguese) {
      return '$count ${count == 1 ? "turno registrado" : "turnos registrados"} · média de ${money(average)}';
    }
    return '$count logged ${count == 1 ? "shift" : "shifts"} · average ${money(average)}';
  }

  String monthlyGoal(String month) =>
      portuguese ? 'Meta de $month' : '$month goal';
  String deduction(int value) => portuguese
      ? 'O repasse de ${money(value)} já foi descontado das gorjetas.'
      : 'The ${money(value)} tip-out is already deducted from tips.';
  String forecastHint(int count, int value) => portuguese
      ? 'A estimativa considera mais $count turnos com média de ${money(value)}.'
      : 'Based on $count more shifts averaging ${money(value)}.';
  String goalHint(int value) => value <= 0
      ? '${money(-value)} $above'
      : portuguese
      ? 'Pela previsão atual, faltariam ${money(value)} para atingir a meta.'
      : 'The current forecast is ${money(value)} short of your goal.';
  String wageHint(int value) => portuguese
      ? 'As gorjetas de ${money(value)} são acompanhadas separadamente.'
      : 'Tips of ${money(value)} are tracked separately.';
  bool get portuguese;
  static ServerCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseServerCopy()
      : const EnglishServerCopy();
  List<String> get entries => portuguese
      ? const [
          "Boas-vindas",
          "Perfil",
          "Campos",
          "Trabalho",
          "Conta",
          "Lembretes",
          "Agenda",
          "Turnos",
          "Detalhe",
          "Novo turno",
          "Gorjetas",
          "Conferir turno",
          "Previsão",
          "Simular renda",
          "Metas",
          "Totais",
          "Comparar",
          "Médias",
          "Pagamento",
          "Próximos turnos",
          "Mais",
          "Benefícios",
          "Comparação",
          "Assinatura",
        ]
      : const [
          "Welcome",
          "Profile",
          "Fields",
          "Job",
          "Account",
          "Reminders",
          "Calendar",
          "Shifts",
          "Details",
          "New shift",
          "Tips",
          "Check shift",
          "Forecast",
          "Simulate earnings",
          "Goals",
          "Totals",
          "Compare",
          "Averages",
          "Pay",
          "Upcoming shifts",
          "More",
          "Benefits",
          "Comparison",
          "Subscription",
        ];
  String get demo => portuguese
      ? "Exemplo local com dados fictícios. Não envia lembretes, dados ou pagamentos."
      : "Local example with fictional data. No reminders, data or payments are sent.";
  String get headline => portuguese
      ? "Quanto rendeu\nseu turno?"
      : "How much did your\nshift earn?";
  String get intro => portuguese
      ? "Registre gorjetas e horas de trabalho. Veja quanto entrou e planeje o resto do mês."
      : "Log tips and hours. See what you earned and plan the rest of the month.";
  List<String> get stats => portuguese
      ? const ["Receita", "Trabalho", "Por hora"]
      : const ["Income", "Work", "Per hour"];
  String get hours => portuguese ? "horas" : "hours";
  List<String> get steps => portuguese
      ? const [
          "Como você trabalha?",
          "O que quer registrar?",
          "Seu primeiro trabalho",
        ]
      : const ["How do you work?", "What do you track?", "Your first job"];
  List<String> get guides => portuguese
      ? const [
          "Escolha sua atividade principal.",
          "Você pode mudar os campos depois.",
          "Defina os valores usados nos próximos turnos.",
        ]
      : const [
          "Choose your main activity.",
          "You can change the fields later.",
          "Set the defaults for your next shifts.",
        ];
  List<String> get jobs => portuguese
      ? const [
          "Restaurante ou bar",
          "Entregas ou transporte",
          "Beleza e cuidados",
          "Treinos e aulas",
          "Outro trabalho",
        ]
      : const [
          "Restaurant or bar",
          "Delivery or transport",
          "Beauty and care",
          "Training and classes",
          "Other work",
        ];
  List<String> get fields => portuguese
      ? const [
          "Gorjetas em dinheiro",
          "Gorjetas no cartão",
          "Horas de trabalho",
          "Repasses",
          "Quilometragem",
        ]
      : const ["Cash tips", "Card tips", "Work hours", "Tip-outs", "Mileage"];
  List<String> get hints => portuguese
      ? const [
          "Valor recebido no turno",
          "Pagamentos eletrônicos",
          "Entrada e saída",
          "Valor dividido com a equipe",
          "Distância percorrida",
        ]
      : const [
          "Amount received on shift",
          "Electronic payments",
          "Clock in and out",
          "Amount shared with team",
          "Distance travelled",
        ];
  List<String> get settings => portuguese
      ? const ["Local", "Função", "Valor por hora", "Pagamento", "Moeda"]
      : const ["Location", "Role", "Hourly rate", "Pay cycle", "Currency"];
  List<String> get roles => portuguese
      ? const ["Garçom", "Entregador", "Esteticista", "Instrutor", "Atendente"]
      : const ["Server", "Courier", "Beautician", "Instructor", "Attendant"];
  List<String> get cycle => portuguese
      ? const ["Quinzenal", "Semanal", "Mensal"]
      : const ["Fortnightly", "Weekly", "Monthly"];
  String get saveJob => portuguese ? "Salvar trabalho" : "Save job";
  String get account =>
      portuguese ? "Guarde seu histórico" : "Save your history";
  String get accountHint => portuguese
      ? "Entre para consultar os turnos em outros dispositivos."
      : "Sign in to access shifts on other devices.";
  String get remember =>
      portuguese ? "Lembrar depois do\nexpediente?" : "Remind me after\nwork?";
  String get alert => portuguese ? "Horário do aviso" : "Reminder time";
  String get prompt => portuguese ? "Lembrete de registro" : "Shift reminder";
  String get reminderDemo => portuguese
      ? 'Só nesta sessão. Nenhuma notificação será enviada.'
      : 'This session only. No notifications will be sent.';
  String get chooseDays => portuguese
      ? 'Selecione pelo menos um grupo de dias.'
      : 'Select at least one group of days.';
  String get reminderOff => portuguese ? 'Desligado' : 'Off';
  String get reminderUnset => portuguese ? 'Não definido' : 'Not set';
  String get savePreference =>
      portuguese ? 'Salvar preferência' : 'Save preference';
  String get turnOff =>
      portuguese ? 'Desativar lembretes' : 'Disable reminders';
  String get days => portuguese ? "Dias da semana" : "Days of the week";
  List<String> get groups => portuguese
      ? const ["Terça e quarta", "Sexta a domingo", "Segunda e quinta"]
      : const [
          "Tuesday and Wednesday",
          "Friday to Sunday",
          "Monday and Thursday",
        ];
  String get activate => portuguese ? "Ativar lembretes" : "Enable reminders";
  List<String> get months => portuguese
      ? const [
          "janeiro",
          "fevereiro",
          "março",
          "abril",
          "maio",
          "junho",
          "julho",
          "agosto",
          "setembro",
          "outubro",
          "novembro",
          "dezembro",
        ]
      : const [
          "January",
          "February",
          "March",
          "April",
          "May",
          "June",
          "July",
          "August",
          "September",
          "October",
          "November",
          "December",
        ];
  List<String> get week => portuguese
      ? const [
          "Segunda",
          "Terça",
          "Quarta",
          "Quinta",
          "Sexta-feira",
          "Sábado",
          "Domingo",
        ]
      : const [
          "Monday",
          "Tuesday",
          "Wednesday",
          "Thursday",
          "Friday",
          "Saturday",
          "Sunday",
        ];
  String get register => portuguese ? "Registrar turno" : "Log shift";
  List<String> get periods => portuguese
      ? const ["Semana", "Quinzena", "Mês"]
      : const ["Week", "Fortnight", "Month"];
  String get earnings => portuguese ? "Ganhos de" : "Earnings from";
  String get shifts => portuguese ? "turnos" : "shifts";
  List<String> get service =>
      portuguese ? const ["Almoço", "Jantar"] : const ["Lunch", "Dinner"];
  List<String> get amounts => portuguese
      ? const ["Dinheiro", "Cartão", "Repasse à equipe", "Salário do turno"]
      : const ["Cash", "Card", "Team tip-out", "Shift wages"];
  String get erase => portuguese ? "Apagar dígito" : "Backspace";
  String get net => portuguese ? "Gorjetas líquidas" : "Net tips";
  String get note => portuguese ? "Anotação" : "Note";
  String get sample => portuguese
      ? "Atendimento no salão principal."
      : "Main dining room service.";
  String get edit => portuguese ? "Editar turno" : "Edit shift";
  List<String> get times =>
      portuguese ? const ["Entrada", "Saída"] : const ["Clock in", "Clock out"];
  String get pause => portuguese ? "Intervalo" : "Break";
  String get wage => portuguese ? "Salário" : "Wages";
  String get tips => portuguese ? "Adicionar gorjetas" : "Add tips";
  List<String> get sources => portuguese
      ? const ["Recebido em dinheiro", "Recebido no cartão", "Repasse à equipe"]
      : const ["Cash received", "Card received", "Team tip-out"];
  String get review => portuguese ? "Revisar turno" : "Review shift";
  String get total => portuguese ? "Total do turno" : "Shift total";
  String get save => portuguese ? "Salvar turno" : "Save shift";
  String get logged => portuguese ? "Registrado" : "Logged";
  String get remaining =>
      portuguese ? "Restante estimado" : "Estimated remaining";
  String get goal => portuguese ? "Meta" : "Goal";
  String get simulate =>
      portuguese ? "Simular turnos extras" : "Simulate extra shifts";
  String get extras => portuguese ? "Turnos extras" : "Extra shifts";
  String get perShift => portuguese ? "Valor por turno" : "Per shift";
  String get extra => portuguese ? "Renda extra" : "Extra income";
  String get newForecast => portuguese ? "Nova previsão" : "New forecast";
  String get above => portuguese ? "acima da meta" : "above goal";
  String get below => portuguese ? "abaixo da meta" : "below goal";
  String get schedule => portuguese ? "Adicionar à agenda" : "Add to calendar";
  String get monthly => portuguese ? "da meta mensal" : "of monthly goal";
  List<String> get goalStats => portuguese
      ? const ["Recebido", "Faltam"]
      : const ["Received", "Remaining"];
  String get composition => portuguese ? "Composição" : "Breakdown";
  String get check => portuguese ? "Conferir pagamento" : "Check pay";
  List<String> get filters => portuguese
      ? const ["Turnos", "Locais", "Funções"]
      : const ["Shifts", "Locations", "Roles"];
  String get highest =>
      portuguese ? "Maior média por hora" : "Highest hourly average";
  String shiftCount(int count) =>
      count == 1 ? (portuguese ? '1 turno' : '1 shift') : '$count $shifts';
  String get insufficientGroups => portuguese
      ? 'Comparação indisponível. São necessários pelo menos dois grupos com horas registradas no período.'
      : 'Comparison unavailable. At least two groups need logged hours in this period.';
  String get hourlyTie => portuguese
      ? 'Empate na maior média por hora'
      : 'Tie for highest hourly average';
  String get moreHourly => portuguese ? "a mais por hora" : "more per hour";
  String get change => portuguese ? "Alterar filtros" : "Change filters";
  String get average => portuguese ? "Ganho por turno" : "Earnings per shift";
  String get best => portuguese ? "Melhores dias" : "Best days";
  String get explanation => portuguese
      ? "Cada média usa apenas dias com turno registrado."
      : "Each average uses days with logged shifts only.";
  String get expected => portuguese ? "Salário previsto" : "Expected pay";
  String get payslip => portuguese ? "Valor no holerite" : "Pay slip amount";
  String get difference => portuguese ? "Diferença" : "Difference";
  String get confirm =>
      portuguese ? "Marcar como conferido" : "Mark as checked";
  String get checked => portuguese ? "Conferido" : "Checked";
  String get roster => portuguese ? "Escala" : "Schedule";
  String get add => portuguese ? "Adicionar turno" : "Add shift";
  String get payments => portuguese ? "Pagamentos" : "Payments";
  String get expenses => portuguese ? "Despesas" : "Expenses";
  String get preferences => portuguese ? "Preferências" : "Preferences";
  String get records => portuguese ? "Campos de registro" : "Tracking fields";
  String get premium => portuguese
      ? "Mais com ServerLife\nPremium"
      : "More with ServerLife\nPremium";
  List<String> get features => portuguese
      ? const [
          "Gorjetas e horas",
          "Previsão de renda",
          "Metas de renda",
          "Escalas",
          "Vários trabalhos",
        ]
      : const [
          "Tips and hours",
          "Income forecast",
          "Income goals",
          "Schedules",
          "Multiple jobs",
        ];
  String get invalid => portuguese
      ? "Confira o intervalo e os valores do turno."
      : "Check the break and shift amounts.";
  String get empty =>
      portuguese ? "Nenhum turno registrado" : "No shifts logged";
  String get planned => portuguese ? "Planejado" : "Planned";
  String get ofLabel => portuguese ? "de" : "of";
}

final class PortugueseServerCopy extends ServerCopy {
  const PortugueseServerCopy();
  @override
  bool get portuguese => true;
}

final class EnglishServerCopy extends ServerCopy {
  const EnglishServerCopy();
  @override
  bool get portuguese => false;
}
