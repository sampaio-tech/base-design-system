part of 'health_flow_widget.dart';

final class HealthManualWidget extends StatefulWidget {
  const HealthManualWidget({
    super.key,
    required this.day,
    required this.date,
    required this.meal,
    required this.product,
    required this.modifying,
    required this.vivid,
    required this.onBack,
    required this.onCancel,
    required this.onReview,
    this.description,
  });
  final String? description;
  final DateTime day;
  final String date;
  final Meal meal;
  final HealthProduct? product;
  final bool vivid, modifying;
  final VoidCallback onBack, onCancel;
  final ValueChanged<Entry> onReview;
  @override
  State<HealthManualWidget> createState() => _HealthManualWidgetState();
}

final class _HealthManualWidgetState extends State<HealthManualWidget> {
  late Meal meal = widget.meal;
  late final source = widget.product;
  late final snapshot = source?.food;
  late final bool custom =
      widget.modifying || snapshot == null || source == HealthProduct.manual;
  final name = TextEditingController();
  final portion = TextEditingController();
  final calories = TextEditingController();
  final nutrients = List.generate(3, (_) => TextEditingController());
  bool initialized = false;
  bool touched = false;
  HealthCopy get copy => HealthCopy.of(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final original = source;
    if (original == null) {
      name.text = widget.description ?? '';
      return;
    }
    name.text = copy.name(original.name);
    portion.text = copy.decimal(original.quantity);
    calories.text = copy.decimal(original.calories);
    if (snapshot != null) {
      for (final (index, grams) in snapshot!.nutrition.grams.indexed) {
        nutrients[index].text = copy.decimal(grams);
      }
    }
  }

  @override
  void dispose() {
    for (final field in [name, portion, calories, ...nutrients]) {
      field.dispose();
    }
    super.dispose();
  }

  Entry? get draft {
    final amount = portionNumber(portion.text);
    if (amount == null || name.text.trim().isEmpty) return null;
    if (!custom) return Entry(widget.day, meal, snapshot!, amount);
    final energy = portionNumber(calories.text);
    final values = nutrients
        .map((field) => portionNumber(field.text, allowZero: true))
        .toList();
    if (energy == null || values.contains(null)) return null;
    final original = source;
    final item = Food(
      original != null && name.text.trim() == copy.name(original.name)
          ? original.name
          : name.text.trim(),
      '',
      amount,
      original?.unit ?? 'g',
      Nutrition(energy, values[0]!, values[1]!, values[2]!),
      snapshot?.icon ?? Illustration.bowl,
    );
    return Entry(widget.day, meal, item, amount);
  }

