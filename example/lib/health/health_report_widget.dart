part of 'health_flow_widget.dart';

String reportNumber(HealthCopy copy, double value) =>
    value == value.roundToDouble() ? copy.number(value) : copy.decimal(value);

String reportPeriod(HealthCopy copy, HealthWeek week) =>
    healthDateRange(copy, week.days.first.date, week.days.last.date);

String healthDateRange(HealthCopy copy, DateTime start, DateTime end) {
  final months = copy.portuguese
      ? const [
          'jan',
          'fev',
          'mar',
          'abr',
          'mai',
          'jun',
          'jul',
          'ago',
          'set',
          'out',
          'nov',
          'dez',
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
  if (start.month == end.month) {
    final full = copy.portuguese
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
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ];
    final month = full[start.month - 1];
    return copy(
      '$month ${start.day} – ${end.day}, ${end.year}',
      '${start.day} – ${end.day} de $month de ${end.year}',
    );
  }
  final first =
      '${start.day} ${months[start.month - 1]}${start.year == end.year ? "" : " ${start.year}"}';
  return '$first – ${end.day} ${months[end.month - 1]} ${end.year}';
}

final class HealthReportWidget extends StatelessWidget {
  const HealthReportWidget({
    super.key,
    required this.stage,
    required this.week,
    required this.vivid,
    required this.onSelect,
    required this.onCalendar,
    required this.onBack,
    required this.onOpen,
    required this.onDiary,
  });
  final HealthReport stage;
  final HealthWeek week;
  final bool vivid;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<HealthReport> onOpen;
  final VoidCallback onCalendar, onBack, onDiary;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final material = MaterialLocalizations.of(context);
    final average = week.average;
    final previous = week.adjacent(-1);
    final next = week.adjacent(1);
    final overview = stage is WeeklyOverview;
    final calories = stage is CalorieReport;
    final labels = [
      copy('Carbohydrates', 'Carboidratos'),
      copy('Protein', 'Proteínas'),
      copy('Fat', 'Gorduras'),
    ];
    final distribution = copy('Macro distribution', 'Distribuição de macros');
    final intake = copy('Intake and goal', 'Consumo e meta');
    final balance = copy(
      'Balance on logged days',
      'Saldo nos dias registrados',
    );
    final meals = copy('Calories by meal', 'Calorias por refeição');
    final perDay = copy('day', 'dia');
    final goal = copy('Demo goal', 'Meta demo');
    final empty = copy('No entries', 'Sem registros');
    final current = week.current;
    final date = material.formatMediumDate(current.date);
    final total = current.total;
    final recorded = week.count == 1
        ? copy('1 logged day', '1 dia com registro')
        : copy('${week.count} logged days', '${week.count} dias com registro');
    final panel = BoxDecoration(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
    );
    final legend = Column(
      children: [
        for (final (index, label) in labels.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: HealthReportLineWidget(
              label,
              week.share(index) == null
                  ? '–'
                  : '${week.share(index)!.round()}%',
              index: index,
              vivid: vivid,
            ),
          ),
      ],
    );
    final ring = average == null
        ? const SizedBox.shrink()
        : CustomPaint(
            painter: _RingPainter(palette, average),
            child: SizedBox.square(
              dimension: 136,
              child: Center(
                child: SizedBox(
                  width: 96,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HealthTextWidget(
                          reportNumber(copy, average.calories),
                          size: 34,
                          heavy: true,
                        ),
                        HealthTextWidget(
                          'kcal/$perDay',
                          size: 13,
                          secondary: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('health/report-back'),
                  tooltip: material.backButtonTooltip,
                  onPressed: onBack,
                  icon: const BaseIconWidget(BaseIconData.back),
                ),
                Expanded(
                  child: HealthTextWidget(
                    overview
                        ? copy.report
                        : copy(stage.english, stage.portuguese),
                    size: 18,
                    heavy: true,
                    center: true,
                  ),
                ),
                IconButton(
                  key: const ValueKey('health/report-date'),
                  tooltip: copy('Choose date', 'Escolher data'),
                  onPressed: onCalendar,
                  icon: const BaseIconWidget(BaseIconData.calendar),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: panel,
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('health/week-previous'),
                    tooltip: copy('Previous week', 'Semana anterior'),
                    onPressed: previous == null
                        ? null
                        : () => onSelect(previous),
                    icon: const BaseIconWidget(BaseIconData.previous),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: onCalendar,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: HealthTextWidget(
                        reportPeriod(copy, week),
                        size: 15,
                        center: true,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('health/week-next'),
                    tooltip: copy('Next week', 'Próxima semana'),
                    onPressed: next == null ? null : () => onSelect(next),
                    icon: const BaseIconWidget(BaseIconData.following),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (average == null) ...[
              const SizedBox(height: 54),
              Container(
                height: 172,
                decoration: panel,
                child: const Center(
                  child: BaseIconWidget(BaseIconData.calendar, size: 52),
                ),
              ),
              const SizedBox(height: 24),
              HealthTextWidget(
                copy('No entries this week', 'Sem registros nesta semana'),
                size: 22,
                heavy: true,
                center: true,
              ),
              const SizedBox(height: 12),
              HealthTextWidget(
                copy(
                  'Choose another week or open the diary to log a meal.',
                  'Escolha outro período ou abra o diário para registrar uma refeição.',
                ),
                center: true,
                secondary: true,
              ),
            ] else if (overview) ...[
              InkWell(
                key: const ValueKey('health/distribution'),
                onTap: () => onOpen(const MacronutrientReport()),
                child: Column(
                  children: [
                    HealthReportTitleWidget(
                      distribution,
                      vivid,
                      BaseIconData.chart,
                      disclosure: true,
                    ),
                    if (stacked(context)) ...[
                      ring,
                      legend,
                    ] else
                      Row(
                        children: [
                          ring,
                          const SizedBox(width: 12),
                          Expanded(child: legend),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: panel,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  runSpacing: 12,
                  spacing: 6,
                  children: [
                    for (final item in [
                      (goal, copy.number(HealthSession.goal)),
                      (
                        copy('Average', 'Média'),
                        reportNumber(copy, average.calories),
                      ),
                      (
                        copy('Balance', 'Saldo'),
                        reportNumber(
                          copy,
                          average.calories - HealthSession.goal,
                        ),
                      ),
                    ])
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HealthTextWidget(item.$1, size: 13, secondary: true),
                          const SizedBox(height: 6),
                          HealthTextWidget(item.$2, size: 22, heavy: true),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              HealthReportTitleWidget(intake, vivid, BaseIconData.target),
              HealthReportLineWidget(recorded, 'kcal/$perDay'),
              const SizedBox(height: 12),
              HealthTextWidget(
                '$goal ${copy.energy(HealthSession.goal)}',
                size: 14,
                color: palette.dark ? palette.nutrients[1] : palette.ink,
              ),
              const SizedBox(height: 8),
              HealthChartWidget(week: week, label: intake, onSelect: onSelect),
            ] else if (calories) ...[
              HealthReportTitleWidget(balance, vivid, BaseIconData.flame),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  HealthTextWidget(
                    reportNumber(copy, week.balance!),
                    size: 42,
                    heavy: true,
                  ),
                  const HealthTextWidget('kcal', size: 18, secondary: true),
                ],
              ),
              HealthTextWidget(
                '${reportNumber(copy, week.total.calories)} kcal − ${week.count} × ${copy.energy(HealthSession.goal)} · $goal',
                size: 14,
                secondary: true,
              ),
              const SizedBox(height: 10),
              HealthChartWidget(
                week: week,
                label: balance,
                balance: true,
                onSelect: onSelect,
              ),
              const SizedBox(height: 8),
              HealthReportTitleWidget(meals, vivid, BaseIconData.chart),
              Wrap(
                spacing: 20,
                runSpacing: 6,
                children: [
                  for (final (index, name) in [
                    copy('Breakfast', 'Café da manhã'),
                    copy('Lunch', 'Almoço'),
                  ].indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: palette.nutrients[index],
                        ),
                        const SizedBox(width: 6),
                        Flexible(child: HealthTextWidget(name, size: 14)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              HealthChartWidget(
                week: week,
                label: meals,
                meals: true,
                onSelect: onSelect,
              ),
              const SizedBox(height: 14),
              Container(
                decoration: panel,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HealthReportLineWidget(
                      date,
                      total == null
                          ? empty
                          : '${reportNumber(copy, total.calories)} kcal',
                    ),
                    if (total != null)
                      HealthTextWidget(
                        '${copy("Breakfast", "Café da manhã")} ${reportNumber(copy, current.breakfast)} kcal · ${copy("Lunch", "Almoço")} ${reportNumber(copy, current.lunch)} kcal',
                        size: 13,
                        secondary: true,
                      ),
                    const Divider(),
                    HealthReportLineWidget(
                      copy('Average', 'Média'),
                      '${reportNumber(copy, average.calories)} kcal/$perDay',
                    ),
                    HealthReportLineWidget(
                      copy('Weekly total', 'Total da semana'),
                      '${reportNumber(copy, week.total.calories)} kcal',
                    ),
                  ],
                ),
              ),
            ] else ...[
              HealthTextWidget(
                '${copy("Average", "Média")} · $recorded',
                size: 15,
                secondary: true,
              ),
              for (final (index, name) in labels.indexed) ...[
                if (index > 0) const Divider(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: HealthReportLineWidget(
                    name,
                    '${reportNumber(copy, average.grams[index])} g/$perDay',
                    index: index,
                    vivid: vivid,
                    prominent: true,
                  ),
                ),
                HealthChartWidget(
                  week: week,
                  label: name,
                  nutrient: index,
                  onSelect: onSelect,
                ),
              ],
              const SizedBox(height: 12),
              Container(
                decoration: panel,
                padding: const EdgeInsets.all(12),
                child: HealthTextWidget(
                  '$date · ${total == null ? empty : total.grams.map((value) => "${reportNumber(copy, value)} g").join(" / ")}',
                  center: true,
                  size: 14,
                ),
              ),
            ],
          ],
        ),
      ),
      footer: average != null && !overview
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
              child: HealthActionWidget(
                average == null
                    ? copy('Open diary', 'Abrir diário')
                    : copy(
                        'View calories by meal',
                        'Ver calorias por refeição',
                      ),
                average == null ? onDiary : () => onOpen(const CalorieReport()),
                key: const ValueKey('health/report-action'),
                primary: true,
              ),
            ),
    );
  }
}

final class HealthReportTitleWidget extends StatelessWidget {
  const HealthReportTitleWidget(
    this.title,
    this.vivid,
    this.icon, {
    super.key,
    this.disclosure = false,
  });
  final String title;
  final bool vivid, disclosure;
  final BaseIconData icon;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        if (vivid) ...[
          HealthSpotWidget(icon, vivid: true, size: 25),
          const SizedBox(width: 8),
        ],
        Expanded(child: HealthTextWidget(title, size: 20, heavy: true)),
        if (disclosure) const BaseIconWidget(BaseIconData.following, size: 20),
      ],
    ),
  );
}

final class HealthReportLineWidget extends StatelessWidget {
  const HealthReportLineWidget(
    this.title,
    this.value, {
    super.key,
    this.index,
    this.vivid = false,
    this.prominent = false,
  });
  final String title, value;
  final int? index;
  final bool vivid, prominent;
  @override
  Widget build(BuildContext context) {
    final colors = HealthPalette.of(context).nutrients;
    final size = prominent ? 17.0 : 14.0;
    final name = Row(
      children: [
        if (index case final position?) ...[
          if (vivid)
            BaseIconWidget(
              const [
                BaseIconData.nutrition,
                BaseIconData.target,
                BaseIconData.flame,
              ][position],
              color: colors[position],
              size: 18,
            )
          else
            CircleAvatar(radius: 5, backgroundColor: colors[position]),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: HealthTextWidget(title, size: size, heavy: prominent),
        ),
      ],
    );
    final amount = HealthTextWidget(value, size: size, heavy: true);
    if (stacked(context) || value.length > 16) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [name, amount],
      );
    }
    return LayoutBuilder(
      builder: (context, space) => Row(
        children: [
          Expanded(child: name),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: space.maxWidth * .48),
            child: amount,
          ),
        ],
      ),
    );
  }
}
