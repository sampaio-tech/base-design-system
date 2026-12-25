import 'package:flutter/material.dart';
import 'menu_measurement.dart';
import 'weight_selection.dart';

@immutable
sealed class JourneyCopy {
  const JourneyCopy();
  static JourneyCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseCopy()
      : const EnglishCopy();
  bool get portuguese;
  String get findScreen =>
      portuguese ? 'Buscar app ou tela' : 'Find app or screen';
  String watchPreviews(int value) =>
      portuguese ? 'Watch · $value prévias' : 'Watch · $value previews';
  String get noScreens => portuguese
      ? 'Nenhuma tela encontrada. Tente outro nome.'
      : 'No screens found. Try another name.';
  String screenCount(int value) => portuguese
      ? (value == 1 ? '1 tela' : '$value telas')
      : (value == 1 ? '1 screen' : '$value screens');
  String directorySummary(int groups, int total) => portuguese
      ? '$groups grupos · ${screenCount(total)}'
      : '$groups groups · ${screenCount(total)}';
  String get flowIndex => portuguese ? 'Fluxos' : 'Flows';
  String get onboardingFlow => portuguese ? 'Primeiros passos' : 'Onboarding';
  String get subscriptionFlow => portuguese ? 'Assinatura' : 'Subscription';
  String get screenIndex => portuguese ? 'Todas as telas' : 'All screens';
  String get resetScreen =>
      portuguese ? 'Reiniciar tela de entrada' : 'Reset entry screen';
  String get switchTheme => portuguese ? 'Alternar tema' : 'Switch theme';
  String get otherExamples => portuguese ? 'Outros exemplos' : 'Other examples';
  String featureAvailability(String name, bool both) => portuguese
      ? both
            ? '$name, disponível nos dois planos'
            : '$name, disponível somente no Premium'
      : both
      ? '$name, included in both plans'
      : '$name, available only with Premium';
  String get aboutYou => portuguese ? "Sobre você" : "About you";
  String get whatIsYourName =>
      portuguese ? "Qual é o seu nome?" : "What is your name?";
  String get wellUseYourFirstNameToPersonalize => portuguese
      ? "Vamos usar seu primeiro nome para personalizar as próximas etapas."
      : "We'll use your first name to personalize the next steps.";
  String get youChooseWhichHabitsToTrack => portuguese
      ? "Você escolhe quais hábitos quer acompanhar."
      : "You choose which habits to track.";
  String get setupGoals => portuguese ? "Objetivos" : "Goals";
  String get whereWillYouStart =>
      portuguese ? "Por onde quer começar?" : "Where will you start?";
  String get chooseUpToThreePriorities => portuguese
      ? "Escolha até três prioridades."
      : "Choose up to three priorities.";
  String get changePriority => portuguese
      ? 'Desmarque uma opção para escolher outra.'
      : 'Clear one selection to choose another.';
  String get priorityChoices => portuguese
      ? "Manter meu peso;Perder peso;Ganhar peso;Planejar refeições;Beber mais água"
      : "Maintain my weight;Lose weight;Gain weight;Plan meals;Drink more water";
  String get habits => portuguese ? "Hábitos" : "Habits";
  String get whatGetsInTheWay =>
      portuguese ? "O que costuma\natrapalhar?" : "What gets in the way?";
  String get selectEverythingThatAffectsYourRoutine => portuguese
      ? "Selecione tudo o que acontece na sua rotina."
      : "Select everything that affects your routine.";
  String get obstacleChoices => portuguese
      ? "Dias muito corridos;Não sei o que preparar;Horários irregulares;Perco o ritmo com facilidade;Nada disso"
      : "Busy days;Not knowing what to cook;Irregular schedules;Losing momentum;None of these";
  String get busyDaysCallForSimpleChoices => portuguese
      ? "Dias corridos pedem\nescolhas simples"
      : "Busy days call for simple choices";
  String get lunchPlanningHint => portuguese
      ? "Que tal separar um horário para pensar no almoço de amanhã?"
      : "How about making time to plan tomorrow's lunch?";
  String get youCanStartWithJustOneMeal => portuguese
      ? "Você pode começar com uma única refeição."
      : "You can start with just one meal.";
  String get illTryIt => portuguese ? "Quero experimentar" : "I'll try it";
  String get yourWeek => portuguese ? "Sua semana" : "Your week";
  String get whatDoYouWantToPractice => portuguese
      ? "O que você quer\npraticar?"
      : "What do you want to practice?";
  String get chooseHabitsToAddToYourList => portuguese
      ? "Escolha os hábitos que vamos colocar na sua lista."
      : "Choose habits to add to your list.";
  String get habitChoices => portuguese
      ? "Planejar o almoço;Levar água comigo;Incluir frutas nos lanches;Fazer uma pausa para caminhar"
      : "Plan lunch;Carry water;Add fruit to snacks;Take a walking break";
  String get setupPlanning => portuguese ? "Planejamento" : "Planning";
  String get doYouUsuallyPlanYourMeals => portuguese
      ? "Você costuma planejar\nas refeições?"
      : "Do you usually plan your meals?";
  String get thinkOfTheLastFourWeeks => portuguese
      ? "Pense nas últimas quatro semanas."
      : "Think of the last four weeks.";
  String get planningFrequencyChoices => portuguese
      ? "Nunca;Às vezes;Na maioria dos dias;Todos os dias"
      : "Never;Sometimes;Most days;Every day";
  String get wantToPlanYourWeekHere => portuguese
      ? "Quer planejar sua\nsemana aqui?"
      : "Want to plan your week here?";
  String get chooseWhichDaysToPlanLunch => portuguese
      ? "Marque os dias em que deseja organizar o almoço."
      : "Choose which days to plan lunch.";
  String get thisWeek => portuguese ? "Esta semana" : "This week";
  String get fourLunchesSelectedYouCanChangeDays => portuguese
      ? "Quatro almoços selecionados. Você pode trocar os dias depois."
      : "Four lunches selected. You can change days later.";
  String get planLunches => portuguese ? 'Planejar almoços' : 'Plan lunches';
  String get saveLunchDays => portuguese ? 'Salvar dias' : 'Save days';
  String get deferLunches => portuguese ? 'Adiar planejamento' : 'Plan later';
  String get cancelLunchEdit => portuguese ? 'Cancelar' : 'Cancel';
  String lunchSummary(int count) => switch (count) {
    0 => portuguese ? 'Ainda sem dias definidos' : 'No days set yet',
    1 => portuguese ? '1 almoço por semana' : '1 lunch per week',
    4 => fourLunchesPerWeek,
    _ => portuguese ? '$count almoços por semana' : '$count lunches per week',
  };

