part of 'macros_flow_widget.dart';

typedef RegisterFood = void Function(Food, double, bool);

final class SearchWidget extends StatefulWidget {
  const SearchWidget({
    super.key,
    required this.initialQuery,
    required this.showOptions,
    required this.saved,
    required this.onBack,
    required this.onChoose,
    required this.onAdd,
  });
  final String initialQuery;
  final bool showOptions;
  final List<Food> saved;
  final VoidCallback onBack;
  final ValueChanged<Food> onChoose;
  final RegisterFood onAdd;
  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

final class _SearchWidgetState extends State<SearchWidget> {
  late final query = TextEditingController(text: widget.initialQuery);
  Shelf shelf = const Library();
  @override
  void initState() {
    super.initState();
    if (widget.showOptions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) options();
      });
    }
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  Future<void> options() async {
    final copy = Copy.of(context);
    final choices = [
      option(
        copy('Create food', 'Criar um alimento'),
        spot: Illustration.apple,
      ),
      option(
        copy('Create recipe', 'Criar uma receita'),
        spot: Illustration.bowl,
      ),
      option(copy('Quick add', 'Adição rápida'), spot: Illustration.bolt),
    ];
    final index = await choose(context, copy.add, choices);
    if (!mounted || index == null) return;
    final result = await editValues(
      context,
      choices[index].title,
      ['kcal', for (final name in copy.labels) '$name (g)'],
      [0, 0, 0, 0],
      name: index == 2 ? choices[index].title : '',
      food: true,
      fractions: true,
    );
    if (!mounted || result == null) return;
    final values = result.values;
    final food = Food(
      result.name,
      copy('Per serving', 'Por porção'),
      1,
      copy.servings,
      Nutrition(values[0], values[1], values[2], values[3]),
      choices[index].spot!,
      shelf: index == 1 ? const Recipes() : const MyFoods(),
    );
    if (index == 2) {
      widget.onAdd(food, 1, false);
    } else {
      widget.onChoose(food);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final term = normalizeGalleryQuery(query.text);
    final foods = [
      for (final food in [...copy.library, ...widget.saved])
        if (food.shelf == shelf &&
            (term.isEmpty
                ? shelf is! Library
                : normalizeGalleryQuery(
                        '${food.name} ${food.category}',
                      ).contains(term) ||
                      food.icon == Illustration.coffee &&
                          term == normalizeGalleryQuery(copy.coffee)))
          food,
    ];
    final search = Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      child: TextField(
        controller: query,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        style: type(16, colors.ink, false),
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: colors.fill,
          hintText: copy('Find food', 'Buscar alimento'),
          prefixIcon: const Center(
            widthFactor: 1,
            heightFactor: 1,
            child: BaseIconWidget(BaseIconData.search, size: 28),
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (term.isNotEmpty)
                ControlWidget(
                  BaseIconData.delete,
                  MaterialLocalizations.of(context).clearButtonTooltip,
                  () {
                    query.clear();
                    setState(() {});
                  },
                  size: 20,
                  diameter: 21,
                  color: colors.fill,
                  background: colors.sub,
                ),
              ControlWidget(
                BaseIconData.barcode,
                copy('Barcode', 'Código de barras'),
                () => message(
                  context,
                  copy('Barcode', 'Código de barras'),
                  copy(
                    'Scanning is unavailable in this demo. Search by name.',
                    'Leitura indisponível nesta demonstração. Busque pelo nome.',
                  ),
                ),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
    final tabs = Row(
      children: [
        for (final item in Shelf.all)
          Expanded(
            flex: item is Library ? 5 : 7,
            child: TapWidget(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    child: LabelWidget(
                      copy(item.english, item.portuguese),
                      center: true,
                      size: 14,
                      color: shelf == item ? colors.ink : colors.sub,
                    ),
                  ),
                  AnimatedContainer(
                    duration: motion(context),
                    height: 3,
                    width: 84,
                    color: shelf == item ? colors.ink : Colors.transparent,
                  ),
                ],
              ),
              () => setState(() {
                shelf = item;
                query.clear();
              }),
              selected: item == shelf,
            ),
          ),
      ],
    );
    final compact =
        narrow(context) ||
        MediaQuery.viewInsetsOf(context).bottom > 0 ||
        MediaQuery.sizeOf(context).height < 740;
    return BaseScaffoldWidget(
      header: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 7, end: 18),
            child: Row(
              children: [
                ControlWidget(
                  BaseIconData.back,
                  MaterialLocalizations.of(context).backButtonTooltip,
                  widget.onBack,
                  size: 35,
                ),
                const SizedBox(width: 11),
                Expanded(child: LabelWidget(copy.search, size: 26)),
                AddWidget(
                  copy.add,
                  options,
                  key: const ValueKey('food-options'),
                ),
              ],
            ),
          ),
          if (!compact) ...[search, tabs, const RuleWidget()],
        ],
      ),
      content: Column(
        children: [
          if (compact) ...[search, tabs, const RuleWidget()],
          if (foods.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 65, 20, 30),
              child: Column(
                children: [
                  LabelWidget(
                    term.isNotEmpty
                        ? copy('No results', 'Nenhum resultado')
                        : shelf is Library
                        ? copy('Find a food', 'Encontre um alimento')
                        : copy('Nothing saved yet', 'Nenhum item salvo'),
                    size: 22,
                    center: true,
                  ),
                  const SizedBox(height: 8),
                  LabelWidget(
                    shelf is Library
                        ? copy(
                            'Type a name or scan a barcode.',
                            'Digite o nome ou leia o código de barras.',
                          )
                        : copy(
                            'Use + to create your first item.',
                            'Use + para criar o primeiro item.',
                          ),
                    bold: false,
                    size: 15,
                    color: colors.sub,
                    center: true,
                  ),
                ],
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: LabelWidget(copy('Results', 'Resultados'), size: 21),
                  ),
                  LabelWidget(
                    foods.length == 1
                        ? copy('1 food', '1 alimento')
                        : copy(
                            '${foods.length} foods',
                            '${foods.length} alimentos',
                          ),
                    size: 14,
                    bold: false,
                    color: colors.sub,
                  ),
                ],
              ),
            ),
            for (final food in foods) ...[
              ResultWidget(food, () => widget.onChoose(food)),
              if (food != foods.last) const RuleWidget(start: 73, end: 20),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
              child: Wrap(
                spacing: 26,
                children: [
                  for (final (index, label) in copy.labels.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DotWidget(index),
                        const SizedBox(width: 8),
                        LabelWidget(label, size: 13, color: colors.sub),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class ResultWidget extends StatelessWidget {
  const ResultWidget(this.food, this.onSelect, {super.key});
  final Food food;
  final VoidCallback onSelect;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(19, 9, 20, 13),
      child: TapWidget(
        Row(
          children: [
            SpotWidget(food.icon, size: 41),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: LabelWidget(food.name)),
                      LabelWidget(
                        '${food.nutrition.calories.round()} kcal',
                        size: 15,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LabelWidget(
                    '${food.category} · ${copy.number(food.quantity)} ${food.unit}',
                    size: 14,
                    bold: false,
                    color: colors.sub,
                  ),
                  const SizedBox(height: 6),
                  GramsWidget(food.nutrition),
                ],
              ),
            ),
            const SizedBox(width: 20),
            CircleAvatar(
              radius: 19,
              backgroundColor: colors.blush,
              child: BaseIconWidget(
                BaseIconData.plus,
                size: 29,
                color: colors.coral,
              ),
            ),
          ],
        ),
        onSelect,
        label: copy.addFood,
      ),
    );
  }
}

