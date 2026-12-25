import 'package:flutter/material.dart';

@immutable
sealed class MemberCopy {
  const MemberCopy();
  bool get portuguese;
  static MemberCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseMemberCopy()
      : const EnglishMemberCopy();
  List<String> get tabs => portuguese
      ? const ["Início", "Treinar", "Perfil"]
      : const ["Home", "Train", "Profile"];
  String get following => portuguese ? "Seguindo" : "Following";
  String get ago =>
      portuguese ? "Há 2 horas · São Paulo" : "2 hours ago · São Paulo";
  String get backDay => portuguese ? "Treino de costas" : "Back workout";
  String get duration => portuguese ? "Duração" : "Duration";
  String get sets => portuguese ? "Séries" : "Sets";
  String get exercises => portuguese ? "Exercícios" : "Exercises";
  List<String> get moves => portuguese
      ? const [
          "Supino reto",
          "Remada curvada",
          "Rosca direta",
          "Barra fixa",
          "Agachamento",
          "Avanço",
          "Leg press",
          "Panturrilha",
          "Flexão",
          "Prancha",
        ]
      : const [
          "Bench press",
          "Bent-over row",
          "Biceps curl",
          "Pull-up",
          "Squat",
          "Lunge",
          "Leg press",
          "Calf raise",
          "Push-up",
          "Plank",
        ];
  String get body => portuguese ? "Peso corporal" : "Body weight";
  String get likes => portuguese ? "curtidas" : "likes";
  String get comments => portuguese ? "comentários" : "comments";
  String get featured => portuguese ? 'Grupo em destaque' : 'Featured group';
  String get yourComment => portuguese ? 'Seu comentário' : 'Your comment';
  String get noMatches =>
      portuguese ? 'Nenhuma pessoa encontrada' : 'No people found';
  String get workoutSummary => portuguese
      ? '35 min · 6 séries · 2 exercícios'
      : '35 min · 6 sets · 2 exercises';
  String get localOnly => portuguese
      ? 'Esta escolha vale apenas nesta demonstração.'
      : 'This choice applies only to this demo.';
  String minutesAgo(int count) =>
      portuguese ? 'Há $count minutos' : '$count minutes ago';
  String get people => portuguese ? "Buscar pessoas" : "Search people";
  String get suggestions =>
      portuguese ? "Sugestões para seguir" : "Suggested for you";
  List<String> get bios => portuguese
      ? const ["Força · 86 treinos", "Corrida · 42 treinos"]
      : const ["Strength · 86 workouts", "Running · 42 workouts"];
  String get group => portuguese ? "Grupo de corrida" : "Running group";
  String get participants => portuguese ? "participantes" : "participants";
  String get view => portuguese ? "Ver grupo" : "View group";
  String get join => portuguese ? "Participar" : "Join";
  String get leave => portuguese ? "Sair" : "Leave";
  String get follow => portuguese ? "Seguir" : "Follow";
  String get unfollow => portuguese ? "Deixar de seguir" : "Unfollow";
  String get today => portuguese ? "Hoje, 09:15" : "Today, 09:15";
  String get post => portuguese
      ? "Primeira vez que fechei as três séries na barra!"
      : "First time finishing all three sets of pull-ups!";
  String get minutes => portuguese ? "minutos" : "minutes";
  String get question =>
      portuguese ? "Quanto tempo você descansou?" : "How long did you rest?";
  String get answer => portuguese
      ? "Dois minutos entre as séries."
      : "Two minutes between sets.";
  String get comment => portuguese ? "Adicionar comentário" : "Add comment";
  String get send => portuguese ? "Publicar comentário" : "Post comment";
  String get empty =>
      portuguese ? "Iniciar treino vazio" : "Start empty workout";
  String get mine => portuguese ? "Minhas rotinas" : "My routines";
  String get lower => portuguese ? "Inferiores B" : "Lower B";
  List<String> get summaries => portuguese
      ? const ["Supino, remada e rosca", "Agachamento e acessórios"]
      : const ["Bench, row and curl", "Squat and accessories"];
  String get explore => portuguese ? "Explorar rotinas" : "Explore routines";
  String get beginner =>
      portuguese ? "Força para iniciantes" : "Beginner strength";
  String get week => portuguese ? "dias por semana" : "days a week";
  String get create => portuguese ? "Criar nova rotina" : "Create new routine";
  List<String> get filters => portuguese
      ? const ["Academia", "Casa", "Todos"]
      : const ["Gym", "Home", "All"];
  List<String> get programs => portuguese
      ? const ["Força com barra", "Sem equipamentos", "Membros superiores"]
      : const ["Barbell strength", "No equipment", "Upper body"];
  String get workouts => portuguese ? "treinos" : "workouts";
  String get workSets => portuguese ? "séries de trabalho" : "working sets";
  String get start => portuguese ? "Iniciar rotina" : "Start routine";
  String get duplicate => portuguese ? "Duplicar rotina" : "Duplicate routine";
  String get chooseExercise =>
      portuguese ? 'Escolher exercício' : 'Choose exercise';
  String get routineName => portuguese ? 'Nome da rotina' : 'Routine name';
  String get nameCopy => portuguese ? 'Nomear uma cópia' : 'Name a copy';
  String get templateHint => portuguese
      ? 'Este modelo é um exemplo. A cópia fica só nesta sessão.'
      : 'This is a sample template. Your copy lasts for this session only.';
  String get saveCopy => portuguese ? 'Salvar cópia' : 'Save copy';
  String get renameRoutine => portuguese ? 'Renomear rotina' : 'Rename routine';
  String get copy => portuguese ? "cópia" : "copy";
  String get add => portuguese ? "Adicionar exercício" : "Add exercise";
  String get next => portuguese ? "Próxima série" : "Next set";
  String get restartRest => portuguese ? "Reiniciar" : "Restart";
  String get restRunning =>
      portuguese ? "Descanso em andamento" : "Rest in progress";
  String get restPaused => portuguese ? "Descanso pausado" : "Rest paused";
  String get restComplete =>
      portuguese ? "Descanso concluído" : "Rest complete";
  String get runningHint =>
      portuguese ? "O contador para em 00:00." : "The timer stops at 00:00.";
  String get pausedHint =>
      portuguese ? "Retome quando quiser." : "Resume when ready.";
  String get completedHint => portuguese
      ? "Volte ao treino ou reinicie."
      : "Return to your workout or restart.";
  String get skip => portuguese ? "Pular descanso" : "Skip rest";
  String get outOf => portuguese ? "de" : "of";
  String get visibility => portuguese ? "Visibilidade" : "Visibility";
  String get followers => portuguese ? "Seguidores" : "Followers";
  String get photo => portuguese ? "Adicionar foto" : "Add photo";
  String get private => portuguese ? "Privado" : "Private";
  String get publish => portuguese ? "Salvar e publicar" : "Save and publish";
  String get save => portuguese ? "Salvar como privado" : "Save privately";
  String get saved => portuguese
      ? "Treino salvo na demonstração. Nada foi enviado."
      : "Workout saved in this demo. Nothing was sent.";
  String get tracking => portuguese ? "Acompanhamento" : "Tracking";
  String get stats => portuguese ? "Estatísticas" : "Statistics";
  String get calendar => portuguese ? "Calendário" : "Calendar";
  List<String> get summary => portuguese
      ? const ["Resumo", "Histórico", "Recordes"]
      : const ["Overview", "History", "Records"];
  String get load => portuguese ? "Maior carga" : "Heaviest weight";
  List<String> get records => portuguese
      ? const ["Melhor série", "Maior volume", "1RM estimada"]
      : const ["Best set", "Highest volume", "Estimated 1RM"];
  List<String> get dates => portuguese
      ? const ["1 mai", "22 mai", "12 jun"]
      : const ["May 1", "May 22", "Jun 12"];
  List<String> get weeks => portuguese
      ? const ["4 mai", "11", "18", "25", "1 jun", "8"]
      : const ["May 4", "11", "18", "25", "Jun 1", "8"];
  String get date => portuguese ? "12 de junho" : "June 12";
  String get recent => portuguese ? "Medidas recentes" : "Recent measurements";
  List<String> get measures => portuguese
      ? const ["Braço direito", "Cintura", "Fotos de progresso"]
      : const ["Right arm", "Waist", "Progress photos"];
  String get measure => portuguese ? "Nova medida" : "New measurement";
  String get choose => portuguese ? "Escolha seu plano" : "Choose your plan";
  List<String> get features => portuguese
      ? const ["Rotinas ilimitadas", "Histórico completo", "Todas as medidas"]
      : const ["Unlimited routines", "Full history", "All measurements"];
  List<String> get plans => portuguese
      ? const ["Mensal", "Anual", "Vitalício"]
      : const ["Monthly", "Annual", "Lifetime"];
  List<String> get prices => portuguese
      ? const ["R\$ 19,90", "R\$ 119,40", "R\$ 299,90"]
      : const ["R\$ 19.90", "R\$ 119.40", "R\$ 299.90"];
  List<String> get periods => portuguese
      ? const ["por mês", "por ano", "em pagamento único"]
      : const ["per month", "per year", "one-time payment"];
  List<String> get notices => portuguese
      ? const [
          "R\$ 19,90 cobrados hoje. Renovação automática mensal até o cancelamento.",
          "R\$ 119,40 cobrados hoje. Renovação automática anual até o cancelamento.",
          "R\$ 299,90 em pagamento único.",
        ]
      : const [
          "R\$ 19.90 today. Renews monthly until cancelled.",
          "R\$ 119.40 today. Renews annually until cancelled.",
          "One-time payment of R\$ 299.90.",
        ];
  List<String> get subscribe => portuguese
      ? const [
          "Assinar plano mensal",
          "Assinar plano anual",
          "Obter plano vitalício",
        ]
      : const [
          "Subscribe monthly",
          "Subscribe annually",
          "Get lifetime access",
        ];
  String get included =>
      portuguese ? "O que o Pro inclui?" : "What does Pro include?";
  String get benefits => portuguese
      ? "Crie rotinas ilimitadas, acompanhe todas as medidas e consulte o histórico completo."
      : "Create unlimited routines, track all measurements and see your full history.";
  List<String> get questions => portuguese
      ? const [
          "Posso mudar de plano?",
          "Como funciona o plano vitalício?",
          "Como cancelar?",
          "Como restaurar a compra?",
        ]
      : const [
          "Can I change my plan?",
          "How does lifetime access work?",
          "How do I cancel?",
          "How do I restore a purchase?",
        ];
  List<String> get answers => portuguese
      ? const [
          "Use Trocar de plano antes da confirmação.",
          "É um pagamento único sem renovação.",
          "Gerencie a assinatura na loja.",
          "Use Restaurar compras com a mesma conta da loja.",
        ]
      : const [
          "Use Change plan before confirmation.",
          "A single payment with no renewal.",
          "Manage your subscription in the store.",
          "Use Restore purchases with the same store account.",
        ];
  String get free => portuguese
      ? "Você pode continuar com a versão gratuita."
      : "You can continue with the free version.";
  String get viewPlans => portuguese ? "Ver planos" : "View plans";
  String get later => portuguese ? "Agora não" : "Not now";
  List<String> get review => portuguese
      ? const [
          "Confira o plano mensal",
          "Confira o plano anual",
          "Confira o plano vitalício",
        ]
      : const [
          "Review monthly plan",
          "Review annual plan",
          "Review lifetime plan",
        ];
  List<String> get plan => portuguese
      ? const ["Plano mensal", "Plano anual", "Plano vitalício"]
      : const ["Monthly plan", "Annual plan", "Lifetime plan"];
  String get total => portuguese ? "Total de hoje" : "Total today";
  String get renew => portuguese ? "Renovação" : "Renewal";
  List<String> get details => portuguese
      ? const [
          "A cobrança é mensal. Você pode desativar a renovação nas assinaturas da loja.",
          "A cobrança é anual. Você pode desativar a renovação nas assinaturas da loja.",
          "Pagamento único sem renovação.",
        ]
      : const [
          "Billed monthly. You can turn off renewal in store subscriptions.",
          "Billed yearly. You can turn off renewal in store subscriptions.",
          "One payment without renewal.",
        ];
  String get cancel => portuguese
      ? "O acesso continua até o fim do período pago se você cancelar."
      : "Access continues to the end of the paid period if you cancel.";
  String get change => portuguese ? "Trocar de plano" : "Change plan";
  String get demo => portuguese
      ? "Demonstração local. Nenhuma compra, publicação ou conexão externa será realizada."
      : "Local demo. No purchase, post or external connection will be made.";
  String get edit => portuguese ? "Editar" : "Edit";
  String get like => portuguese ? "Curtir" : "Like";
  String get now => portuguese ? "Agora" : "Now";
  String get search => portuguese ? "Buscar" : "Search";
  String get favorite => portuguese ? "Favorito" : "Favorite";
  String get resume => portuguese ? "Retomar treino" : "Resume workout";
  String get done => portuguese ? "Concluído" : "Done";
}

final class PortugueseMemberCopy extends MemberCopy {
  const PortugueseMemberCopy();
  @override
  bool get portuguese => true;
}

final class EnglishMemberCopy extends MemberCopy {
  const EnglishMemberCopy();
  @override
  bool get portuguese => false;
}
