part of 'coral_flow_widget.dart';

final class CoralSearchWidget extends StatefulWidget {
  const CoralSearchWidget({
    super.key,
    required this.session,
    required this.meal,
    required this.initial,
    required this.back,
    required this.close,
    required this.select,
    required this.create,
  });
  final CoralSession session;
  final Meal meal;
  final CoralFilter initial;
  final VoidCallback back, close;
  final ValueChanged<Food> select;
  final ValueChanged<bool> create;
  @override
  State<CoralSearchWidget> createState() => _CoralSearchWidgetState();
}

final class _CoralSearchWidgetState extends State<CoralSearchWidget> {
  late CoralFilter filter = widget.initial;
  final query = TextEditingController();
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = CoralColors.of(context);
    final palette = Palette.of(context);
    final term = normalizeGalleryQuery(query.text);
    final results = widget.session
        .foods(filter)
        .where(
          (food) => normalizeGalleryQuery(
            '${food.name} ${foodName(copy, food)}',
          ).contains(term),
        );
    return BaseScaffoldWidget(
      header: CoralHeaderWidget(copy.add, widget.back, close: widget.close),
      content: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: palette.fill,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  for (final (index, item) in CoralFilter.options.indexed)
                    Expanded(
                      child: TapWidget(
                        AnimatedContainer(
                          duration: motion(context),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                          constraints: const BoxConstraints(minHeight: 44),
                          decoration: BoxDecoration(
                            color: filter == item
                                ? colors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: LabelWidget(
                            item.label(copy),
                            size: 14,
                            center: true,
                            color: filter == item
                                ? CoralColors.onAction
                                : palette.ink,
                          ),
                        ),
                        () => setState(() => filter = item),
                        selected: filter == item,
                        key: ValueKey('coral/filter/$index'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('coral/query'),
              controller: query,
              onChanged: (text) => setState(() {}),
              decoration: InputDecoration(
                hintText: copy('Search food', 'Buscar alimento'),
                filled: true,
                fillColor: palette.fill,
                prefixIcon: const Center(
                  widthFactor: 1,
                  child: BaseIconWidget(BaseIconData.search, size: 21),
                ),
                suffixIcon: query.text.isEmpty
                    ? null
                    : ControlWidget(
                        BaseIconData.delete,
                        copy('Clear', 'Limpar'),
                        () => setState(query.clear),
                      ),
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.accent, width: 2),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            HealthTextWidget(
              mealName(copy, widget.meal),
              size: 22,
              heavy: true,
            ),
            const SizedBox(height: 8),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: HealthTextWidget(
                  copy('No items here', 'Nenhum item aqui'),
                  secondary: true,
                ),
              ),
            for (final item in results) ...[
              Row(
                children: [
                  Expanded(
                    child: TapWidget(
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            CoralArtWidget(item),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LabelWidget(foodName(copy, item), size: 15),
                                  HealthTextWidget(
                                    foodAmount(copy, item, item.quantity),
                                    size: 13,
                                    secondary: true,
                                  ),
                                ],
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 70),
                              child: LabelWidget(
                                copy.integer(item.nutrition.calories.round()),
                                size: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      () => widget.select(item),
                    ),
                  ),
                  ControlWidget(
                    BaseIconData.plus,
                    '${copy.add} ${foodName(copy, item)}',
                    () => widget.select(item),
                    background: colors.tint,
                    color: colors.accent,
                    diameter: 32,
                  ),
                ],
              ),
              const Divider(height: 1, indent: 42),
            ],
            TapWidget(
              Row(
                children: [
                  BaseIconWidget(
                    BaseIconData.edit,
                    color: colors.nutrients.first,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LabelWidget(copy('Create food', 'Criar alimento')),
                  ),
                  const BaseIconWidget(BaseIconData.following),
                ],
              ),
              () => widget.create(true),
            ),
          ],
        ),
      ),
      footer: CoralFooterWidget(
        copy('Enter manually', 'Registrar manualmente'),
        () => widget.create(false),
      ),
    );
  }
}