  String lunchDay(int index) {
    final labels = portuguese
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
    return '${labels[index]}, ${index + 2}';
  }

  String get useTheseDays => portuguese ? "Usar estes dias" : "Use these days";
  String get notNow => portuguese ? "Agora não" : "Not now";
  String get howActiveAreYouOutsideWorkouts => portuguese
      ? "Quanto você se\nmovimenta fora dos\ntreinos?"
      : "How active are you outside workouts?";
  String get considerYourCommuteAndWork => portuguese
      ? "Considere seus deslocamentos e o trabalho."
      : "Consider your commute and work.";
  String get checkYourDetails =>
      portuguese ? "Confira seus dados" : "Check your details";
  String get theseDetailsHelpSetUpYourProfile => portuguese
      ? "Essas informações ajudam a configurar seu perfil."
      : "These details help set up your profile.";
  String get personalDataLabels => portuguese
      ? "Nome;Nascimento;Altura;Peso atual"
      : "Name;Birthday;Height;Current weight";
  String get june => portuguese ? "12 de junho de 1996" : "June 12, 1996";
  String get howManyDaysWillYouLog => portuguese
      ? "Quantos dias quer\nregistrar?"
      : "How many days will you log?";
  String get frequencyHint => portuguese
      ? "Comece com uma frequência que caiba na rotina."
      : "Start with a frequency that fits your routine.";
  String get days => portuguese ? "dias" : "days";
  String get weeklyGoalHint => portuguese
      ? "Seu objetivo é registrar pelo menos uma refeição em quatro dias da semana."
      : "Your goal is to log at least one meal on four days a week.";
  String get personalPlan => portuguese ? "Plano pessoal" : "Personal plan";
  String get hereIsWhatYouChoseToTrack => portuguese
      ? "Aqui está o que você escolheu acompanhar."
      : "Here is what you chose to track.";
  String get setupHabit => portuguese ? "Hábito" : "Habit";
  String get fourLunchesPerWeek =>
      portuguese ? "Quatro almoços por semana" : "Four lunches per week";
  String get startMyWeek =>
      portuguese ? "Começar minha semana" : "Start my week";
  String get oneHabitAtATime =>
      portuguese ? "Um hábito por vez" : "One habit at a time";
  String get weeklyHabitHint => portuguese
      ? "Escolha uma mudança pequena para praticar nesta semana."
      : "Choose one small change to practice this week.";
  String get startWithAPhoto =>
      portuguese ? "Uma foto para\ncomeçar" : "Start with a photo";
  String get photoWelcomeHint => portuguese
      ? "Veja como conferir os alimentos e ajustar as porções de uma refeição."
      : "See how to review foods and adjust portions in a meal.";
  String get whatIsYourGender =>
      portuguese ? "Qual é o seu gênero?" : "What is your gender?";
  String get chooseAnOptionForYourProfile => portuguese
      ? "Escolha uma opção para o seu perfil."
      : "Choose an option for your profile.";
  String get trainingFrequencyTitle => portuguese
      ? "Quantas vezes você\ntreina por semana?"
      : "How often do you work out each week?";
  String get thinkOfATypicalWeek =>
      portuguese ? "Considere uma semana típica." : "Think of a typical week.";
  String get workoutFrequencyOptions => portuguese
      ? "0 a 2 vezes;3 a 5 vezes;6 vezes ou mais"
      : "0 to 2 times;3 to 5 times;6 or more times";
  String get trainingFrequencyHints => portuguese
      ? "Poucos treinos;Treinos frequentes;Quase todos os dias"
      : "Few workouts;Frequent workouts;Almost every day";
  String get yourHistory => portuguese ? "Seu histórico" : "Your history";
  String get haveYouUsedAFoodDiary => portuguese
      ? "Já usou um diário\nalimentar?"
      : "Have you used a food diary?";
  String get weCanTailorYourFirstTips => portuguese
      ? "Assim podemos adaptar as dicas iniciais."
      : "We can tailor your first tips.";
  String get foodDiaryExperienceChoices => portuguese
      ? "É minha primeira vez;Já usei outro aplicativo"
      : "It's my first time;I've used another app";
  String get photoReviewHint => portuguese
      ? "Na primeira foto, você poderá revisar cada item identificado."
      : "You can review every item in your first photo.";
  String get whatIsYourHeightAndWeight => portuguese
      ? "Qual é sua altura e seu\npeso?"
      : "What is your height and weight?";
  String get chooseYourPreferredUnits => portuguese
      ? "Escolha o sistema de medidas que prefere."
      : "Choose your preferred units.";
  String get whatIsYourDateOfBirth => portuguese
      ? "Qual é sua data de\nnascimento?"
      : "What is your date of birth?";
  String get adjustTheColumnsToChooseADate => portuguese
      ? "Ajuste as colunas para selecionar a data."
      : "Adjust the columns to choose a date.";
  String get yourFocus => portuguese ? "Seu foco" : "Your focus";
  String get whatDoYouWantToAchieve => portuguese
      ? "O que você quer\nalcançar?"
      : "What do you want to achieve?";
  String get chooseYourMainGoal =>
      portuguese ? "Escolha seu objetivo principal." : "Choose your main goal.";
  String weightTitle(WeightGoal goal) => switch (goal) {
    LoseWeight() => portuguese ? 'Meta ao perder peso' : 'Weight loss goal',
    MaintainWeight() => whatWeightDoYouWantToMaintain,
    GainWeight() => portuguese ? 'Meta ao ganhar peso' : 'Weight gain goal',
  };

