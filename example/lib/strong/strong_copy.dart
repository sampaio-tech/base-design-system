import 'package:flutter/material.dart';

@immutable
sealed class StrongCopy {
  const StrongCopy();
  bool get portuguese;
  String get atZero => portuguese ? 'Ao chegar a zero' : 'At zero';
  String get intervalComplete =>
      portuguese ? 'Descanso concluído' : 'Rest complete';
  String get intervalHint => portuguese
      ? 'O relógio para e você pode retomar.'
      : 'The timer stops and you can resume.';
  String get benchRecord =>
      portuguese ? 'Recorde no supino reto' : 'Bench press record';
  static StrongCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseStrongCopy()
      : const EnglishStrongCopy();
  List<String> get entries => portuguese
      ? const [
          "Boas-vindas",
          "Conta",
          "Saúde",
          "Treinar",
          "Tutorial",
          "Adicionar",
          "Superiores A",
          "Treino",
          "Descanso",
          "Aquecimento",
          "Calcular anilhas",
          "Máxima estimada",
          "Exercícios",
          "Rosca direta",
          "Evolução",
          "Finalizar",
          "Histórico",
          "Perfil",
          "Benefícios",
          "Comparação",
          "Assinatura",
        ]
      : const [
          "Welcome",
          "Account",
          "Health",
          "Train",
          "Tutorial",
          "Add",
          "Upper A",
          "Workout",
          "Rest",
          "Warm-up",
          "Calculate plates",
          "Estimated max",
          "Exercises",
          "Biceps curl",
          "Progress",
          "Finish",
          "History",
          "Profile",
          "Benefits",
          "Comparison",
          "Subscription",
        ];
  String get headline => portuguese ? "Cada série conta" : "Every set counts";
  String get intro => portuguese
      ? "Monte um treino, registre as cargas e acompanhe sua evolução a cada sessão."
      : "Create a workout, log weights and track your progress in every session.";
  String get start => portuguese ? "Começar" : "Get started";
  String get existing =>
      portuguese ? "Já tenho uma conta" : "I have an account";
  String get account => portuguese
      ? "Seu histórico em\nqualquer aparelho"
      : "Your history on\nany device";
  String get description => portuguese
      ? "Crie uma conta para guardar suas rotinas e os resultados de cada treino."
      : "Create an account to keep your routines and results from every workout.";
  String get facebook =>
      portuguese ? "Continuar com Facebook" : "Continue with Facebook";
  List<String> tabLabels(double width) => portuguese
      ? const ["Perfil", "Histórico", "Treinar", "Exercícios", "Medidas"]
      : width < 375
      ? const ["Profile", "History", "Train", "Exercises", "Metrics"]
      : const ["Profile", "History", "Train", "Exercises", "Measurements"];
  List<String> get last => portuguese
      ? const ["Última vez em 12 jun", "Última vez em 10 jun"]
      : const ["Last used Jun 12", "Last used Jun 10"];
  String get examples => portuguese ? "Exemplos" : "Examples";
  List<String> get routines => portuguese
      ? const [
          "Superiores A",
          "Inferiores B",
          "Corpo inteiro",
          "Treino de força",
          "Empurrar e puxar",
        ]
      : const [
          "Upper A",
          "Lower B",
          "Full body",
          "Strength training",
          "Push and pull",
        ];
  String get search => portuguese ? "Buscar exercício" : "Search exercises";
  List<String> get names => portuguese
      ? const [
          "Supino reto",
          "Remada curvada",
          "Rosca direta",
          "Barra fixa",
          "Agachamento livre",
          "Levantamento terra",
          "Puxada alta",
        ]
      : const [
          "Bench press",
          "Bent-over row",
          "Biceps curl",
          "Pull-up",
          "Barbell squat",
          "Deadlift",
          "Lat pulldown",
        ];
  List<String> get muscles => portuguese
      ? const [
          "Peito",
          "Costas",
          "Bíceps",
          "Costas",
          "Quadríceps",
          "Posteriores",
          "Costas",
        ]
      : const [
          "Chest",
          "Back",
          "Biceps",
          "Back",
          "Quads",
          "Hamstrings",
          "Back",
        ];
  List<String> get equipment => portuguese
      ? const ["Barra", "Peso corporal", "Cabo"]
      : const ["Barbell", "Body weight", "Cable"];
  List<String> get filters => portuguese
      ? const ["Todos", "Músculo", "Equipamento"]
      : const ["All", "Muscle", "Equipment"];
  String get tutorial =>
      portuguese ? "Adicione seus exercícios" : "Add your exercises";
  String get guide => portuguese
      ? "Busque pelo nome ou filtre pelo músculo e pelo equipamento. Toque em cada exercício para selecioná-lo."
      : "Search by name or filter by muscle and equipment. Tap each exercise to select it.";
  String get choose => portuguese ? "Escolher exercícios" : "Choose exercises";
  String get items => portuguese ? "itens" : "items";
  String get interval => portuguese ? "Intervalo padrão" : "Default rest";
  String get begin => portuguese ? "Iniciar treino" : "Start workout";
  String get target => portuguese ? "Meta" : "Target";
  String get prepare => portuguese ? "Prepare a carga" : "Prepare the load";
  String get preview => portuguese
      ? "Prévia das séries de aquecimento para este exercício."
      : "Preview warm-up sets for this exercise.";
  String get set => portuguese ? "Série" : "Set";
  String get separate => portuguese
      ? "O aquecimento fica separado das séries de trabalho."
      : "Warm-up sets are separate from working sets.";
  String get warm => portuguese ? "Adicionar aquecimento" : "Add warm-up";
  String get load => portuguese ? "Carga total" : "Total load";
  String get bar => portuguese ? "Barra de 20 kg" : "20 kg bar";
  String get side => portuguese ? "Em cada lado" : "On each side";
  String get plate => portuguese ? "Anilha de" : "Plate of";
  List<String> get sides => portuguese
      ? const ["Esquerda", "Barra", "Direita"]
      : const ["Left", "Bar", "Right"];
  String get use => portuguese ? "Usar" : "Use";
  String get maximum => portuguese ? "Uma repetição máxima" : "One-rep max";
  String get loggedSet => portuguese ? 'Série registrada' : 'Logged set';
  String get estimatePreview => portuguese
      ? 'Prévia. Alterar valores não modifica a série.'
      : 'Preview. Changing values does not edit the set.';
  String get unavailableEstimate => portuguese
      ? 'Estimativa indisponível sem carga em kg e repetições.'
      : 'Estimate unavailable without a load in kg and repetitions.';
  String get formula => portuguese
      ? "Estimativa pela fórmula de Epley"
      : "Epley formula estimate";
  String get weight => portuguese ? "Carga" : "Weight";
  String get reps => portuguese ? "Repetições" : "Repetitions";
  String get percent =>
      portuguese ? "Percentuais da estimativa" : "Percentages of estimate";
  String get change => portuguese ? "Alterar valores" : "Change values";
  List<String> get details => portuguese
      ? const ["Sobre", "Histórico", "Gráficos"]
      : const ["About", "History", "Charts"];
  String get curl => portuguese ? "Rosca direta com barra" : "Barbell curl";
  String get how => portuguese ? "Execução" : "Instructions";
  List<String> get steps => portuguese
      ? const [
          "1. Segure a barra com as palmas para cima.",
          "2. Flexione os cotovelos mantendo os braços junto ao tronco.",
          "3. Volte à posição inicial com controle.",
        ]
      : const [
          "1. Hold the bar with palms up.",
          "2. Bend your elbows keeping your arms alongside your torso.",
          "3. Return to the starting position with control.",
        ];
  String get add => portuguese ? "Adicionar ao treino" : "Add to workout";
  String get volume => portuguese ? "Volume da sessão" : "Session volume";
  String get history => portuguese ? "Ver histórico" : "View history";
  String get record => portuguese
      ? "Novo recorde no supino reto. Você aumentou a carga de 55 para 60 kg."
      : "New bench press record. Your weight increased from 55 to 60 kg.";
  String get save => portuguese ? "Salvar treino" : "Save workout";
  String get localHistory => portuguese ? 'Nesta sessão' : 'This session';
  String get noWorkouts => portuguese
      ? 'Nenhum treino salvo nesta sessão.'
      : 'No workouts saved in this session.';
  String get summaryOnly => portuguese
      ? 'Este exemplo não informa as séries e as cargas.'
      : 'Sets and weights are not provided for this example.';
  String get sampleOnly => portuguese
      ? 'Este treino é um exemplo. Nada foi salvo. Inicie uma rotina para registrar suas séries.'
      : 'This workout is an example. Nothing was saved. Start a routine to log your sets.';
  String completedAt(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final calendar = portuguese ? '$day/$month' : '$month/$day';
    return '$calendar/${date.year} · $hour:$minute';
  }