final class CoralPortionWidget extends StatefulWidget {
  const CoralPortionWidget({
    super.key,
    required this.food,
    required this.initial,
    required this.meal,
    required this.editing,
    required this.back,
    required this.close,
    required this.confirm,
    required this.bookmark,
    required this.saved,
  });
  final Food food;
  final double initial;
  final Meal meal;
  final bool editing, saved;
  final VoidCallback back, close, bookmark;
  final ValueChanged<double> confirm;
  @override
  State<CoralPortionWidget> createState() => _CoralPortionWidgetState();
}

final class _CoralPortionWidgetState extends State<CoralPortionWidget> {
  late double quantity = widget.initial;
  late bool cups = widget.food == CoralSession.yogurt && widget.initial == 170;
  bool editing = false;
  bool committed = false;
  String initialText = '';
  final input = TextEditingController();
  final focus = FocusNode();
  double get unit => cups ? 170 : 1;
  double? get entered {
    if (!editing || input.text == initialText) return quantity / unit;
    return amount(input.text);
  }

  double? get scaled {
    final value = entered;
    if (value == null || value <= 0) return null;
    return editing && input.text != initialText ? value * unit : quantity;
  }

  @override
  void dispose() {
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  void finish() {
    final value = scaled;
    if (value == null || committed) return;
    committed = true;
    focus.unfocus();
    widget.confirm(value);
  }

  void adjust(double change) {
    final value = scaled;
    if (value == null || value + change * unit <= 0) return;
    focus.unfocus();
    setState(() {
      quantity = value + change * unit;
      editing = false;
    });
  }

  Future<void> measure() async {
    final copy = Copy.of(context);
    final original = scaled;
    if (original == null) return;
    final choice = await choose(context, copy('Measure', 'Medida'), [
      option(copy('170 g cup', 'Pote de 170 g')),
      option(copy('Grams', 'Gramas')),
    ]);
    if (!mounted || choice == null) return;
    setState(() {
      quantity = original;
      cups = choice == 0;
      editing = false;
    });
  }

  String number(double value) {
    final decimal = value
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return Copy.of(context).portuguese ? decimal.replaceAll('.', ',') : decimal;
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final palette = Palette.of(context);
    final colors = CoralColors.of(context);
    final food = widget.food;
    final value = scaled;
    final result = value == null
        ? null
        : food.nutrition * (value / food.quantity);
    final calories = result == null
        ? '—'
        : '${copy.integer(result.calories.round())} kcal';
    final title = copy('Measure', 'Medida');
    final label = food.unit == "unit"
        ? copy("units", "unidades")
        : cups
        ? copy('170 g cup', 'Pote de 170 g')
        : copy.unit(food.unit);
    return BaseScaffoldWidget(
      header: CoralHeaderWidget(
        mealName(copy, widget.meal),
        widget.back,
        close: widget.close,
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!editing) CoralBannerWidget(food: food, calories: calories),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: HealthTextWidget(
                    foodName(copy, food),
                    size: 30,
                    heavy: true,
                  ),
                ),
                ControlWidget(
                  widget.saved ? BaseIconData.star : BaseIconData.bookmark,
                  widget.saved
                      ? copy('Unsave', 'Retirar dos salvos')
                      : copy.save,
                  widget.bookmark,
                  key: const ValueKey('coral/bookmark'),
                  color: widget.saved ? colors.accent : palette.sub,
                ),
              ],
            ),
            TapWidget(
              Row(
                children: [
                  BaseIconWidget(
                    BaseIconData.checklist,
                    color: colors.nutrients.first,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: LabelWidget(title)),
                  Flexible(child: LabelWidget(label, bold: false)),
                  if (food == CoralSession.yogurt)
                    const BaseIconWidget(BaseIconData.following),
                ],
              ),
              food == CoralSession.yogurt && value != null ? measure : null,
              key: const ValueKey('coral/measure'),
            ),
            const Divider(height: 24),
            Row(
              children: [
                ControlWidget(
                  BaseIconData.minus,
                  copy('Decrease', 'Diminuir'),
                  () => adjust(-1),
                  background: palette.fill,
                  diameter: 48,
                ),
                Expanded(
                  child: editing
                      ? TextField(
                          key: const ValueKey('coral/quantity'),
                          controller: input,
                          focusNode: focus,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.center,
                          onChanged: (text) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: copy.quantity,
                            errorText: value == null
                                ? copy('Invalid amount', 'Valor inválido')
                                : null,
                          ),
                        )
                      : TapWidget(
                          HealthTextWidget(
                            number(quantity / unit),
                            size: 48,
                            heavy: true,
                            center: true,
                          ),
                          () {
                            initialText = number(quantity / unit);
                            input.text = initialText;
                            input.selection = TextSelection(
                              baseOffset: 0,
                              extentOffset: input.text.length,
                            );
                            setState(() => editing = true);
                            focus.requestFocus();
                          },
                          label: copy.quantity,
                          key: const ValueKey('coral/enter'),
                        ),
                ),
                ControlWidget(
                  BaseIconData.plus,
                  copy('Increase', 'Aumentar'),
                  () => adjust(1),
                  color: colors.accent,
                  background: colors.tint,
                  diameter: 48,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: palette.fill,
                borderRadius: BorderRadius.circular(20),
              ),
              child: result == null || CoralSession.partial(food)
                  ? HealthTextWidget(
                      result == null
                          ? copy(
                              'Enter a positive amount',
                              'Informe uma quantidade positiva',
                            )
                          : copy(
                              'Macros available for the original meal only',
                              'Macros disponíveis só para a refeição original',
                            ),
                      secondary: true,
                      center: true,
                    )
                  : CoralNutrientsWidget(values: result.grams, portion: true),
            ),
            if (value != null && food == CoralSession.yogurt && value != 170)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: HealthTextWidget(
                  '${number(value)} g',
                  center: true,
                  secondary: true,
                ),
              ),
          ],
        ),
      ),
      footer: CoralFooterWidget(
        '${widget.editing ? copy.save : copy.add} $calories',
        value == null ? null : finish,
      ),
    );
  }
}