  String weightLabel(WeightSelection selection, int value) =>
      '${selection.display(value, portuguese: portuguese)} ${selection.unit}';

  String weightDescription(WeightSelection selection) {
    if (selection.goal is MaintainWeight && selection.matchesGoal) {
      return slideTheRulerToChooseYourTarget;
    }
    final reference = weightLabel(selection, selection.reference);
    return portuguese
        ? 'Peso informado: $reference. Deslize a régua para ajustar sua escolha.'
        : 'Weight entered: $reference. Slide the ruler to adjust your choice.';
  }

  String weightNote(WeightSelection selection) {
    if (!selection.matchesGoal) {
      if (selection.reference == selection.kilograms) {
        return portuguese
            ? 'O valor ainda é igual ao peso informado. Ajuste a escolha ou reveja o objetivo.'
            : 'This still matches your starting weight. Adjust your choice or review your goal.';
      }
      final target = weightLabel(selection, selection.kilograms);
      final reference = weightLabel(selection, selection.reference);
      final above = selection.kilograms > selection.reference;
      return portuguese
          ? '$target fica ${above ? "acima" : "abaixo"} de $reference. Isso não corresponde ao objetivo.'
          : '$target is ${above ? "above" : "below"} $reference. This does not match your goal.';
    }
    return switch (selection.goal) {
      MaintainWeight() => theSelectedValueEqualsYourCurrentWeight,
      LoseWeight() =>
        portuguese
            ? 'Você escolheu um valor abaixo do peso informado.'
            : 'Your choice is below the weight you entered.',
      GainWeight() =>
        portuguese
            ? 'Você escolheu um valor acima do peso informado.'
            : 'Your choice is above the weight you entered.',
    };
  }

  String get reviewWeightGoal => portuguese ? 'Rever objetivo' : 'Review goal';