final class PortionWidget extends StatefulWidget {
  const PortionWidget({
    super.key,
    required this.food,
    required this.onBack,
    required this.onAdd,
  });
  final Food food;
  final VoidCallback onBack;
  final RegisterFood onAdd;
  @override
  State<PortionWidget> createState() => _PortionWidgetState();
}

final class _PortionWidgetState extends State<PortionWidget> {
  late Food food = widget.food;
  late final controller =
      TextEditingController(text: food.quantity.toStringAsFixed(0))
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: food.quantity.toStringAsFixed(0).length,
        );
  final focus = FocusNode();
  bool serving = false, submitting = false;
  double? convertedAmount;
  double? get quantity {
    if (convertedAmount != null) return convertedAmount;
    final number = amount(controller.text);
    return number == null || number <= 0
        ? null
        : number * (serving ? food.quantity : 1);
  }

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  void submit() {
    final value = quantity;
    if (value == null || submitting) return;
    submitting = true;
    focus.unfocus();
    widget.onAdd(food, value, food.shelf is! Library);
  }

  Future<void> edit() async {
    final copy = Copy.of(context);
    final result = await editValues(
      context,
      copy.edit,
      ['kcal', for (final name in copy.labels) '$name (g)'],
      [food.nutrition.calories, ...food.nutrition.grams],
      fractions: true,
      food: true,
      name: food.name,
    );
    if (!mounted || result == null) return;
    final values = result.values;
    setState(
      () => food = Food(
        result.name,
        food.category,
        food.quantity,
        food.unit,
        Nutrition(values[0], values[1], values[2], values[3]),
        food.icon,
        shelf: food.shelf,
      ),
    );
  }

  Future<void> units() async {
    final copy = Copy.of(context);
    final current = quantity;
    final result = await choose(context, copy.quantity, [
      option(copy.unit(food.unit), spot: Illustration.scale),
      option(copy.servings, spot: food.icon),
    ]);
    if (!mounted || result == null) return;
    setState(() {
      convertedAmount = current;
      serving = result == 1;
      if (current != null) {
        final number = serving ? current / food.quantity : current;
        controller.text = number
            .toStringAsFixed(2)
            .replaceFirst(RegExp(r'\.?0+$'), '')
            .replaceAll('.', copy('.', ','));
      }
    });
    focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final value = food.nutrition * ((quantity ?? 0) / food.quantity);
    final items = [...value.grams, value.calories];
    final labels = [...copy.labels, copy.calories];
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            ControlWidget(
              BaseIconData.back,
              MaterialLocalizations.of(context).backButtonTooltip,
              widget.onBack,
              size: 35,
            ),
            Expanded(child: LabelWidget(copy.addFood, size: 18, center: true)),
            ControlWidget(BaseIconData.overflow, copy.more, edit),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
        child: Row(
          children: [
            Expanded(
              flex: 23,
              child: ActionWidget(
                copy.add,
                quantity == null ? null : submit,
                key: const ValueKey('commit-entry'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 12,
              child: ActionWidget(copy.edit, edit, secondary: true),
            ),
          ],
        ),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Row(
              children: [
                SpotWidget(food.icon, size: narrow(context) ? 48 : 70),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelWidget(food.name, size: 23),
                      const SizedBox(height: 9),
                      LabelWidget(
                        food.category,
                        size: 16,
                        bold: false,
                        color: colors.sub,
                      ),
                    ],
                  ),
                ),
                RingWidget(
                  value.energy,
                  narrow(context) ? 62 : 84,
                  narrow(context) ? 10 : 14,
                ),
              ],
            ),
          ),
          const RuleWidget(start: 20, end: 20),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 23, horizontal: 8),
            child: Wrap(
              runSpacing: 12,
              children: [
                for (final (index, item) in items.indexed)
                  FractionallySizedBox(
                    widthFactor: narrow(context) ? 0.5 : 0.25,
                    child: Column(
                      children: [
                        Container(
                          width: 34,
                          height: 5,
                          decoration: BoxDecoration(
                            color: index == 3
                                ? colors.ink
                                : colors.macros[index],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 14),
                        LabelWidget(
                          index == 3
                              ? '${item.round()} kcal'
                              : '${copy.number(item)} g',
                          size: 18,
                        ),
                        const SizedBox(height: 5),
                        LabelWidget(
                          labels[index],
                          size: 13,
                          bold: false,
                          color: colors.sub,
                          center: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const RuleWidget(thick: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelWidget(copy.quantity, size: 18),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 44,
                      child: TextSelectionTheme(
                        data: TextSelectionThemeData(
                          selectionColor: colors.dark
                              ? const Color(0xff315581)
                              : const Color(0xffb9d9ff),
                        ),
                        child: TextField(
                          key: const ValueKey('portion-amount'),
                          autofocus: true,
                          focusNode: focus,
                          controller: controller,
                          style: type(21, colors.ink, true),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {
                            convertedAmount = null;
                          }),
                          onSubmitted: (_) => focus.unfocus(),
                          scrollPadding: const EdgeInsets.only(bottom: 105),
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colors.ink,
                                width: 2,
                              ),
                            ),
                            errorText: quantity == null
                                ? copy('Invalid', 'Inválido')
                                : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 56,
                      child: TapWidget(
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: LabelWidget(
                                  serving
                                      ? copy.servings
                                      : copy.unit(food.unit),
                                  size: 17,
                                ),
                              ),
                              if (food.unit == 'g' || food.unit == 'ml')
                                const BaseIconWidget(
                                  BaseIconData.chevronDown,
                                  size: 28,
                                ),
                            ],
                          ),
                        ),
                        food.unit == 'g' || food.unit == 'ml' ? units : null,
                        fill: colors.fill,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
