import 'package:flutter/material.dart';
import 'kitchen_data.dart';

sealed class KitchenCopy {
  const KitchenCopy();
  static KitchenCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseKitchenCopy()
      : const EnglishKitchenCopy();
  bool get portuguese;
  List<String> get entries => portuguese
      ? const [
          "Boas-vindas",
          "Objetivos",
          "Frequência",
          "Importação",
          "Seleção",
          "Organização",
          "Primeiro livro",
          "Confirmação",
          "Conta",
          "Teste e renovação",
          "Escolha do teste",
          "Planos",
          "Meus livros",
          "Todas as receitas",
          "Livro aberto",
          "Publicação",
          "Prévia compartilhada",
          "Destino",
          "Origens",
          "Importar por link",
          "Busca por ingrediente",
          "Receita",
          "Porções",
          "Modo de preparo",
          "Plano semanal",
          "Seleção de itens",
          "Compras por setor",
        ]
      : const [
          "Welcome",
          "Goals",
          "Frequency",
          "Import lesson",
          "First recipe",
          "Organization",
          "First book",
          "Confirmation",
          "Account",
          "Trial and renewal",
          "Trial options",
          "Plans",
          "My books",
          "All recipes",
          "Open book",
          "Post",
          "Shared preview",
          "Destination",
          "Sources",
          "Import link",
          "Ingredient search",
          "Recipe",
          "Servings",
          "Cooking mode",
          "Weekly plan",
          "Item selection",
          "Groceries by aisle",
        ];
  String get demo => portuguese
      ? "Prévia local com receitas de exemplo. Sem conta, rede, compras ou compartilhamento externo."
      : "Local preview with sample recipes. No account, network, purchase or external sharing.";
  List<String> get dishes => portuguese
      ? const [
          "Gravata ao pesto",
          "Panquecas com frutas",
          "Frango grelhado",
          "Bowl de salmão",
          "Massa com cogumelos",
          "Salada de grão-de-bico",
          "Pizza de manjericão",
          "Torrada com ovo",
          "Arroz com legumes",
        ]
      : const [
          "Pesto farfalle",
          "Berry pancakes",
          "Grilled chicken",
          "Salmon bowl",
          "Mushroom pasta",
          "Chickpea salad",
          "Basil pizza",
          "Egg toast",
          "Vegetable rice",
        ];
  List<String> get books => portuguese
      ? const [
          "Jantares rápidos",
          "Café da manhã",
          "Sem carne",
          "Fim de semana",
          "Para testar",
          "Favoritas",
        ]
      : const [
          "Quick dinners",
          "Breakfast",
          "Meatless",
          "Weekend",
          "To try",
          "Favorites",
        ];
  String get welcome =>
      portuguese ? "Do feed para\na sua mesa" : "From your feed to your table";
  String get intro => portuguese
      ? "Salve receitas de vídeos, sites e fotos. Depois, cozinhe seguindo cada passo."
      : "Save recipes from videos, websites and photos. Then follow each step as you cook.";
  String get login =>
      portuguese ? "Já tenho uma conta" : "I already have an account";
  List<String> get questions => portuguese
      ? const [
          "O que você quer fazer\nna cozinha?",
          "Quantos dias por\nsemana você cozinha?",
          "Achou uma receita?\nGuarde aqui.",
          "Escolha sua primeira\nreceita",
          "Onde você guarda suas\nreceitas?",
          "Onde quer guardar a\nreceita?",
        ]
      : const [
          "What do you want to do in the kitchen?",
          "How often do you cook each week?",
          "Found a recipe? Save it here.",
          "Choose your first recipe",
          "Where do you keep your recipes?",
          "Where should this recipe go?",
        ];
  List<String> get hints => portuguese
      ? const [
          "Escolha quantas opções quiser.",
          "Pense em uma semana típica.",
          "No Instagram ou TikTok, toque em Compartilhar e escolha o ReciMe.",
          "Toque em um prato para salvar no seu livro.",
          "Pode marcar mais de uma opção.",
          "Você pode mudar o livro depois.",
        ]
      : const [
          "Choose as many as you want.",
          "Think of a typical week.",
          "On Instagram or TikTok, tap Share and choose ReciMe.",
          "Tap a dish to save it to your book.",
          "Select all that apply.",
          "You can change books later.",
        ];
  List<String> get goals => portuguese
      ? const [
          "Comer melhor",
          "Gastar menos",
          "Aprender a cozinhar",
          "Organizar receitas",
          "Planejar refeições",
          "Experimentar novos pratos",
        ]
      : const [
          "Eat better",
          "Spend less",
          "Learn to cook",
          "Organize recipes",
          "Plan meals",
          "Try new dishes",
        ];
  List<String> get days => portuguese
      ? const ["1 ou 2 dias", "3 ou 4 dias", "5 ou 6 dias", "Todos os dias"]
      : const ["1 or 2 days", "3 or 4 days", "5 or 6 days", "Every day"];
  String get quick => portuguese
      ? "Vamos começar com receitas rápidas para os dias de semana."
      : "Let’s start with quick weekday recipes.";
  String get video => portuguese ? "Receita em vídeo" : "Video recipe";
  String get share => portuguese ? "Compartilhar" : "Share";
  String get postMenu =>
      portuguese ? "Abra o menu da publicação." : "Open the post menu.";
  String get check => portuguese
      ? "Confira os ingredientes e salve."
      : "Review the ingredients and save.";
  String get experiment => portuguese ? "Experimentar" : "Try it";
  String get skip => portuguese ? "Pular" : "Skip";
  String get chosen => portuguese ? "Escolhida" : "Selected";
  String get save => portuguese ? "Salvar receita" : "Save recipe";
  String get find =>
      portuguese ? "Buscar outra receita" : "Find another recipe";
  List<String> get sources => portuguese
      ? const [
          "Notas e documentos",
          "Fotos e capturas de tela",
          "Caderno de receitas",
          "Redes sociais",
          "Ainda não tenho um lugar",
        ]
      : const [
          "Notes and documents",
          "Photos and screenshots",
          "Recipe notebook",
          "Social media",
          "Nowhere yet",
        ];
  String get create => portuguese ? "Criar meu livro" : "Create my book";
  String get note => portuguese
      ? "Também dá para criar um livro e compartilhar com outras pessoas."
      : "You can also create a book to share with others.";
  String alreadySaved(String name) =>
      portuguese ? '$name já está no livro' : '$name is already in this book';
  String addSuggestion(String name) =>
      portuguese ? 'Salvar $name neste livro' : 'Save $name to this book';
  String undoSuggestion(String name) =>
      portuguese ? 'Desfazer inclusão de $name' : 'Undo adding $name';
  String get saved => portuguese ? "Receita salva" : "Recipe saved";
  String get created => portuguese
      ? "Seu primeiro livro está\npronto"
      : "Your first book is ready";
  String get later => portuguese ? "Para cozinhar depois" : "Cook later";
  String get account => portuguese
      ? "Suas receitas\nsempre à mão"
      : "Your recipes always at hand";
  String get accountHint => portuguese
      ? "Crie uma conta para acessar seus livros em outros dispositivos."
      : "Create an account to access your books on other devices.";
  List<String> get providers => portuguese
      ? const [
          "Continuar com Apple",
          "Continuar com Google",
          "Continuar com Facebook",
          "Continuar com e-mail",
        ]
      : const [
          "Continue with Apple",
          "Continue with Google",
          "Continue with Facebook",
          "Continue with email",
        ];
  String get sign => portuguese
      ? "Já tem uma conta? Entrar"
      : "Already have an account? Sign in";
  String get unlimited => portuguese
      ? "Importe sem limites do\nInstagram e TikTok"
      : "Unlimited imports from Instagram and TikTok";
  String get how =>
      portuguese ? "Como funciona o teste" : "How the trial works";
  List<String> get steps => portuguese
      ? const ["Hoje", "Dia 5 · Lembrete", "Dia 7 · Fim do teste"]
      : const ["Today", "Day 5 · Reminder", "Day 7 · Trial ends"];
  List<String> get details => portuguese
      ? const [
          "Salve quantas receitas quiser, inclusive de fotos e sites.",
          "Você recebe um e-mail antes de o período grátis acabar.",
          "A assinatura anual começa se você não cancelar durante o teste.",
        ]
      : const [
          "Save unlimited recipes, including from photos and websites.",
          "You get an email before your free trial ends.",
          "Your annual subscription starts unless you cancel during the trial.",
        ];
  String get terms => portuguese
      ? "Após 7 dias grátis, renovação automática por R\$ 119,40 ao ano. Cancele antes para não pagar."
      : "After 7 free days, renews automatically at R\$ 119.40 a year. Cancel before then to avoid charges.";
  String get previewLabel =>
      portuguese ? 'Demonstração · Sem cobrança' : 'Preview · No charge';
  String get selectPeriod =>
      portuguese ? 'Escolher período de teste' : 'Choose trial period';
  String get changePeriod =>
      portuguese ? 'Alterar período de teste' : 'Change trial period';
  String get optionalReminder =>
      portuguese ? 'Lembrete opcional' : 'Optional reminder';
  String get reminderOff => portuguese ? 'Lembrete desativado' : 'Reminder off';
  String get reminderPreview => portuguese
      ? 'Preferência local. Nenhum e-mail será enviado.'
      : 'Local preference. No email will be sent.';
  String get activateAnnual => portuguese
      ? 'Mensal selecionado. Escolher um teste muda para o plano anual.'
      : 'Monthly selected. Choosing a trial switches to the annual plan.';
  String get monthlyOnly => portuguese
      ? 'O plano mensal não tem lembrete.'
      : 'The monthly plan has no reminder.';
  String get annualStart => portuguese
      ? 'O plano anual começa se você não cancelar antes.'
      : 'The annual plan starts unless you cancel first.';
  String get renewalNotice => portuguese
      ? 'Renovação automática. Cancele antes do fim.'
      : 'Automatic renewal. Cancel before the trial ends.';
  static const _paidPortuguese = r'R$ 4,90';
  static const _paidEnglish = r'R$ 4.90';
  String get initialPaidAmount => portuguese ? _paidPortuguese : _paidEnglish;
  String trialName(KitchenTrial period) =>
      period is FreeWeek ? offers.first : offers.last;
  String trialEnd(KitchenTrial period) {
    final days = period is FreeWeek ? 7 : 30;
    return portuguese
        ? 'Fim do teste em $days dias'
        : 'Trial ends in $days days';
  }