  String get whatWeightDoYouWantToMaintain => portuguese
      ? "Qual peso quer manter?"
      : "What weight do you want to maintain?";
  String get slideTheRulerToChooseYourTarget => portuguese
      ? "Deslize a régua para escolher seu valor de referência."
      : "Slide the ruler to choose your target.";
  String get theSelectedValueEqualsYourCurrentWeight => portuguese
      ? "O valor selecionado é igual ao seu peso atual."
      : "The selected value equals your current weight.";
  String get whatMakesLoggingHard =>
      portuguese ? "O que dificulta o\nregistro?" : "What makes logging hard?";
  String get chooseTheMainChallenge => portuguese
      ? "Escolha a principal dificuldade."
      : "Choose the main challenge.";
  String get loggingObstacleChoices => portuguese
      ? "Falta de tempo;Estimar as porções;Procurar cada ingrediente;Lembrar de registrar"
      : "Lack of time;Estimating portions;Looking up ingredients;Remembering to log";
  String get doYouFollowADiet =>
      portuguese ? "Você segue alguma\ndieta?" : "Do you follow a diet?";
  String get chooseTheClosestMatchToYourDiet => portuguese
      ? "Escolha a opção mais próxima da sua alimentação."
      : "Choose the closest match to your diet.";
  String get dietaryChoices => portuguese
      ? "Sem restrições;Vegetariana;Vegana;Low carb;Sem lactose;Sem glúten"
      : "No restrictions;Vegetarian;Vegan;Low carb;Lactose free;Gluten free";
  String get diarySettingsTitle => portuguese
      ? "Como quer usar o\ndiário?"
      : "How do you want to use the diary?";
  String get diarySettingsHint => portuguese
      ? "Você pode mudar essas escolhas a qualquer momento."
      : "You can change these choices at any time.";
  String get diarySettings => portuguese
      ? "Começar pela câmera;Revisar antes de salvar;Mostrar exercícios"
      : "Start with camera;Review before saving;Show exercise";
  String get diarySettingHints => portuguese
      ? "Abrir o registro por foto;Conferir ingredientes e porções;Incluir atividade no resumo"
      : "Open photo logging;Check ingredients and portions;Include activity in summary";
  String get manualEntryIsAlwaysAvailable => portuguese
      ? "A entrada manual continua disponível."
      : "Manual entry is always available.";
  String get firstPhoto => portuguese ? "Primeira foto" : "First photo";
  String get checkBeforeSaving =>
      portuguese ? "Confira antes de salvar" : "Check before saving";
  String get sampleMealDescription => portuguese
      ? "Exemplo sem análise automática."
      : "Example only. No automatic analysis.";
  String get sampleFoodNames =>
      portuguese ? "Panquecas;Frutas vermelhas" : "Pancakes;Berries";
  String get photoPortions =>
      portuguese ? "2 unidades · 140 g;40 g" : "2 servings · 140 g;40 g";
  String get sampleTotal => portuguese ? 'Total do exemplo' : 'Sample total';
  String get fixedTotal => portuguese
      ? 'Valor fixo, mesmo ao editar as porções.'
      : 'This value stays fixed when you edit portions.';
  String get cameraDiaryTitle =>
      portuguese ? 'Como quer usar\no diário?' : diarySettingsTitle;
  String get reviewPortions =>
      portuguese ? 'Confira as porções' : 'Review portions';
  String get viewPlans => portuguese ? 'Ver planos' : 'View plans';
  String get samplePhoto => portuguese ? 'Foto de exemplo' : 'Sample photo';
  String get missingPhoto =>
      portuguese ? 'Foto indisponível' : 'Photo unavailable';
  String get manualHelp =>
      portuguese ? 'Como registrar manualmente' : 'How to log manually';
  String get manualInstructions => portuguese
      ? 'Toque no lápis ao lado de um alimento para editar a porção. Neste exemplo, só o texto muda. Nenhum registro é salvo no diário.'
      : 'Tap the pencil beside a food to edit its portion. This example only changes the text. Nothing is saved to a diary.';
  String editPortion(String food) =>
      portuguese ? 'Editar porção de $food' : 'Edit portion of $food';
  String get myProfile => portuguese ? "Meu perfil" : "My profile";
  String get whatIsYourGoal =>
      portuguese ? "Qual é seu objetivo?" : "What is your goal?";
  String get startWithWhatYouWantToTrack => portuguese
      ? "Comece pelo que você quer acompanhar no dia a dia."
      : "Start with what you want to track every day.";
  String get goalEditingHint => portuguese
      ? "Você pode rever o objetivo ao editar o perfil."
      : "You can change this goal in your profile.";
  String get whatIsYourActivityRoutine => portuguese
      ? "Como é sua rotina de\natividade?"
      : "What is your activity routine?";
  String get includeStandingAndCommuting => portuguese
      ? "Inclua o tempo em pé e os deslocamentos."
      : "Include standing and commuting.";
  String get chooseYourDateOfBirth => portuguese
      ? "Selecione sua data de nascimento."
      : "Choose your date of birth.";
  String get whatIsYourSex =>
      portuguese ? "Qual é seu sexo?" : "What is your sex?";
  String get answeringIsOptional =>
      portuguese ? "Responder é opcional." : "Answering is optional.";
  String get whatDoYouWeighToday =>
      portuguese ? "Quanto você pesa hoje?" : "What do you weigh today?";
  String get useYourMostRecentMeasurement => portuguese
      ? "Use o valor da sua pesagem mais recente."
      : "Use your most recent measurement.";
  String get weightUnits => portuguese ? "Quilos;Libras" : "Kilograms;Pounds";
  String weightSessionHint(MenuWeight? confirmed) {
    if (confirmed == null) {
      return portuguese
          ? 'Este peso vale só nesta sessão.'
          : 'This weight is for this session only.';
    }
    final value = confirmed.imperial
        ? '${measurementDecimal(MenuWeight.pounds(confirmed.amount), 1)} lb'
        : '${confirmed.amount} kg';
    return portuguese
        ? 'Confirmado nesta sessão: $value.'
        : 'Confirmed this session: $value.';
  }

  String measurementDecimal(double value, int digits) {
    final text = value.toStringAsFixed(digits);
    return portuguese ? text.replaceAll('.', ',') : text;
  }

  String imperialHeight(int centimeters, {bool compact = false}) {
    final height = MenuHeight.split(centimeters);
    final inches = measurementDecimal(height.inches, 1);
    if (compact) return '${height.feet}′$inches″';
    final feet = portuguese ? (height.feet == 1 ? 'pé' : 'pés') : 'ft';
    return '${height.feet} $feet $inches';
  }

  String get inchUnit => portuguese ? 'pol' : 'in';

  String get howTallAreYou =>
      portuguese ? "Qual é sua altura?" : "How tall are you?";
  String get chooseAUnitAndAdjustTheRuler => portuguese
      ? "Escolha a unidade e ajuste a régua."
      : "Choose a unit and adjust the ruler.";
  String get heightUnits => portuguese
      ? "Centímetros;Pés e polegadas"
      : "Centimeters;Feet and inches";
  String heightConversion(int centimeters) {
    final meters = measurementDecimal(centimeters / 100, 2);
    return portuguese
        ? '$centimeters cm equivalem a $meters m.'
        : '$centimeters cm equals $meters m.';
  }

