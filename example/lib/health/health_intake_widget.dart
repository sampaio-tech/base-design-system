part of 'health_flow_widget.dart';

final class HealthIntakeWidget extends StatelessWidget {
  const HealthIntakeWidget({
    super.key,
    required this.vivid,
    required this.session,
    required this.date,
    required this.onDay,
    required this.onBack,
    required this.onAdd,
    required this.onMeal,
    required this.onReport,
  });
  final HealthSession session;
  final bool vivid;
  final String date;
  final VoidCallback onDay, onBack, onAdd;
  final ValueChanged<Meal> onMeal;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final total = session.total;
    final remaining = HealthSession.goal - total.calories;
    final values = [
      (copy('Consumed', 'Consumido'), total.calories),
      (
        remaining < 0
            ? copy('Over', 'Excedente')
            : copy('Remaining', 'Restante'),
        remaining.abs(),
      ),
      (copy('Demo goal', 'Meta demo'), HealthSession.goal),
    ];
    final nutrients = Column(
      children: [
        for (final (index, label) in [
          copy('Carbohydrates', 'Carboidratos'),
          copy('Protein', 'Proteínas'),
          copy('Fat', 'Gorduras'),
        ].indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                if (vivid)
                  BaseIconWidget(
                    const [
                      BaseIconData.nutrition,
                      BaseIconData.target,
                      BaseIconData.flame,
                    ][index],
                    size: 18,
                    color: palette.nutrients[index],
                  )
                else
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: palette.nutrients[index],
                  ),
                const SizedBox(width: 6),
                Expanded(
                  child: HealthTextWidget(
                    label,
                    size: 13,
                    secondary: true,
                    color: palette.ink,
                  ),
                ),
                HealthTextWidget(
                  '${copy.decimal(total.grams[index])} g',
                  size: 15,
                ),
              ],
            ),
          ),
      ],
    );
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('health/back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
              icon: const BaseIconWidget(BaseIconData.back),
            ),
            Expanded(
              child: TextButton(
                onPressed: onDay,
                child: HealthTextWidget(date, size: 17, center: true),
              ),
            ),
            IconButton(
              key: const ValueKey('health/report'),
              tooltip: copy.report,
              onPressed: onReport,
              icon: const BaseIconWidget(BaseIconData.chart),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HealthTextWidget(
              copy('Nutrition', 'Alimentação'),
              size: 32,
              heavy: true,
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: stacked(context)
                  ? Column(
                      children: [
                        HealthRingWidget(total: total),
                        nutrients,
                      ],
                    )
                  : Row(
                      children: [
                        HealthRingWidget(total: total),
                        const SizedBox(width: 12),
                        Expanded(child: nutrients),
                      ],
                    ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                if (vivid) ...[
                  const HealthSpotWidget(BaseIconData.flame, vivid: true),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: HealthTextWidget(
                    copy('Daily intake', 'Consumo diário'),
                    size: 22,
                    heavy: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 6,
              runSpacing: 10,
              children: [
                for (final value in values)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HealthTextWidget(value.$1, size: 13, secondary: true),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: copy.number(value.$2),
                          children: [
                            TextSpan(
                              text: ' kcal',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.ink,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontFamily: 'RecipeAction',
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                          height: 1.2,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: (total.calories / HealthSession.goal)
                  .clamp(0.0, 1.0)
                  .toDouble(),
              backgroundColor: palette.track,
              color: palette.nutrients[1],
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              semanticsLabel: copy.energy(total.calories),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (vivid) ...[
                  const HealthSpotWidget(BaseIconData.nutrition, vivid: true),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: HealthTextWidget(
                    copy('Meals', 'Refeições'),
                    size: 22,
                    heavy: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final (index, meal) in HealthSession.meals.indexed) ...[
              HealthRowWidget(
                copy(meal.english, meal.portuguese),
                switch (session.journal.items(session.day, meal).length) {
                  1 => copy('1 food', '1 alimento'),
                  final count => '$count ${copy("foods", "alimentos")}',
                },
                vivid && meal is Breakfast
                    ? BaseIconData.book
                    : BaseIconData.nutrition,
                key: ValueKey('health/meal/$index'),
                vivid: vivid,
                onTap: () => onMeal(meal),
                trailing: copy.energy(
                  session.journal.total(session.day, meal).calories,
                ),
              ),
              const Divider(indent: 56, height: 1),
            ],
            HealthRowWidget(
              copy.report,
              copy('Selected week', 'Semana selecionada'),
              BaseIconData.chart,
              vivid: vivid,
              onTap: onReport,
            ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
        child: HealthActionWidget(
          copy.add,
          onAdd,
          key: const ValueKey('health/log'),
          primary: true,
          plus: true,
        ),
      ),
    );
  }
}
