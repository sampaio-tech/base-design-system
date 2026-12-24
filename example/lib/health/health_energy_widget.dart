part of 'health_flow_widget.dart';

final class HealthSamplePageWidget extends StatelessWidget {
  const HealthSamplePageWidget({
    super.key,
    required this.heart,
    required this.day,
    required this.vivid,
    required this.onBack,
    required this.onCalendar,
    required this.onDetails,
    required this.onHeart,
    required this.onLibrary,
  });

  final bool heart, vivid;
  final DateTime day;
  final VoidCallback onBack, onCalendar, onHeart, onLibrary;
  final ValueChanged<String> onDetails;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final local = MaterialLocalizations.of(context);
    final samples = HealthSamples(HealthSession.today);
    final reading = samples.forDate(day);
    final yesterday = DateUtils.addDaysToDate(samples.day, -1);
    final title = reading != null
        ? copy.today
        : DateUtils.isSameDay(day, yesterday)
        ? copy('Yesterday', 'Ontem')
        : local.formatMediumDate(day);
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('health/sample-back'),
              tooltip: local.backButtonTooltip,
              onPressed: onBack,
              icon: const BaseIconWidget(BaseIconData.back),
            ),
            Expanded(child: HealthTextWidget(title, center: true, size: 17)),
            IconButton(
              key: const ValueKey('health/sample-calendar'),
              tooltip: copy('Choose day', 'Escolher dia'),
              onPressed: onCalendar,
              icon: const BaseIconWidget(BaseIconData.calendar),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
        child: heart
            ? HealthHeartWidget(day: day, samples: samples, vivid: vivid)
            : HealthEnergyWidget(
                reading: reading,
                vivid: vivid,
                onOverview: onBack,
                onDetails: onDetails,
                onHeart: onHeart,
                onLibrary: onLibrary,
              ),
      ),
      footer: heart
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
              child: HealthActionWidget(
                copy('View history', 'Ver histórico'),
                onCalendar,
                key: const ValueKey('health/history-day'),
                primary: true,
              ),
            ),
    );
  }
}

final class HealthEnergyWidget extends StatelessWidget {
  const HealthEnergyWidget({
    super.key,
    required this.reading,
    required this.vivid,
    required this.onOverview,
    required this.onDetails,
    required this.onHeart,
    required this.onLibrary,
  });

  final HealthReading? reading;
  final bool vivid;
  final VoidCallback onOverview, onHeart, onLibrary;
  final ValueChanged<String> onDetails;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final sample = reading;
    final points = sample?.afternoonPoints;
    final time = sample == null
        ? null
        : copy(sample.energyTime.format(context), '${sample.energyTime.hour}h');
    final empty = copy('No sample', 'Sem amostra');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthSectionsWidget(
          energy: true,
          onOverview: onOverview,
          onEnergy: () => onDetails(copy('Energy', 'Energia')),
          onDetails: onDetails,
        ),
        const SizedBox(height: 26),
        Semantics(
          label: points == null
              ? empty
              : copy(
                  'Example, $points points at $time',
                  'Exemplo, $points pontos às $time',
                ),
          excludeSemantics: true,
          child: Center(
            child: SizedBox.square(
              dimension: 202,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: CircularProgressIndicator(
                        value: points == null ? 1 : points / 100,
                        strokeWidth: 17,
                        strokeCap: StrokeCap.round,
                        backgroundColor: palette.surface,
                        color: points == null
                            ? palette.surface
                            : palette.nutrients.first,
                      ),
                    ),
                  ),
                  SizedBox.square(
                    dimension: 152,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (vivid)
                            const HealthSpotWidget(
                              BaseIconData.flame,
                              vivid: true,
                            ),
                          HealthTextWidget(
                            points?.toString() ?? '—',
                            size: 66,
                            heavy: true,
                          ),
                          HealthTextWidget(
                            time == null
                                ? empty
                                : copy('points at $time', 'pontos às $time'),
                            size: 15,
                            secondary: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        HealthTextWidget(
          copy('Energy  •  App example', 'Energia  •  Exemplo do aplicativo'),
          secondary: true,
          center: true,
          size: 15,
        ),
        const SizedBox(height: 28),
        HealthTextWidget(
          copy('Energy throughout the day', 'Energia ao longo do dia'),
          size: 23,
          heavy: true,
        ),
        const SizedBox(height: 12),
        if (sample == null)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                HealthTextWidget(
                  copy('No data for this day', 'Sem dados neste dia'),
                  center: true,
                  heavy: true,
                ),
                const SizedBox(height: 8),
                HealthTextWidget(
                  copy(
                    'Select Today for the example.',
                    'O exemplo está disponível em Hoje.',
                  ),
                  secondary: true,
                  center: true,
                ),
              ],
            ),
          )
        else ...[
          for (final (label, value) in [
            (copy('Morning', 'Manhã'), sample.morningPoints),
            (time!, sample.afternoonPoints),
          ])
            Semantics(
              label: copy('$label, $value points', '$label, $value pontos'),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: HealthTextWidget(label, size: 15)),
                    Expanded(
                      flex: 6,
                      child: LinearProgressIndicator(
                        value: value / sample.morningPoints,
                        minHeight: 14,
                        borderRadius: BorderRadius.circular(7),
                        color: palette.nutrients[1],
                        backgroundColor: palette.surface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      flex: 3,
                      child: HealthTextWidget('$value pts', heavy: true),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          HealthTextWidget(
            copy(
              'Two fictional samples. No sensors.',
              'Duas amostras fictícias. Sem sensores.',
            ),
            secondary: true,
            size: 15,
          ),
        ],
        const SizedBox(height: 16),
        const Divider(height: 1),
        HealthRowWidget(
          copy('Log activity', 'Registrar atividade'),
          copy('Open workout library', 'Abrir a biblioteca de treinos'),
          BaseIconData.fitness,
          vivid: vivid,
          onTap: onLibrary,
        ),
        const Divider(height: 1),
        TextButton(
          key: const ValueKey('health/heart'),
          onPressed: onHeart,
          child: Row(
            children: [
              HealthSpotWidget(BaseIconData.heart, vivid: vivid),
              const SizedBox(width: 16),
              Expanded(
                child: HealthTextWidget(
                  copy('Heart health', 'Saúde do coração'),
                ),
              ),
              BaseIconWidget(BaseIconData.following, color: palette.secondary),
            ],
          ),
        ),
      ],
    );
  }
}