  String get setupMyFood => portuguese ? "Minha alimentação" : "My food";
  String get whatIsYourEatingStyle =>
      portuguese ? "Como é a sua\nalimentação?" : "What is your eating style?";
  String get chooseTheStyleThatFitsYourRoutine => portuguese
      ? "Selecione o estilo que mais combina com sua rotina."
      : "Choose the style that fits your routine.";
  String get whatDoYouLikeToEat =>
      portuguese ? "O que você gosta de\ncomer?" : "What do you like to eat?";
  String get frequentFoodsHint => portuguese
      ? "Marque os alimentos que costuma incluir nas refeições."
      : "Select foods you often include in your meals.";
  String get foodChoices => portuguese
      ? "Ovos;Frango;Arroz;Frutas;Pão;Iogurte"
      : "Eggs;Chicken;Rice;Fruit;Bread;Yogurt";
  String get howManyMealsPerDay =>
      portuguese ? "Quantas refeições por\ndia?" : "How many meals per day?";
  String get adjustTheTimeForEachMeal => portuguese
      ? "Ajuste o horário de cada refeição."
      : "Adjust the time for each meal.";
  String get mealTimeHint => portuguese ? 'Horário (HH:mm)' : 'Time (HH:mm)';
  String get invalidMealTime => portuguese
      ? 'Informe um horário entre 00:00 e 23:59.'
      : 'Enter a time from 00:00 to 23:59.';
  String editMealTime(String name) =>
      portuguese ? 'Editar horário de $name' : 'Edit time for $name';
  String get menuFoodsTitle =>
      portuguese ? 'O que você gosta\nde comer?' : whatDoYouLikeToEat;
  String get menuScheduleTitle =>
      portuguese ? 'Quantas refeições\npor dia?' : howManyMealsPerDay;
  String get mealNames => portuguese
      ? "Café da manhã;Almoço;Lanche;Jantar;Lanche 2;Ceia"
      : "Breakfast;Lunch;Snack;Dinner;Snack 2;Supper";
  String get myPlan => portuguese ? "Meu plano" : "My plan";
  String get whenShouldWeReviewYourPlan => portuguese
      ? "Quando quer revisar seu\nplano?"
      : "When should we review your plan?";
  String get chooseWhenToReviewYourChoices => portuguese
      ? "Escolha um intervalo para rever suas escolhas."
      : "Choose when to review your choices.";
  String get weeks => portuguese ? "semanas" : "weeks";
  String get youCanChangeMealTimesAndFoods => portuguese
      ? "Na revisão, você pode ajustar os horários e trocar alimentos."
      : "You can change meal times and foods during your review.";
  String get wantReminders =>
      portuguese ? "Quer receber\nlembretes?" : "Want reminders?";
  String get reminderChoices => portuguese
      ? "Beber água;Horários das refeições;Revisão do plano"
      : "Drink water;Meal times;Plan review";
  String get reminderExample => portuguese
      ? 'Escolha o que quer testar no exemplo.'
      : 'Choose what to try in this demo.';
  List<String> routineHints(int count, int weeks) => portuguese
      ? [
          'Durante o dia',
          '$count horários no exemplo',
          'A cada $weeks semanas no exemplo',
        ]
      : [
          'During the day',
          '$count example times',
          'Every $weeks weeks in this demo',
        ];
  String get remindersLocal => portuguese
      ? 'Só nesta demonstração. Nenhum lembrete será agendado.'
      : 'Only in this demo. No reminders will be scheduled.';
  String get noReminders =>
      portuguese ? 'Nenhum lembrete agendado' : 'No reminders scheduled';
  String get deferredReminders => portuguese
      ? 'Lembretes adiados. Nada agendado.'
      : 'Reminders skipped. Nothing scheduled.';
  String routineSummary(int count, int weeks) => portuguese
      ? 'Plano de exemplo com $count refeições.\nRevisão a cada $weeks semanas no exemplo.'
      : 'Example plan with $count meals.\nReview every $weeks weeks in this demo.';
  String editRoutineMeal(String name) =>
      portuguese ? 'Editar $name' : 'Edit $name';
  String get missingFood =>
      portuguese ? 'Informe um alimento.' : 'Enter a food.';
  String get saveMeal => portuguese ? 'Salvar' : 'Save';
  String get routineBenefits =>
      portuguese ? 'Ver benefícios Premium' : 'View Premium benefits';
  String get aDayYourWay =>
      portuguese ? "Um dia do seu jeito" : "A day your way";
  String get mealExamples => portuguese
      ? "Iogurte com frutas;Arroz, feijão, ovos e salada;Banana e iogurte;Omelete com legumes;Torrada;Frutas"
      : "Yogurt with fruit;Rice, beans, eggs and salad;Banana and yogurt;Vegetable omelet;Toast;Fruit";
  String get mealEditingHint => portuguese
      ? "Toque no lápis para trocar um alimento ou editar o horário."
      : "Tap the pencil to change food or edit a time.";
  String get openMyPlan => portuguese ? "Abrir meu plano" : "Open my plan";
  String get birth =>
      portuguese ? "Quando você nasceu?" : "When were you born?";
  String get birthDetail => portuguese
      ? "Selecione o dia, o mês e o ano."
      : "Choose the day, month and year.";
  String get gender =>
      portuguese ? "Como você se\nidentifica?" : "How do you identify?";
  String get genderDetail => portuguese
      ? "Você pode alterar essa informação no perfil."
      : "You can change this in your profile.";
  String get genderOptions => portuguese
      ? "Feminino;Masculino;Outro;Prefiro não responder"
      : "Female;Male;Other;Prefer not to say";
  String get preferences => portuguese ? "Preferências" : "Preferences";
  String get goalTitle => portuguese
      ? "Qual é seu objetivo\nagora?"
      : "What's your goal\nright now?";
  String get goalDetail => portuguese
      ? "Escolha o que faz sentido para o seu momento."
      : "Choose what works for you today.";
  String get goals => portuguese
      ? "Perder peso;Manter o peso;Ganhar peso"
      : "Lose weight;Maintain weight;Gain weight";
  String get goalNote => portuguese
      ? "Você pode acompanhar suas refeições sem definir uma meta de peso."
      : "You can log meals without setting a weight goal.";
  String get routine => portuguese ? "Rotina" : "Routine";
  String get activity =>
      portuguese ? "Como é seu dia a dia?" : "What does your day look like?";
  String get activityDetail => portuguese
      ? "Pense em uma semana típica de trabalho ou estudo."
      : "Think about a typical week at work or school.";
  String get levels => portuguese
      ? "Pouco ativo;Levemente ativo;Moderadamente ativo;Muito ativo"
      : "Inactive;Lightly active;Moderately active;Very active";
  String get examples => portuguese
      ? "Passo a maior parte do dia sentado.;Caminho em alguns momentos do dia.;Fico em movimento boa parte do dia.;Faço esforço físico intenso na rotina."
      : "I spend most of my day sitting.;I sometimes walk during the day.;I move around most of the day.;My day involves intense physical effort.";
  String get measure => portuguese ? "Medidas" : "Measurements";
  String get measurementHeight => portuguese ? 'Altura' : 'Height';
  String get measurementWeight => portuguese ? 'Peso' : 'Weight';
  String get saveMeasurements =>
      portuguese ? 'Salvar medidas' : 'Save measurements';
  String get measureTitle =>
      portuguese ? "Quais são suas\nmedidas?" : "What are your\nmeasurements?";
  String get measureDetail => portuguese
      ? "Ajuste as duas colunas ou troque as unidades."
      : "Adjust both columns or change units.";
  String get metric => portuguese ? "Métrico" : "Metric";
  String get tracking => portuguese
      ? "O que você quer\nacompanhar?"
      : "What would you like\nto track?";
  String get trackingDetail => portuguese
      ? "Escolha o que aparece no resumo diário."
      : "Choose what appears in your daily summary.";
  String get metrics => portuguese
      ? "Calorias;Macronutrientes;Água;Peso"
      : "Calories;Macronutrients;Water;Weight";
  String get metricHints => portuguese
      ? "Total de energia consumida;Carboidratos, proteínas\ne gorduras;Copos e garrafas;Variação ao longo do tempo"
      : "Total energy consumed;Carbs, protein and fat;Glasses and bottles;Change over time";
  String get metricNote => portuguese
      ? "Seu resumo começa com os dados que você registrar."
      : "Your summary starts with the data you log.";
  String get yourProfile => portuguese ? "Seu perfil" : "Your profile";
  String get review => portuguese ? "Tudo certo" : "All set";
  String get reviewDetail => portuguese
      ? "Toque no lápis para corrigir uma resposta."
      : "Tap the pencil to correct an answer.";
  String get goal => portuguese ? "Objetivo" : "Goal";
  String get activityLabel => portuguese ? "Atividade" : "Activity";
  String get moderate => portuguese ? "Moderada" : "Moderate";
  String get calories =>
      portuguese ? "Calorias e macros" : "Calories and macros";
  String get create => portuguese ? "Criar perfil" : "Create profile";
  String get diary => portuguese ? "Seu diário" : "Your diary";
  String get log => portuguese
      ? "Vamos registrar o café\nda manhã?"
      : "Ready to log\nbreakfast?";
  String get logDetail => portuguese
      ? "Escolha uma forma de adicionar seu primeiro alimento."
      : "Choose how to add your first food.";
  String get methods => portuguese
      ? "Digitar um alimento;Fotografar o prato;Descrever por voz"
      : "Type a food;Photograph your plate;Describe by voice";
  String get methodHints => portuguese
      ? 'Preencha os dados ou use o exemplo.;Câmera indisponível nesta galeria.;Voz indisponível nesta galeria.'
      : 'Enter details or use the example.;Camera unavailable in this gallery.;Voice unavailable in this gallery.';
  String get entrySaved => portuguese
      ? 'Registro salvo neste diário local.'
      : 'Entry saved to this local diary.';
  String get localDiary =>
      portuguese ? 'Hoje · Demonstração local' : 'Today · Local demo';
  String get emptyDiary => portuguese ? 'Sem registros' : 'No entries';
  String get openDiary => portuguese ? 'Abrir diário' : 'Open diary';
  String get premiumDetails =>
      portuguese ? 'Ver benefícios Premium' : 'View Premium benefits';
  String get returnToEntry =>
      portuguese ? 'Voltar ao registro' : 'Back to entry';
  String get finishEntry => portuguese ? 'Concluir' : 'Done';
  String get manualNotice => portuguese
      ? 'Você pode digitar o alimento. Nenhum registro foi criado.'
      : 'You can type the food instead. No entry was created.';
  String get exampleReview => portuguese
      ? 'Iogurte de exemplo. Confira os valores antes de salvar neste diário local.'
      : 'Example yogurt. Check the values before saving to this local diary.';
  String get manualReview => portuguese
      ? 'Confira os dados que você informou para esta porção.'
      : 'Check the values you entered for this serving.';
  String get useYogurt =>
      portuguese ? 'Usar exemplo de iogurte' : 'Use yogurt example';
  String get baseServing => portuguese
      ? 'Exemplo por 170 g. Só a porção altera os valores.'
      : 'Example per 170 g. Only the serving size changes the values.';
  String get explicitValues => portuguese
      ? 'Informe os valores desta porção. Não estimamos nutrientes. Ao mudar o alimento ou a porção, preencha os valores novamente.'
      : 'Enter values for this serving. We do not estimate nutrients. Changing the food or serving clears the values.';
  String get missingNutrition => portuguese
      ? 'Dados incompletos. Informe o alimento, uma porção positiva e todos os valores. Zero é válido para energia e nutrientes.'
      : 'Missing data. Enter a food, a positive serving and all values. Zero is valid for energy and nutrients.';
  String get reviewEntry => portuguese ? 'Revisar registro' : 'Review entry';
  String get editExample => portuguese ? 'Editar exemplo' : 'Edit example';
  String get entryFood => portuguese ? 'Alimento' : 'Food';
  String get entryAmount => portuguese ? 'Porção (g)' : 'Serving (g)';
  String get entryEnergy => portuguese ? 'Energia (kcal)' : 'Energy (kcal)';
  String get entryCarbs => portuguese ? 'Carboidratos' : 'Carbs';
  String get entryProtein => portuguese ? 'Proteína' : 'Protein';
  String get entryFat => portuguese ? 'Gordura' : 'Fat';
  String get dailyTotal => portuguese ? 'Total do dia' : 'Daily total';

