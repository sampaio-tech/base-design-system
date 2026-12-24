part of 'health_flow_widget.dart';

final class HealthReviewWidget extends StatelessWidget {
  const HealthReviewWidget({
    super.key,
    required this.entry,
    required this.date,
    required this.vivid,
    required this.starred,
    required this.current,
    required this.onEdit,
    required this.onStar,
    required this.onSave,
    this.photograph,
  });
  final Entry entry;
  final String date;
  final bool vivid, starred;
  final Nutrition current;
  final VoidCallback onEdit, onStar, onSave;
  final ImageProvider<Object>? photograph;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final total = entry.value;
    final pancakes = entry.food == HealthProduct.pancakes.food;
    final ratio = entry.amount / entry.food.quantity;
    final amount =
        '${copy.decimal(entry.amount)} ${copy.unit(entry.food.unit, entry.amount)}';
    final labels = [
      copy('Carbohydrates', 'Carboidratos'),
      copy('Protein', 'Proteínas'),
      copy('Fat', 'Gorduras'),
    ];
    final details = Column(
      children: [
        for (final (index, label) in labels.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                NutrientMarkerWidget(index: index, vivid: vivid),
                const SizedBox(width: 5),
                Expanded(
                  child: HealthTextWidget(
                    label,
                    size: 13,
                    secondary: true,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(width: 3),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: stacked(context) ? 126 : 76,
                  ),
                  child: HealthTextWidget(
                    '${copy.decimal(total.grams[index])} g',
                    size: 14,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return BaseScaffoldWidget(
      header: RegistrationHeaderWidget(
        title: '$date · ${copy(entry.meal.english, entry.meal.portuguese)}',
        onBack: onEdit,
        trailing: Semantics(
          toggled: starred,
          child: IconButton(
            key: const ValueKey('health/star'),
            tooltip: starred
                ? copy(
                    'Remove from favorites on save',
                    'Remover dos favoritos ao salvar',
                  )
                : copy('Add to favorites on save', 'Favoritar ao salvar'),
            onPressed: onStar,
            icon: BaseIconWidget(
              BaseIconData.star,
              color: starred ? palette.action : palette.ink,
            ),
          ),
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pancakes) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: SizedBox(
                  height: 201,
                  child: photograph == null
                      ? const HealthPhotoFallbackWidget()
                      : Image(
                          image: photograph!,
                          fit: BoxFit.cover,
                          semanticLabel: copy.food(entry.food),
                          errorBuilder: (context, error, trace) =>
                              const HealthPhotoFallbackWidget(),
                        ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            HealthTextWidget(copy.food(entry.food), size: 25, heavy: true),
            Row(
              children: [
                Expanded(
                  child: HealthTextWidget(
                    pancakes
                        ? '${copy.decimal(ratio)} ${ratio == 1 ? copy("serving", "porção") : copy("servings", "porções")} · $amount'
                        : amount,
                    secondary: true,
                  ),
                ),
                BasePressButtonWidget(
                  onPressed: onEdit,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.surface,
                    foregroundColor: palette.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BaseIconWidget(BaseIconData.edit, size: 19),
                      const SizedBox(width: 8),
                      HealthTextWidget(copy('Edit', 'Editar'), size: 15),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: stacked(context)
                  ? Column(
                      children: [
                        HealthRingWidget(total: total),
                        details,
                      ],
                    )
                  : Row(
                      children: [
                        HealthRingWidget(total: total),
                        const SizedBox(width: 8),
                        Expanded(child: details),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            if (pancakes)
              for (final (name, title, grams, energy) in [
                (
                  'Pancakes with berries',
                  copy('Pancakes', 'Panquecas'),
                  140,
                  340,
                ),
                ('Berries', copy('Berries', 'Frutas vermelhas'), 40, 20),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 62,
                  leading: RegistrationSpotWidget(name: name, vivid: vivid),
                  title: HealthTextWidget(title),
                  subtitle: HealthTextWidget(
                    stacked(context)
                        ? '${copy.decimal(ratio * grams)} g · ${copy.energy(energy * ratio)}'
                        : '${copy.decimal(ratio * grams)} g',
                    secondary: true,
                    size: 14,
                  ),
                  trailing: stacked(context)
                      ? null
                      : HealthTextWidget(copy.energy(energy * ratio), size: 14),
                )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: HealthTextWidget(
                  copy(entry.meal.english, entry.meal.portuguese),
                ),
                subtitle: HealthTextWidget(
                  '$amount · ${copy.decimal(total.calories)} kcal',
                  secondary: true,
                ),
                leading: RegistrationSpotWidget(
                  name: entry.food.name,
                  vivid: vivid,
                ),
              ),
          ],
        ),
      ),
      footer: RegistrationFooterWidget(
        key: const ValueKey('health/confirm'),
        note:
            '${copy("Demo · Daily total after saving", "Exemplo · Ao salvar, o dia passa a")} ${copy.energy(current.calories + total.calories)}',
        label: copy('Save meal', 'Salvar refeição'),
        onPressed: onSave,
      ),
    );
  }
}

final class HealthPhotoFallbackWidget extends StatelessWidget {
  const HealthPhotoFallbackWidget({super.key});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: HealthPalette.of(context).surface,
    child: Center(
      child: HealthTextWidget(
        HealthCopy.of(context)('No photo provided', 'Foto não disponível'),
        secondary: true,
        center: true,
      ),
    ),
  );
}