  String reviewOffer(KitchenOffer offer) {
    if (offer.monthly) {
      return portuguese ? 'Revisar plano mensal' : 'Review monthly plan';
    }
    final period = trialName(offer.trial);
    return portuguese ? 'Revisar $period' : 'Review $period';
  }

  String offerSummary(KitchenOffer offer, String monthlyPrice) {
    if (offer.monthly) {
      return portuguese
          ? '$monthlyPrice por mês, sem teste.'
          : '$monthlyPrice per month, no trial.';
    }
    return '${trialName(offer.trial)}. $renew.';
  }

  String get startTrial =>
      portuguese ? "Testar grátis por 7 dias" : "Try free for 7 days";
  String get test => portuguese
      ? "Como quer testar\no Plus?"
      : "How would you like to try Plus?";
  List<String> get offers => portuguese
      ? const ["7 dias grátis", "30 dias por $_paidPortuguese"]
      : const ["7 days free", "30 days for $_paidEnglish"];
  String get renew =>
      portuguese ? "Depois, R\$ 119,40 por ano" : "Then R\$ 119.40 a year";
  String get reminder => portuguese ? "Lembrete por e-mail" : "Email reminder";
  String get twoDays => portuguese
      ? "Dois dias antes do fim do teste"
      : "Two days before the trial ends";
  String get allPlans => portuguese ? "Ver todos os planos" : "See all plans";
  String get keep => portuguese
      ? "Guarde todas as\nreceitas que quiser"
      : "Save as many recipes as you like";
  String get weekly => portuguese
      ? "O plano grátis tem um limite de importações por semana. Com o Plus, importe à vontade."
      : "The free plan has a weekly import limit. With Plus, import as many as you like.";
  String get noTrial =>
      portuguese ? "Por mês, sem teste" : "Per month, no trial";
  String get monthly =>
      portuguese ? "Assinar plano mensal" : "Subscribe monthly";
  List<String> get tabs => portuguese
      ? const ["Livros", "Plano", "Adicionar", "Compras", "Mais"]
      : const ["Books", "Plan", "Add", "Groceries", "More"];
  String get sort => portuguese ? "Ordenar" : "Sort";
  String get search => portuguese ? "Buscar receitas" : "Search recipes";
  List<String> get filters => portuguese
      ? const ["Recentes", "Favoritas", "A fazer"]
      : const ["Recent", "Favorites", "To make"];
  String get within => portuguese ? "Buscar neste livro" : "Search this book";
  String get home => portuguese ? "Cozinha de casa" : "Home kitchen";
  String get send => portuguese ? "Compartilhar com" : "Share with";
  List<String> get apps => portuguese
      ? const ["Mensagens", "ReciMe", "Notas"]
      : const ["Messages", "ReciMe", "Notes"];
  String get open => portuguese ? "Abrir no ReciMe" : "Open in ReciMe";
  String get cancel => portuguese ? "Cancelar" : "Cancel";
  String get ingredients => portuguese ? "Ingredientes" : "Ingredients";
  String get method => portuguese ? "Modo de preparo" : "Directions";
  String get first => portuguese
      ? "1. Cozinhe a massa em água com sal até ficar al dente. Reserve um pouco da água."
      : "1. Cook the pasta in salted water until al dente. Reserve some of the cooking water.";
  String get bring => portuguese ? "Importar receita" : "Import recipe";
  String get destination =>
      portuguese ? "Adicionar aos livros" : "Add to books";
  String get add => portuguese ? "Adicionar receita" : "Add recipe";
  List<String> get options => portuguese
      ? const [
          "Colar link",
          "Fotografar uma página",
          "Escolher foto ou captura",
          "Colar texto",
          "Escrever receita",
        ]
      : const [
          "Paste link",
          "Photograph a page",
          "Choose photo or screenshot",
          "Paste text",
          "Write recipe",
        ];
  String get paste =>
      portuguese ? "Cole o link da receita" : "Paste the recipe link";
  String get publicLink => portuguese
      ? 'Apenas o formato do link é verificado. Nenhuma página será aberta.'
      : 'Only the link format is checked. No page will be opened.';
  String get exampleLabel =>
      portuguese ? 'Receita de exemplo' : 'Sample recipe';
  String get exampleContents => portuguese
      ? '6 ingredientes · 4 etapas · Só nesta sessão'
      : '6 ingredients · 4 steps · This session only';
  String get recipeDraft => portuguese ? 'Rascunho local' : 'Local draft';
  String get draftNotice => portuguese
      ? 'O texto fica só nesta sessão. Ele não gera ingredientes ou etapas de preparo e não é salvo nos livros.'
      : 'Text stays in this session. It does not generate ingredients or instructions and is not saved to your books.';
  String get separateRecipe => portuguese
      ? 'Exemplo independente do texto'
      : 'Separate example unrelated to your text';
  String get reviewExample => portuguese ? 'Revisar exemplo' : 'Review example';
  String get reviewLink => portuguese ? 'Conferir link' : 'Review link';
  String get chooseBooks => portuguese ? 'Escolher livros' : 'Choose books';
  String get acceptedLink => portuguese
      ? 'Formato válido. Nenhuma receita foi importada.'
      : 'Valid format. No recipe was imported.';
  String get separateExample => portuguese
      ? 'Você pode revisar uma receita de exemplo independente deste link. As alterações ficam apenas nesta sessão.'
      : 'You can review a sample recipe unrelated to this link. Changes only last for this session.';
  String get invalidLink => portuguese
      ? 'Confira o endereço e inclua http:// ou https://.'
      : 'Check the address and include http:// or https://.';
  String get takeBooks =>
      portuguese ? 'Leve seus livros com\nvocê' : 'Take your books with you';
  String get devices => portuguese
      ? 'Crie uma conta para acessar suas receitas em outros dispositivos.'
      : 'Create an account to access your recipes on other devices.';
  String get email => portuguese ? 'Usar e-mail' : 'Use email';
  String get enter =>
      portuguese ? 'Entrar na minha conta' : 'Sign in to my account';
  String get guest =>
      portuguese ? 'Continuar sem conta' : 'Continue without an account';
  String get edit => portuguese ? 'Editar' : 'Edit';
  String get tomato => portuguese ? "Tomate" : "Tomato";
  String get discover => portuguese ? "Descobrir" : "Discover";
  List<String> get limits => portuguese
      ? const ["Tudo", "Até 30 min", "Sem carne"]
      : const ["All", "Up to 30 min", "Meatless"];
  List<String> get sections => portuguese
      ? const ["Ingredientes", "Preparo"]
      : const ["Ingredients", "Directions"];
  String get cook => portuguese ? "Começar a cozinhar" : "Start cooking";
  String get list =>
      portuguese ? "Adicionar à lista de compras" : "Add to grocery list";
  List<String> get stepTitles => portuguese
      ? const [
          "Cozinhe a massa",
          "Prepare os tomates",
          "Misture o pesto",
          "Finalize e sirva",
        ]
      : const [
          "Cook the pasta",
          "Prepare the tomatoes",
          "Toss with pesto",
          "Finish and serve",
        ];
  List<String> get instructions => portuguese
      ? const [
          "Coloque 200 g de massa gravata em água fervente com sal. Cozinhe até ficar al dente.",
          "Corte os tomates-cereja ao meio.",
          "Misture o pesto à massa com um pouco da água do cozimento.",
          "Junte os tomates e finalize com parmesão e manjericão.",
        ]
      : const [
          "Place 200 g of farfalle in boiling salted water. Cook until al dente.",
          "Halve the cherry tomatoes.",
          "Toss the pasta with pesto and a splash of cooking water.",
          "Fold in the tomatoes and top with Parmesan and basil.",
        ];
  List<String> get tips => portuguese
      ? const [
          "Antes de escorrer, reserve meia xícara da água do cozimento.",
          "Mantenha as folhas de manjericão inteiras.",
          "Adicione a água aos poucos.",
          "Sirva em seguida.",
        ]
      : const [
          "Reserve half a cup of cooking water before draining.",
          "Keep the basil leaves whole.",
          "Add the water gradually.",
          "Serve immediately.",
        ];
  String get start => portuguese ? "Iniciar" : "Start";
  String get pause => portuguese ? "Pausar" : "Pause";
  String get next => portuguese ? "Próxima etapa" : "Next step";
  String get finish => portuguese ? "Concluir" : "Finish";
  List<String> get meals => portuguese
      ? const ["Café da manhã", "Almoço", "Jantar"]
      : const ["Breakfast", "Lunch", "Dinner"];
  String get choosePlannedRecipe =>
      portuguese ? 'Escolha uma receita' : 'Choose one recipe';
  String get generate =>
      portuguese ? "Gerar lista de compras" : "Generate grocery list";
  String get shop => portuguese ? "Lista de compras" : "Grocery list";
  String get viewList => portuguese ? 'Ver lista' : 'View list';
  String get alreadyListed => portuguese
      ? 'Os itens que já estão na lista serão mantidos.'
      : 'Items already on the list will be kept.';
  String remainingItems(int count) => portuguese
      ? (count == 1 ? 'Falta 1 item.' : 'Faltam $count itens.')
      : (count == 1 ? '1 item left.' : '$count items left.');
  String get unchecked => portuguese
      ? "Deixe desmarcado o que você já tem em casa."
      : "Leave anything you already have unchecked.";
  List<String> get grouping => portuguese
      ? const ["Por setor", "Por receita"]
      : const ["By aisle", "By recipe"];
  String get week => portuguese ? "Lista da semana" : "Weekly list";
  String aisle(GroceryAisle value) => switch (value) {
    ProduceAisle() => portuguese ? 'Hortifrúti' : 'Produce',
    PantryAisle() => portuguese ? 'Mercearia' : 'Pantry',
    DairyAisle() => portuguese ? 'Laticínios' : 'Dairy',
    MeatAndFishAisle() => portuguese ? 'Carnes e peixes' : 'Meat and fish',
    BakeryAisle() => portuguese ? 'Padaria' : 'Bakery',
    EggAisle() => portuguese ? 'Ovos' : 'Eggs',
  };
  String get groceries => portuguese ? "Compras" : "Groceries";
  String get remove => portuguese ? "Remover" : "Remove";
  String get empty =>
      portuguese ? "Nenhuma receita encontrada" : "No recipes found";
  String get toTaste => portuguese ? "A gosto" : "To taste";
  String get spoon => portuguese ? "colheres (sopa)" : "tbsp";
  String get leaves => portuguese ? "folhas" : "leaves";
  List<String> get items => portuguese
      ? const [
          "Massa gravata",
          "Tomate-cereja",
          "Pesto",
          "Parmesão",
          "Manjericão",
          "Sal",
        ]
      : const [
          "Farfalle",
          "Cherry tomatoes",
          "Pesto",
          "Parmesan",
          "Basil",
          "Salt",
        ];
  String get weekdays => portuguese ? "STQQSSD" : "MTWTFSS";
  String get minutes => portuguese ? "minutos" : "minutes";
  String servings(int n) => portuguese
      ? (n == 1 ? '1 porção' : '$n porções')
      : (n == 1 ? '1 serving' : '$n servings');
  String caption(Dish dish, {int portions = 2}) =>
      '${dish.minutes} min · ${servings(portions)}';
  String recipes(int n) => portuguese ? '$n receitas' : '$n recipes';
  String inBook(String dish, String title) =>
      portuguese ? '$dish já está em $title.' : '$dish is now in $title.';
  String saveIn(int n) => portuguese
      ? (n == 1 ? 'Salvar em 1 livro' : 'Salvar em $n livros')
      : (n == 1 ? 'Save to 1 book' : 'Save to $n books');
  String results(String query) => portuguese
      ? 'Receitas com ${query.toLowerCase()}'
      : 'Recipes with ${query.toLowerCase()}';
  String step(int n) => portuguese ? 'Etapa $n de 4' : 'Step $n of 4';
  String addItems(int n) => portuguese
      ? (n == 1 ? 'Adicionar 1 item' : 'Adicionar $n itens')
      : (n == 1 ? 'Add 1 item' : 'Add $n items');
  String get timerLabel => portuguese ? 'Temporizador' : 'Timer';
  String get originalYield =>
      portuguese ? 'Receita original para 2' : 'Originally serves 2';
  String get increaseServings =>
      portuguese ? 'Aumentar porções' : 'Increase servings';
  String get decreaseServings =>
      portuguese ? 'Diminuir porções' : 'Decrease servings';
  String adjustment(int n) => portuguese
      ? 'Quantidades ajustadas de 2 para ${servings(n)}.'
      : 'Amounts adjusted from 2 to ${servings(n)}.';
  String missing(int count, Dish dish, String title) {
    if (count == 0) {
      return portuguese
          ? 'Lista de compras concluída.'
          : 'Shopping list complete.';
    }
    if (!portuguese) {
      return "${count == 1 ? '1 item' : '$count items'} left for ${title.toLowerCase()}.";
    }
    final prefix = count == 1 ? 'Falta 1 item' : 'Faltam $count itens';
    if (dish is ImportedSample || title != dishes[dish.index]) {
      return '$prefix para preparar $title.';
    }
    final article = switch (dish) {
      Pancakes() => 'as',
      Chicken() || Salmon() || Rice() => 'o',
      _ => 'a',
    };
    return '$prefix para $article ${title.toLowerCase()}.';
  }