  String entryNumber(double value) {
    final text = value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return portuguese ? text.replaceAll('.', ',') : text;
  }

  String entryMacros(double carbs, double protein, double fat) =>
      '$entryCarbs ${entryNumber(carbs)} g · $entryProtein ${entryNumber(protein)} g · $entryFat ${entryNumber(fat)} g';
  String get add => portuguese ? "Adicionar alimento" : "Add food";
  String get explore =>
      portuguese ? "Explorar o diário antes" : "Explore the diary first";
  String get record =>
      portuguese ? "Seu primeiro registro" : "Your first entry";
  String get recordDetail => portuguese
      ? "Confira a porção e os valores que você digitou."
      : "Check the serving and values you entered.";
  String get yogurt => portuguese ? "Iogurte grego" : "Greek yogurt";
  String get nutrients => portuguese
      ? "20 g de carboidratos · 12 g de proteína · 2 g de gordura"
      : "20 g carbs · 12 g protein · 2 g fat";
  String get save =>
      portuguese ? "Salvar e abrir o diário" : "Save and open diary";
  String get introduction => portuguese ? 'O que tem no\nseu prato?' : welcome;
  String get goalPrompt => portuguese
      ? 'Escolha o que faz sentido para\no seu momento.'
      : goalDetail;
  String get welcome =>
      portuguese ? "O que tem no seu\nprato?" : "What's on your\nplate?";
  String get description => portuguese
      ? "Registre suas refeições e acompanhe calorias e macros ao longo do dia."
      : "Log meals and track calories and macros throughout your day.";
  String get start => portuguese ? "Começar" : "Get started";
  String get account =>
      portuguese ? "Já tenho uma conta" : "I already have an account";
  String get name =>
      portuguese ? "Como podemos chamar\nvocê?" : "What should we call\nyou?";
  String get user =>
      portuguese ? "Escolha seu nome de\nusuário" : "Choose your\nusername";
  String get hint => portuguese
      ? "Esse nome aparece no seu diário."
      : "This name appears in your diary.";
  String get rules => portuguese
      ? "Use letras, números e pontos."
      : "Use letters, numbers and periods.";
  String get profile => portuguese ? "Perfil" : "Profile";
  String get available =>
      portuguese ? "Nome de usuário disponível." : "Username available.";
  String get next => portuguese ? "Continuar" : "Continue";
  String get mealPhotograph =>
      portuguese ? 'Foto da refeição' : 'Meal photograph';
  String get breakfast => portuguese ? "Café da manhã" : "Breakfast";
  String get macros => portuguese ? "Ver macros" : "View macros";
  String get demoHeader =>
      portuguese ? 'Demonstração sem cobrança' : 'Demo only · No charge';
  String get comparePlans => portuguese ? 'Comparar planos' : 'Compare plans';
  String get reviewTrial =>
      portuguese ? 'Ver os 7 dias grátis' : 'Review the 7 free days';
  String get simulateTrial =>
      portuguese ? 'Simular teste de 7 dias' : 'Simulate 7-day trial';
  String get premiumQuestion =>
      portuguese ? 'O que muda com\no Premium?' : comparison;
  String get annualDetail => portuguese
      ? '7 dias grátis · equivale a R\$ 9,95/mês'
      : '7 free days · equivalent to R\$ 9.95/month';
  String get monthlyAmount =>
      portuguese ? '$monthlyPrice por mês' : '$monthlyPrice per month';
  String get withoutTrial =>
      portuguese ? 'Sem período de teste' : 'No free trial';
  String get monthlyConditions => portuguese
      ? 'Plano mensal sem período de teste.\n$monthlyAmount. Cancele antes da renovação.'
      : 'Monthly plan without a free trial.\n$monthlyAmount. Cancel before renewal.';
  String get restoreDemo => portuguese
      ? 'Esta demonstração não acessa sua conta da loja nem restaura compras.'
      : 'This demo cannot access your store account or restore purchases.';
  String get termsDemo => portuguese
      ? 'Os planos e preços são ilustrativos. Nenhuma assinatura é criada ou renovada.'
      : 'Plans and prices are illustrative. No subscription is created or renewed.';
  String get privacyDemo => portuguese
      ? 'A escolha do plano fica nesta sessão. Nenhum dado é enviado à loja.'
      : 'Your choice stays in this session. No data is sent to the store.';
  String get benefits => portuguese
      ? "Seu diário com\nmenos digitação"
      : "Your diary with\nless typing";
  String get comparison =>
      portuguese ? "O que muda com o\nPremium?" : "What changes with\nPremium?";
  String get trial => portuguese
      ? "Como funcionam\nos 7 dias grátis?"
      : "How does the 7-day\ntrial work?";
  String get features => portuguese ? "Recursos" : "Features";
  String get free => portuguese ? "Grátis" : "Free";
  String get manual => portuguese ? "Registro manual" : "Manual entry";
  String get summary => portuguese ? "Resumo diário" : "Daily summary";
  String get photo => portuguese ? "Registro por foto" : "Photo logging";
  String get voice => portuguese ? "Registro por voz" : "Voice logging";
  String get weekly => portuguese ? "Relatório semanal" : "Weekly report";
  String get annual => portuguese ? "Anual" : "Annual";
  String get monthly => portuguese ? "Mensal" : "Monthly";
  String get perMonth => portuguese ? "R\$ 9,95 por mês" : "R\$ 9.95 per month";
  String get noTrial => portuguese ? "Por mês, sem teste" : "Monthly, no trial";
  String get price => portuguese ? "R\$ 119,40" : "R\$ 119.40";
  String get monthlyPrice => portuguese ? "R\$ 19,90" : "R\$ 19.90";
  String get terms => portuguese ? "Termos" : "Terms";
  String get privacy => portuguese ? "Privacidade" : "Privacy";
  String get restore => portuguese ? "Restaurar compras" : "Restore purchases";
  String get disclaimer => portuguese
      ? "Após 7 dias grátis, renovação automática por\nR\$ 119,40 ao ano. Cancele antes para não pagar."
      : "After 7 free days, automatically renews at\nR\$ 119.40 a year. Cancel before being charged.";
  String get tryFree =>
      portuguese ? "Testar grátis por 7 dias" : "Try free for 7 days";
  String get intro => portuguese
      ? "Experimente o plano anual sem pagar hoje."
      : "Try the annual plan with nothing due today.";
  String get today => portuguese ? "Hoje" : "Today";
  String get sampleTrialIntro => portuguese
      ? 'Plano anual e 7 dias ilustrativos.'
      : 'Sample annual plan and 7-day trial.';
  String get sampleTrialEnd => portuguese
      ? 'Fim da demonstração. Nenhuma assinatura é iniciada.'
      : 'The demo ends. No subscription starts.';
  String get sampleAnnualPrice =>
      portuguese ? 'Preço ilustrativo' : 'Sample price';
  String get sampleTrialDisclaimer => portuguese
      ? 'Valores ilustrativos. Nenhuma assinatura, renovação ou cobrança.'
      : 'Sample prices. No subscription, renewal or charge.';
  String get aboutDemo =>
      portuguese ? 'Sobre a demonstração' : 'About this demo';
  String menuDayExample(int? count) {
    if (count == null) {
      return portuguese
          ? 'Exemplo de cardápio com 4 refeições por dia.'
          : 'Sample menu with 4 meals per day.';
    }
    return portuguese
        ? 'Seu plano local tem $count refeições por dia.'
        : 'Your local plan has $count meals per day.';
  }

