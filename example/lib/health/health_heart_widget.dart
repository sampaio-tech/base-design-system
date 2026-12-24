part of 'health_flow_widget.dart';

final class HealthHeartWidget extends StatelessWidget {
  const HealthHeartWidget({
    super.key,
    required this.day,
    required this.samples,
    required this.vivid,
  });

  final DateTime day;
  final HealthSamples samples;
  final bool vivid;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final sample = samples.forDate(day);
    final local = MaterialLocalizations.of(context);
    final empty = copy('No sample', 'Sem amostra');
    final week = samples.week(day);
    final weekdays = copy.portuguese
        ? const ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final metrics = <(String, String?, String, Widget)>[
      (
        copy('Heart rate', 'Freq. cardíaca'),
        sample?.beatsPerMinute.toString(),
        'bpm',
        const HealthSpotWidget(BaseIconData.heart, vivid: true, size: 26),
      ),
      (
        copy('Resting', 'Em repouso'),
        sample?.restingBeatsPerMinute.toString(),
        'bpm',
        const HealthSpotWidget(BaseIconData.moon, vivid: true, size: 26),
      ),
      (
        copy('Blood oxygen', 'Oxigênio no sangue'),
        sample?.oxygenPercent.toString(),
        '%',
        const HealthMetricArtWidget.oxygen(),
      ),
      (
        copy('HRV', 'VFC'),
        sample?.variabilityMilliseconds.toString(),
        'ms',
        const HealthMetricArtWidget.variability(),
      ),
      (
        copy('Blood pressure', 'Pressão arterial'),
        sample?.pressure,
        'mmHg',
        const HealthSpotWidget(BaseIconData.chart, vivid: true, size: 26),
      ),
      (
        copy('Glucose', 'Glicose'),
        sample?.glucose.toString(),
        'mg/dL',
        const HealthMetricArtWidget.glucose(),
      ),
    ];
    final compact = stacked(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthTextWidget(
          copy('Heart health', 'Saúde do coração'),
          size: 31,
          heavy: true,
        ),
        const SizedBox(height: 10),
        HealthTextWidget(
          copy(
            'Fictional samples  •  No device',
            'Amostras fictícias  •  Sem dispositivo',
          ),
          secondary: true,
          size: 15,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, value, unit, artwork) in metrics)
                Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: value == null
                      ? '$label, $empty'
                      : '$label, $value $unit',
                  child: Container(
                    width: compact
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 8) / 2,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HealthTextWidget(label, size: 14),
                        const SizedBox(height: 16),
                        HealthTextWidget(value ?? '—', size: 29, heavy: true),
                        Row(
                          children: [
                            Expanded(
                              child: HealthTextWidget(
                                unit,
                                size: 14,
                                secondary: true,
                              ),
                            ),
                            if (vivid) artwork,
                          ],
                        ),
                        if (!vivid) const SizedBox(height: 9),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (vivid) ...[
              const HealthSpotWidget(BaseIconData.heart, vivid: true),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: HealthTextWidget(
                copy('Heart rate', 'Frequência cardíaca'),
                size: 22,
                heavy: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        HealthTextWidget(
          sample == null
              ? copy('No samples for this day', 'Sem amostras neste dia')
              : '${copy.today}, ${sample.heartTime.format(context)}  ·  ${sample.beatsPerMinute} bpm',
          secondary: true,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 3,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final date in week)
              HealthWeekReadingWidget(
                label: weekdays[date.weekday - 1],
                date: local.formatFullDate(date),
                selected: DateUtils.isSameDay(date, day),
                beats: samples.forDate(date)?.beatsPerMinute,
              ),
          ],
        ),
        const SizedBox(height: 16),
        HealthTextWidget(
          copy('A dash means no sample.', 'Traço indica ausência de amostra.'),
          size: 15,
          secondary: true,
        ),
        const SizedBox(height: 6),
        HealthTextWidget(
          copy(
            'Source  •  Local app example',
            'Fonte  •  Exemplo local do aplicativo',
          ),
          size: 14,
          secondary: true,
        ),
      ],
    );
  }
}

final class HealthWeekReadingWidget extends StatelessWidget {
  const HealthWeekReadingWidget({
    super.key,
    required this.label,
    required this.date,
    required this.selected,
    required this.beats,
  });

  final String label, date;
  final bool selected;
  final int? beats;

  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final color = selected ? palette.onAction : palette.secondary;
    final copy = HealthCopy.of(context);
    final empty = copy('No sample', 'Sem amostra');
    return Semantics(
      container: true,
      selected: selected,
      excludeSemantics: true,
      label: beats == null ? '$date, $empty' : '$date, $beats bpm',
      child: Container(
        constraints: const BoxConstraints(minWidth: 44),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: selected ? palette.ink : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HealthTextWidget(label, size: 13, color: color),
            const SizedBox(height: 12),
            HealthTextWidget(
              beats?.toString() ?? '—',
              size: 18,
              heavy: true,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}

final class HealthMetricArtWidget extends StatelessWidget {
  const HealthMetricArtWidget.oxygen({super.key})
    : isOxygen = true,
      pulse = false;
  const HealthMetricArtWidget.glucose({super.key})
    : isOxygen = false,
      pulse = false;
  const HealthMetricArtWidget.variability({super.key})
    : isOxygen = false,
      pulse = true;

  final bool isOxygen, pulse;

  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final color = isOxygen ? palette.nutrients.first : palette.nutrients.last;
    if (!pulse) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 28 28"><path fill="#${color.toARGB32().toRadixString(16).substring(2)}" d="M14 0Q4 12 4 17a10 10 0 0 0 20 0Q24 12 14 0Z"/><circle cx="10" cy="19" r="2" fill="white"/></svg>',
        width: 26,
        height: 26,
        excludeFromSemantics: true,
      );
    }
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 28 28"><path d="M0 14H7L10 4 15 24 19 10 22 14H28" fill="none" stroke="#16aa79" stroke-width="2.5"/></svg>',
      width: 26,
      height: 26,
      excludeFromSemantics: true,
    );
  }
}