  String get previousWeek => portuguese ? 'Semana anterior' : 'Previous week';
  String get nextWeek => portuguese ? 'Próxima semana' : 'Next week';

  String range(DateTime first, DateTime last) {
    final months = portuguese
        ? const [
            'janeiro',
            'fevereiro',
            'março',
            'abril',
            'maio',
            'junho',
            'julho',
            'agosto',
            'setembro',
            'outubro',
            'novembro',
            'dezembro',
          ]
        : const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];
    final start = months[first.month - 1], end = months[last.month - 1];
    if (first.year != last.year) {
      return portuguese
          ? '${first.day} de $start de ${first.year} a ${last.day} de $end de ${last.year}'
          : '$start ${first.day}, ${first.year} – $end ${last.day}, ${last.year}';
    }
    if (first.month != last.month) {
      return portuguese
          ? '${first.day} de $start a ${last.day} de $end'
          : '$start ${first.day} – $end ${last.day}';
    }
    return portuguese
        ? '${first.day} a ${last.day} de $start'
        : '$start ${first.day}–${last.day}';
  }

  List<String> ingredientsFor(Dish dish) => switch (dish) {
    Pasta() => items,
    Pancakes() =>
      portuguese
          ? ['Farinha', 'Morango', 'Mel', 'Leite', 'Mirtilo', 'Sal']
          : ['Flour', 'Strawberry', 'Honey', 'Milk', 'Blueberry', 'Salt'],
    Chicken() =>
      portuguese
          ? ['Frango', 'Limão', 'Azeite', 'Alho', 'Salsa', 'Sal']
          : ['Chicken', 'Lemon', 'Olive oil', 'Garlic', 'Parsley', 'Salt'],
    Salmon() =>
      portuguese
          ? ['Salmão', 'Tomate', 'Azeite', 'Arroz', 'Coentro', 'Sal']
          : ['Salmon', 'Tomato', 'Olive oil', 'Rice', 'Cilantro', 'Salt'],
    Mushrooms() =>
      portuguese
          ? ['Massa', 'Cogumelos', 'Azeite', 'Queijo', 'Salsa', 'Sal']
          : ['Pasta', 'Mushrooms', 'Olive oil', 'Cheese', 'Parsley', 'Salt'],
    Salad() =>
      portuguese
          ? ['Grão-de-bico', 'Tomate', 'Azeite', 'Pepino', 'Hortelã', 'Sal']
          : ['Chickpeas', 'Tomato', 'Olive oil', 'Cucumber', 'Mint', 'Salt'],
    Pizza() =>
      portuguese
          ? ['Massa de pizza', 'Molho', 'Azeite', 'Queijo', 'Manjericão', 'Sal']
          : ['Pizza dough', 'Sauce', 'Olive oil', 'Cheese', 'Basil', 'Salt'],
    Toast() =>
      portuguese
          ? ['Pão', 'Ovos', 'Azeite', 'Queijo', 'Salsa', 'Sal']
          : ['Bread', 'Eggs', 'Olive oil', 'Cheese', 'Parsley', 'Salt'],
    Rice() =>
      portuguese
          ? ['Arroz', 'Tomate', 'Azeite', 'Cenoura', 'Coentro', 'Sal']
          : ['Rice', 'Tomato', 'Olive oil', 'Carrot', 'Cilantro', 'Salt'],
  };
  String get unknownAmount =>
      portuguese ? 'Quantidade não informada' : 'Quantity not provided';

  String amount(IngredientMeasure? measure, int portions) => switch (measure) {
    null => unknownAmount,
    ToTaste() => toTaste,
    ScaledMeasure() => _scaledAmount(measure, portions),
  };

  String _scaledAmount(ScaledMeasure measure, int portions) {
    final value = measure.forServings(portions);
    final digits = value == value.round()
        ? value.round().toString()
        : value.toStringAsFixed(1).replaceAll('.', portuguese ? ',' : '.');
    final unit = switch (measure) {
      IngredientGrams() => 'g',
      IngredientTablespoons() => spoon,
      IngredientLeaves() => leaves,
    };
    return '$digits $unit';
  }

  List<String> titles(Dish dish) => dish is Pasta
      ? stepTitles
      : portuguese
      ? [
          'Separe os ingredientes',
          'Prepare a base',
          'Combine os sabores',
          'Finalize e sirva',
        ]
      : [
          'Gather ingredients',
          'Prepare the base',
          'Combine flavors',
          'Finish and serve',
        ];
  List<String> directions(Dish dish, int portions) {
    if (dish is Pasta) {
      return [
        instructions.first.replaceFirst(
          '200 g',
          amount(dish.measureAt(0), portions),
        ),
        ...instructions.skip(1),
      ];
    }
    final names = ingredientsFor(dish);
    return portuguese
        ? [
            'Separe ${names[0].toLowerCase()}.',
            'Prepare ${names[1].toLowerCase()} e ${names[3].toLowerCase()}.',
            'Combine os ingredientes com ${names[2].toLowerCase()}.',
            'Finalize com ${names[4].toLowerCase()} e sirva.',
          ]
        : [
            'Gather the ${names[0].toLowerCase()}.',
            'Prepare the ${names[1].toLowerCase()} and ${names[3].toLowerCase()}.',
            'Combine the ingredients with ${names[2].toLowerCase()}.',
            'Finish with ${names[4].toLowerCase()} and serve.',
          ];
  }
}

final class PortugueseKitchenCopy extends KitchenCopy {
  const PortugueseKitchenCopy();
  @override
  bool get portuguese => true;
}

final class EnglishKitchenCopy extends KitchenCopy {
  const EnglishKitchenCopy();
  @override
  bool get portuguese => false;
}