  String get menuSwapExample => portuguese
      ? 'Exemplo de troca de ingrediente. Nenhuma lista é gerada.'
      : 'Example ingredient swap. No shopping list is generated.';
  String get menuAnnualPreview =>
      portuguese ? 'Ver exemplo de 7 dias' : 'View 7-day example';
  String get menuMonthlyPreview =>
      portuguese ? 'Ver exemplo mensal' : 'View monthly example';
  String get menuMonthlyDisclaimer => portuguese
      ? 'Mensal ilustrativo · $monthlyPrice. Sem teste ou cobrança.'
      : 'Sample monthly price · $monthlyPrice. No trial or charge.';
  String get menuMonthlyNotice => portuguese
      ? 'Exemplo mensal de $monthlyPrice, sem teste, assinatura ou cobrança.'
      : 'Monthly example at $monthlyPrice. No trial, subscription or charge.';
  String get menuAnnualNotice => portuguese
      ? 'Nenhum teste foi ativado. Não há assinatura ou cobrança.'
      : 'The 7 days are illustrative. No trial, subscription or charge started.';
  String get cameraTrialNotice => portuguese
      ? 'Nenhum teste foi ativado. Não há análise de foto, assinatura ou cobrança.'
      : 'No trial was activated. No photo analysis, subscription or charge.';
  String get lunchExample => portuguese
      ? 'Exemplo de planejamento com quatro almoços na semana.'
      : 'Example plan with four lunches this week.';
  String get lunchesDeferred => portuguese
      ? 'Você ainda não definiu os dias de almoço.'
      : 'You haven’t picked any lunch days yet.';
  String chosenLunches(int count) => switch (count) {
    0 => lunchesDeferred,
    1 =>
      portuguese
          ? 'Você escolheu 1 almoço para esta semana.'
          : 'You picked 1 lunch this week.',
    _ =>
      portuguese
          ? 'Você escolheu $count almoços para esta semana.'
          : 'You picked $count lunches this week.',
  };
  String get todayDetail => portuguese
      ? "Fotografe uma refeição e ajuste as porções antes de salvar."
      : "Take a picture of a meal and adjust portions before saving.";
  String get six => portuguese ? "No sexto dia" : "On day six";
  String get sixDetail => portuguese
      ? "Veja como seus macros variaram ao longo da semana."
      : "See how your macros changed over the week.";
  String get seven => portuguese ? "Após 7 dias" : "After 7 days";
  String get sevenDetail => portuguese
      ? "A assinatura anual começa se você não cancelar durante o teste."
      : "Your annual subscription starts unless you cancel during the trial.";
  String get total => portuguese ? "Total de hoje" : "Due today";
  String get zero => portuguese ? "R\$ 0,00" : "R\$ 0.00";
  String get after => portuguese ? "Após o teste" : "After trial";
  String get year => portuguese ? "R\$ 119,40 por ano" : "R\$ 119.40 per year";
  String get demo => portuguese
      ? "Demonstração local. Sem cobrança ou envio de dados."
      : "Local demo. No payment or data transfer.";
  String get ofWord => portuguese ? "de" : "of";
  String get nameLabel => portuguese ? "Nome" : "Name";
  String get userLabel => portuguese ? "Nome de usuário" : "Username";
  String get requiredName =>
      portuguese ? "Digite seu nome." : "Enter your name.";
  String get invalidUsername => portuguese
      ? "Use letras e números. Separe as partes com um ponto."
      : "Use letters and numbers. Separate parts with a single period.";
  String get subscribe => portuguese ? "Escolher mensal" : "Choose monthly";
}

final class PortugueseCopy extends JourneyCopy {
  const PortugueseCopy();
  @override
  bool get portuguese => true;
}

final class EnglishCopy extends JourneyCopy {
  const EnglishCopy();
  @override
  bool get portuguese => false;
}
