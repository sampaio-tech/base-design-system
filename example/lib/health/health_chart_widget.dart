part of 'health_flow_widget.dart';

final class HealthChartWidget extends StatelessWidget {
  const HealthChartWidget({
    super.key,
    required this.week,
    required this.label,
    required this.onSelect,
    this.nutrient,
    this.balance = false,
    this.meals = false,
  });
  final HealthWeek week;
  final String label;
  final ValueChanged<DateTime> onSelect;
  final int? nutrient;
  final bool balance, meals;

  double? value(HealthDay day) {
    if (balance) return day.balance;
    if (nutrient != null) return day.total?.grams[nutrient!];
    return day.total?.calories;
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final colors = palette.nutrients;
    final material = MaterialLocalizations.of(context);
    final weekdays = copy.portuguese
        ? const ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final values = week.days.map(value).toList();
    final overview = !balance && !meals && nutrient == null;
    final ceiling = values.whereType<double>().fold<double>(
      overview
          ? HealthSession.goal.toDouble()
          : nutrient == null
          ? 0.0
          : week.days
                .expand<double>((day) => day.total?.grams ?? const <double>[])
                .fold<double>(60, math.max),
      math.max,
    );
    final floor = values.whereType<double>().fold<double>(0, math.min);
    final range = ceiling > floor ? ceiling - floor : 1.0;
    final unit = nutrient == null ? 'kcal' : 'g';
    final scale = MediaQuery.textScalerOf(context);
    final slot = math.max(48.0, scale.scale(12) * 4);
    final caption = scale.scale(13) * 1.5;
    final height = nutrient == null ? 62.0 : 52.0;
    final zero = caption + (overview ? 6 : 0) + height * ceiling / range;
    final rows = <Widget>[];
    for (final (index, day) in week.days.indexed) {
      final amount = values[index];
      final selected = day.date == week.selected;
      final active = HealthWeek.selectable(day.date);
      final size = height * (amount ?? 0).abs() / range;
      final negative = (amount ?? 0) < 0;
      final top = negative ? zero : zero - size;
      final valueText = amount == null ? '–' : reportNumber(copy, amount);
      final description = amount == null
          ? copy('No entries', 'Sem registros')
          : '$valueText $unit';
      final details = meals && amount != null
          ? ', ${copy("Breakfast", "Café da manhã")} ${reportNumber(copy, day.breakfast)} kcal, ${copy("Lunch", "Almoço")} ${reportNumber(copy, day.lunch)} kcal'
          : '';
      final color = balance && negative ? colors[1] : colors[nutrient ?? 0];
      final action = active ? () => onSelect(day.date) : null;
      rows.add(
        Expanded(
          child: Semantics(
            label:
                '$label, ${material.formatFullDate(day.date)}, $description$details',
            button: true,
            selected: selected,
            enabled: active,
            onTap: action,
            excludeSemantics: true,
            child: InkWell(
              key: ValueKey(
                'health/chart/${nutrient ?? (balance
                        ? "balance"
                        : meals
                        ? "meals"
                        : "energy")}/$index',
              ),
              onTap: action,
              child: Column(
                children: [
                  SizedBox(
                    height:
                        height +
                        (overview ? 6 : 0) +
                        caption * (balance ? 2 : 1),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        for (final y in [
                          caption,
                          caption + height / 2,
                          caption + height,
                          zero,
                        ])
                          Positioned(
                            top: y - 1,
                            left: 0,
                            right: 0,
                            child: Container(height: 1, color: palette.track),
                          ),
                        if (overview)
                          Positioned(
                            top: zero - height * HealthSession.goal / range,
                            left: 1,
                            right: 1,
                            child: Container(height: 2, color: colors[1]),
                          ),
                        if (amount == null)
                          Center(
                            child: HealthTextWidget(
                              '–',
                              color: palette.secondary,
                            ),
                          )
                        else ...[
                          if (amount != 0)
                            Positioned(
                              top: overview ? top - 6 : top,
                              width: overview ? 12 : 21,
                              height: overview ? 12 : math.max(1.0, size),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  overview ? 6 : 4,
                                ),
                                child: ColoredBox(
                                  color: color,
                                  child: meals
                                      ? Align(
                                          alignment: Alignment.topCenter,
                                          child: FractionallySizedBox(
                                            widthFactor: 1,
                                            heightFactor: (day.lunch / amount)
                                                .clamp(0.0, 1.0)
                                                .toDouble(),
                                            child: ColoredBox(color: colors[1]),
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          Positioned(
                            top: negative
                                ? top + size
                                : top - caption - (overview ? 6 : 0),
                            left: 1,
                            right: 1,
                            height: caption,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: HealthTextWidget(
                                nutrient == null ? valueText : "$valueText g",
                                size: 12,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 6,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 41,
                      minHeight: 44,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? palette.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      children: [
                        HealthTextWidget(
                          weekdays[index],
                          size: 11,
                          color: selected ? palette.surface : palette.secondary,
                        ),
                        HealthTextWidget(
                          '${day.date.day}',
                          size: 15,
                          heavy: true,
                          color: selected ? palette.surface : palette.ink,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(constraints.maxWidth, slot * 7);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          primary: false,
          child: SizedBox(
            width: width,
            child: Row(children: rows),
          ),
        );
      },
    );
  }
}