  void update(String value) {
    setState(() => touched = true);
    if (custom) return;
    final total = draft?.value;
    calories.text = total == null ? '' : copy.decimal(total.calories);
    for (final (index, field) in nutrients.indexed) {
      field.text = total == null ? '' : copy.decimal(total.grams[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final current = draft;
    final labels = [
      copy('Carbohydrates', 'Carboidratos'),
      copy('Protein', 'Proteínas'),
      copy('Fat', 'Gorduras'),
    ];
    final quantity = RegistrationFieldWidget(
      controller: portion,
      label: copy('Portion', 'Porção'),
      unit: copy.unit(source?.unit ?? 'g', portionNumber(portion.text) ?? 1),
      identifier: 'portion',
      onChanged: update,
    );
    final energy = RegistrationFieldWidget(
      controller: calories,
      label: copy('Calories', 'Calorias'),
      unit: 'kcal',
      identifier: 'energy',
      readOnly: !custom,
      onChanged: update,
    );
    return BaseScaffoldWidget(
      header: RegistrationHeaderWidget(
        title: copy('Manual entry', 'Registro manual'),
        onBack: widget.onBack,
        trailing: IconButton(
          key: const ValueKey('health/discard'),
          tooltip: copy.cancel,
          onPressed: widget.onCancel,
          icon: const BaseIconWidget(BaseIconData.delete),
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.vivid) ...[
                  BaseIconWidget(
                    BaseIconData.checklist,
                    color: palette.nutrients.first,
                    size: 27,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: HealthTextWidget(
                    copy('Add food', 'Adicionar alimento'),
                    size: 30,
                    heavy: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            HealthTextWidget(
              '${widget.date} · ${copy("Sample values per portion", "Valores de exemplo por porção")}',
              secondary: true,
              size: 14,
            ),
            const SizedBox(height: 20),
            HealthTextWidget(copy('Meal', 'Refeição'), size: 15),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 3,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Meal>(
                    key: const ValueKey('health/meal-choice'),
                    isExpanded: true,
                    value: meal,
                    icon: const BaseIconWidget(BaseIconData.chevronDown),
                    itemHeight: null,
                    items: [
                      for (final option in HealthSession.meals)
                        DropdownMenuItem(
                          value: option,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: HealthTextWidget(
                                copy(option.english, option.portuguese),
                              ),
                            ),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => meal = value);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            RegistrationFieldWidget(
              controller: name,
              label: copy('Name', 'Nome'),
              identifier: 'name',
              readOnly: !custom,
              onChanged: update,
            ),
            const SizedBox(height: 18),
            if (stacked(context)) ...[
              quantity,
              const SizedBox(height: 12),
              energy,
            ] else
              Row(
                children: [
                  Expanded(child: quantity),
                  const SizedBox(width: 12),
                  Expanded(child: energy),
                ],
              ),
            const SizedBox(height: 26),
            Row(
              children: [
                if (widget.vivid) ...[
                  const BaseIllustrationWidget(
                    BaseIllustrationData.macroChart,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: HealthTextWidget(
                    copy('Macronutrients', 'Macronutrientes'),
                    size: 22,
                    heavy: true,
                  ),
                ),
              ],
            ),
            for (final (index, field) in nutrients.indexed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    NutrientMarkerWidget(index: index, vivid: widget.vivid),
                    const SizedBox(width: 10),
                    Expanded(child: HealthTextWidget(labels[index], size: 15)),
                    SizedBox(
                      width: 110,
                      child: RegistrationFieldWidget(
                        controller: field,
                        label: labels[index],
                        inline: true,
                        unit: 'g',
                        identifier: 'nutrient/$index',
                        readOnly: !custom,
                        onChanged: update,
                      ),
                    ),
                  ],
                ),
              ),
            if (touched && current == null)
              Semantics(
                liveRegion: true,
                child: HealthTextWidget(
                  copy(
                    'Enter a name, positive portion and calories, and non-negative nutrients.',
                    'Preencha o nome, a porção e as calorias positivas e os nutrientes sem valores negativos.',
                  ),
                  size: 14,
                  color: palette.action,
                ),
              ),
          ],
        ),
      ),
      footer: RegistrationFooterWidget(
        label: copy('Review food', 'Revisar alimento'),
        onPressed: current == null
            ? null
            : () {
                FocusScope.of(context).unfocus();
                widget.onReview(current);
              },
      ),
    );
  }
}

final class RegistrationFieldWidget extends StatelessWidget {
  const RegistrationFieldWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.identifier,
    required this.onChanged,
    this.unit,
    this.readOnly = false,
    this.inline = false,
  });
  final TextEditingController controller;
  final String label, identifier;
  final String? unit;
  final bool readOnly, inline;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!inline) ...[
          HealthTextWidget(label, size: 15),
          const SizedBox(height: 8),
        ],
        Semantics(
          label: label,
          child: TextField(
            key: ValueKey('health/$identifier'),
            controller: controller,
            readOnly: readOnly,
            textAlign: inline ? TextAlign.end : TextAlign.start,
            keyboardType: unit == null
                ? TextInputType.text
                : const TextInputType.numberWithOptions(decimal: true),
            onChanged: onChanged,
            style: TextStyle(
              color: palette.ink,
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: palette.surface,
              suffixText: unit,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(13),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: palette.action, width: 2),
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final class NutrientMarkerWidget extends StatelessWidget {
  const NutrientMarkerWidget({
    super.key,
    required this.index,
    required this.vivid,
  });
  final int index;
  final bool vivid;
  @override
  Widget build(BuildContext context) {
    final color = HealthPalette.of(context).nutrients[index];
    return vivid
        ? BaseIconWidget(
            const [
              BaseIconData.nutrition,
              BaseIconData.target,
              BaseIconData.flame,
            ][index],
            size: 19,
            color: color,
          )
        : Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          );
  }
}