final class CoralManualWidget extends StatefulWidget {
  const CoralManualWidget({super.key, required this.reusable});
  final bool reusable;
  @override
  State<CoralManualWidget> createState() => _CoralManualWidgetState();
}

final class _CoralManualWidgetState extends State<CoralManualWidget> {
  String name = '';
  List<double?> values = const [null, null, null, null, null];
  bool done = false;

  void submit() {
    if (done) return;
    done = true;
    Navigator.pop(
      context,
      Food(
        name.trim(),
        '',
        values[0]!,
        'g',
        Nutrition(values[1]!, values[2]!, values[3]!, values[4]!),
        Illustration.bowl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final valid =
        name.trim().isNotEmpty &&
        values.every((value) => value != null) &&
        values[0]! > 0 &&
        values[1]! > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitleWidget(
          widget.reusable
              ? copy('Create food', 'Criar alimento')
              : copy('Enter manually', 'Registrar manualmente'),
        ),
        TextField(
          decoration: InputDecoration(labelText: copy('Name', 'Nome')),
          onChanged: (text) => setState(() => name = text),
        ),
        for (final (index, label) in [
          copy('Amount (g)', 'Quantidade (g)'),
          'kcal',
          for (final nutrient in copy.labels) '$nutrient (g)',
        ].indexed)
          TextField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: label),
            onChanged: (text) => setState(
              () => values = List.unmodifiable([
                for (final (position, previous) in values.indexed)
                  position == index ? amount(text) : previous,
              ]),
            ),
          ),
        const SizedBox(height: 24),
        CoralActionWidget(
          widget.reusable
              ? copy('Save and review', 'Salvar e revisar')
              : copy('Review', 'Revisar'),
          valid ? submit : null,
        ),
      ],
    );
  }
}
