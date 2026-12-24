part of 'health_flow_widget.dart';

final class HealthHomeWidget extends StatelessWidget {
  const HealthHomeWidget({
    super.key,
    required this.vivid,
    required this.session,
    required this.date,
    required this.onDay,
    required this.onAdd,
    required this.onDetails,
    required this.onOpen,
    required this.onActivity,
    required this.onEnergy,
  });
  final bool vivid;
  final HealthSession session;
  final String date;
  final VoidCallback onDay, onAdd, onOpen, onEnergy;
  final ValueChanged<ActivityStage> onActivity;
  final ValueChanged<String> onDetails;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final activity = copy('Activity', 'Atividade');
    final current = session.day == HealthSession.today;
    final metrics = [
      (BaseIconData.fitness, copy('8,900 steps', '8.900 passos')),
      (BaseIconData.flame, copy.energy(1568)),
      (BaseIconData.target, copy('92 points', '92 pontos')),
    ];
    final tabs = [
      (BaseIconData.home, copy('Home', 'Início')),
      (BaseIconData.fitness, copy('Training', 'Treinos')),
      (BaseIconData.star, copy('Medals', 'Medalhas')),
      (BaseIconData.person, copy('Profile', 'Perfil')),
    ];
    final statistics = Column(
      children: [
        for (final (index, metric) in metrics.indexed)
          InkWell(
            onTap: () => onDetails(metric.$2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Center(
                      child: vivid
                          ? HealthSpotWidget(metric.$1, vivid: true, size: 21)
                          : Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: palette.nutrients[index],
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: HealthTextWidget(metric.$2, size: 15)),
                  const BaseIconWidget(BaseIconData.following),
                ],
              ),
            ),
          ),
      ],
    );
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20, end: 16, top: 4),
        child: Row(
          children: [
            Expanded(child: HealthTextWidget(date, size: 31, heavy: true)),
            IconButton(
              key: const ValueKey('health/date'),
              tooltip: copy('Select day', 'Selecionar dia'),
              onPressed: onDay,
              icon: const BaseIconWidget(BaseIconData.calendar),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            HealthSectionsWidget(
              energy: false,
              onOverview: () => onDetails(activity),
              onEnergy: onEnergy,
              onDetails: onDetails,
            ),
            const SizedBox(height: 12),
            if (current)
              if (stacked(context)) ...[
                Center(
                  child: InkWell(
                    onTap: () => onDetails(activity),
                    child: const HealthRingWidget(),
                  ),
                ),
                statistics,
              ] else
                Row(
                  children: [
                    InkWell(
                      onTap: () => onDetails(activity),
                      child: const HealthRingWidget(),
                    ),
                    const SizedBox(width: 20),
                    Expanded(child: statistics),
                  ],
                )
            else
              HealthTextWidget(
                copy('No activity logged', 'Sem atividade registrada'),
                secondary: true,
              ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                HealthTextWidget(
                  copy('My day', 'Meu dia'),
                  size: 24,
                  heavy: true,
                ),
                HealthTextWidget(copy.preview, size: 12, secondary: true),
              ],
            ),
            const SizedBox(height: 6),
            if (current) ...[
              HealthRowWidget(
                copy('Sleep', 'Sono'),
                copy('11:10 pm – 7:20 am', '23h10 – 7h20'),
                BaseIconData.moon,
                vivid: vivid,
                trailing: copy('8h 10m', '8h10'),
              ),
              const Divider(height: 1),
              HealthRowWidget(
                copy('Stress', 'Estresse'),
                copy('Low', 'Baixo'),
                BaseIconData.heart,
                vivid: vivid,
                trailing: '30',
              ),
            ],
            const SizedBox(height: 8),
            HealthSummaryWidget(
              total: session.total,
              vivid: vivid,
              onOpen: onOpen,
              onAdd: onAdd,
            ),
            const SizedBox(height: 6),
            if (current)
              HealthRowWidget(
                copy('Outdoor run', 'Corrida ao ar livre'),
                copy('Today, 8:12 am', 'Hoje, 8h12'),
                BaseIconData.fitness,
                vivid: vivid,
                trailing: copy('5.02 km', '5,02 km'),
              ),
          ],
        ),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          Row(
            children: [
              for (final (index, tab) in tabs.indexed)
                Expanded(
                  child: Semantics(
                    selected: index == 0,
                    button: true,
                    child: InkWell(
                      key: ValueKey('health/tab/$index'),
                      onTap: () {
                        switch (index) {
                          case 1:
                            onActivity(const HealthLibrary());
                          case 2:
                            onActivity(const HealthMedals());
                          default:
                            onDetails(index == 0 ? activity : tab.$2);
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 24,
                            height: 3,
                            color: index == 0
                                ? palette.action
                                : Colors.transparent,
                          ),
                          const SizedBox(height: 12),
                          BaseIconWidget(
                            tab.$1,
                            color: index == 0 ? palette.ink : palette.secondary,
                          ),
                          const SizedBox(height: 5),
                          HealthTextWidget(
                            tab.$2,
                            size: 12,
                            secondary: index != 0,
                            center: true,
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

final class HealthSummaryWidget extends StatelessWidget {
  const HealthSummaryWidget({
    super.key,
    required this.total,
    required this.vivid,
    required this.onOpen,
    required this.onAdd,
  });
  final Nutrition total;
  final bool vivid;
  final VoidCallback onOpen, onAdd;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final labels = [copy('Carbs', 'Carb.'), 'Prot.', copy('Fat', 'Gord.')];
    final energy = total.energy;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('health/intake'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (vivid) ...[
                              const HealthSpotWidget(
                                BaseIconData.nutrition,
                                vivid: true,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: HealthTextWidget(
                                copy('Nutrition', 'Alimentação'),
                                size: 17,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          children: [
                            HealthTextWidget(
                              copy.number(total.calories),
                              size: 39,
                              heavy: true,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: HealthTextWidget(
                                copy('kcal consumed', 'kcal consumidas'),
                                size: 15,
                                secondary: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    key: const ValueKey('health/quick'),
                    tooltip: copy.add,
                    style: IconButton.styleFrom(
                      backgroundColor: palette.action,
                      minimumSize: const Size.square(48),
                    ),
                    onPressed: onAdd,
                    icon: BaseIconWidget(
                      BaseIconData.plus,
                      color: palette.onAction,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: palette.track,
                  borderRadius: BorderRadius.circular(4),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    for (final (index, value) in energy.indexed)
                      if (value > 0)
                        Expanded(
                          flex: math.max(1, value.round()),
                          child: ColoredBox(
                            color: palette.nutrients[index],
                            child: const SizedBox.expand(),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 6,
                spacing: 6,
                children: [
                  for (final (index, grams) in total.grams.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 4,
                          backgroundColor: palette.nutrients[index],
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: HealthTextWidget(
                            '${labels[index]} ${copy.decimal(grams)} g',
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class HealthSectionsWidget extends StatelessWidget {
  const HealthSectionsWidget({
    super.key,
    required this.energy,
    required this.onOverview,
    required this.onEnergy,
    required this.onDetails,
  });

  final bool energy;
  final VoidCallback onOverview, onEnergy;
  final ValueChanged<String> onDetails;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final selected = energy ? 1 : 0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      primary: false,
      child: Row(
        children: [
          for (final (index, title) in [
            copy('Overview', 'Visão geral'),
            copy('Energy', 'Energia'),
            copy('Sleep', 'Sono'),
            copy('Effort', 'Esforço'),
          ].indexed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Semantics(
                selected: index == selected,
                child: BasePressButtonWidget(
                  onPressed: switch (index) {
                    0 => onOverview,
                    1 => onEnergy,
                    _ => () => onDetails(title),
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(48, 40),
                    backgroundColor: index == selected
                        ? palette.ink
                        : palette.surface,
                  ),
                  child: HealthTextWidget(
                    title,
                    size: 13,
                    color: index == selected ? palette.onAction : palette.ink,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