  String get june => portuguese ? "Junho" : "June";
  List<String> get dates => portuguese
      ? const ["12 jun", "10 jun", "8 jun"]
      : const ["Jun 12", "Jun 10", "Jun 8"];
  String get weeks =>
      portuguese ? "treinos em 6 semanas" : "workouts in 6 weeks";
  String get weekly => portuguese ? "Treinos por semana" : "Workouts per week";
  String get more =>
      portuguese ? "Mais com Strong Pro" : "More with Strong Pro";
  List<String> get features => portuguese
      ? const [
          "Registrar séries",
          "Descanso",
          "Rotinas ilimitadas",
          "Gráficos avançados",
          "Medidas corporais",
        ]
      : const [
          "Log sets",
          "Rest",
          "Unlimited routines",
          "Advanced charts",
          "Body measurements",
        ];
  String get tools => portuguese ? "Ferramentas" : "Tools";
  String get measure => portuguese ? "Medidas corporais" : "Body measurements";
  String get demo => portuguese
      ? "Demonstração local. Não há conexão com contas, saúde ou serviços de pagamento."
      : "Local demo. No connection to accounts, health or payment services.";
  String get sampleTotal => portuguese ? 'Total ilustrativo' : 'Sample total';
  String previewPlan(bool annual) => portuguese
      ? (annual ? 'Ver plano anual' : 'Ver plano mensal')
      : (annual ? 'View annual plan' : 'View monthly plan');
  String renewalExample(bool annual) => portuguese
      ? (annual
            ? 'Neste exemplo, a renovação é anual até o cancelamento.'
            : 'Neste exemplo, a renovação é mensal até o cancelamento.')
      : (annual
            ? 'This sample plan renews annually until cancelled.'
            : 'This sample plan renews monthly until cancelled.');
  String get cancellationExample => portuguese
      ? 'Se o plano fosse cancelado, o acesso continuaria até o fim do período pago.'
      : 'In this example, access continues until the end of the paid period if cancelled.';
  String get planDemo => portuguese
      ? 'Demonstração local. A escolha só muda a prévia. Nenhuma assinatura é criada, renovada ou cobrada.'
      : 'Local demo. Your selection only changes the preview. No subscription is created, renewed or billed.';
  String get adjust => portuguese
      ? "Informe uma carga par de 20 a 300 kg para uma barra de 20 kg."
      : "Enter an even load from 20 to 300 kg for a 20 kg bar.";
}

final class PortugueseStrongCopy extends StrongCopy {
  const PortugueseStrongCopy();
  @override
  bool get portuguese => true;
}

final class EnglishStrongCopy extends StrongCopy {
  const EnglishStrongCopy();
  @override
  bool get portuguese => false;
}
