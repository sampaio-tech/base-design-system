part of 'health_flow_widget.dart';

final class HealthMedalsWidget extends StatefulWidget {
  const HealthMedalsWidget({
    super.key,
    required this.history,
    required this.vivid,
    required this.onBack,
    required this.onChallenge,
    required this.onChanged,
  });
  final ActivityHistory history;
  final bool vivid;
  final VoidCallback onBack, onChallenge;
  final ValueChanged<ActivityHistory> onChanged;
  @override
  State<HealthMedalsWidget> createState() => _HealthMedalsWidgetState();
}

final class _HealthMedalsWidgetState extends State<HealthMedalsWidget> {
  bool ongoing = false;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final history = widget.history;
    final award = copy('An active week', 'Uma semana ativa');
    final earned = copy('Earned', 'Conquistadas');
    final pending = copy('In progress', 'Em andamento');
    final medals = [
      copy('First day', 'Primeiro dia'),
      '5 km',
      copy('On the move', 'Em movimento'),
      copy('Good nights', 'Boas noites'),
      copy('Active life', 'Vida ativa'),
      copy('Diary up to date', 'Diário em dia'),
      if (history.earned) award,
    ];
    final marathon = copy('Monthly marathon', 'Maratona mensal');
    final distance = copy('31 of 42 km', '31 de 42 km');
    final progress = copy(
      '${history.progress} of 7 days',
      '${history.progress} de 7 dias',
    );
    return BaseScaffoldWidget(
      header: HealthActivityHeaderWidget(
        title: copy('Medals', 'Medalhas'),
        onBack: widget.onBack,
        action: () => widget.onChanged(history.toggleFavorite()),
        favorite: history.favorite,
      ),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              children: [
                HealthChoiceWidget(
                  earned,
                  !ongoing,
                  () => setState(() => ongoing = false),
                ),
                HealthChoiceWidget(
                  pending,
                  ongoing,
                  () => setState(() => ongoing = true),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (!ongoing)
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      MediaQuery.textScalerOf(context).scale(14) > 24
                      ? 1
                      : stacked(context)
                      ? 2
                      : 3;
                  return Wrap(
                    runSpacing: 20,
                    children: [
                      for (final (index, label) in medals.indexed)
                        SizedBox(
                          width: constraints.maxWidth / columns - .1,
                          child: Semantics(
                            label: '$label, ${copy("unlocked", "conquistada")}',
                            excludeSemantics: true,
                            child: Column(
                              children: [
                                HealthMedalWidget(index % 6),
                                const SizedBox(height: 12),
                                HealthTextWidget(label, size: 13, center: true),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 18),
            HealthReportTitleWidget(
              copy('Upcoming achievements', 'Próximas conquistas'),
              widget.vivid,
              BaseIconData.star,
            ),
            HealthActivityRowWidget(
              title: marathon,
              subtitle: distance,
              vivid: widget.vivid,
              progress: 31 / 42,
              icon: widget.vivid ? BaseIconData.target : BaseIconData.fitness,
              onTap: () => BaseAdaptiveSheetWidget.show<void>(
                context,
                preferredHeight: 270,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HealthTextWidget(marathon, size: 24, heavy: true),
                    HealthTextWidget(
                      '$distance · ${copy("June 2025", "Junho de 2025")}',
                    ),
                    const SizedBox(height: 10),
                    HealthTextWidget(
                      copy(
                        'Sample distance only. No GPS tracking.',
                        'Distância de exemplo. Sem rastreamento por GPS.',
                      ),
                      secondary: true,
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context, rootNavigator: true).pop(),
                      child: Text(
                        MaterialLocalizations.of(context).closeButtonLabel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!history.unlocked)
              HealthActivityRowWidget(
                key: const ValueKey('health/open-challenge'),
                title: award,
                subtitle: '$progress · ${copy("In progress", "Em andamento")}',
                progress: history.progress / 7,
                icon: BaseIconData.star,
                vivid: widget.vivid,
                onTap: widget.onChallenge,
              ),
            if (ongoing)
              HealthTextWidget(
                copy(
                  'Sample challenges. Complete seven different days to unlock the weekly medal.',
                  'Desafios de exemplo. Complete sete dias diferentes para liberar a medalha semanal.',
                ),
                secondary: true,
              ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
        child: HealthActionWidget(
          ongoing || history.unlocked
              ? copy('View weekly challenge', 'Ver desafio semanal')
              : copy('Explore challenges', 'Explorar desafios'),
          ongoing || history.unlocked
              ? widget.onChallenge
              : () => setState(() => ongoing = true),
          primary: true,
        ),
      ),
    );
  }
}

final class HealthChallengeWidget extends StatelessWidget {
  const HealthChallengeWidget({
    super.key,
    required this.history,
    required this.vivid,
    required this.onBack,
    required this.onLibrary,
    required this.onChanged,
  });
  final ActivityHistory history;
  final bool vivid;
  final VoidCallback onBack, onLibrary;
  final ValueChanged<ActivityHistory> onChanged;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final material = MaterialLocalizations.of(context);
    final days = history.days;
    final names = copy.portuguese
        ? const ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final progress = copy(
      '${history.progress} of 7 days',
      '${history.progress} de 7 dias',
    );
    final recorded = copy('Recorded', 'Registrado');
    final available = copy('No entry', 'Sem registro');
    final state = history.unlocked
        ? copy('Medal unlocked', 'Medalha conquistada')
        : copy('Weekly medal locked', 'Medalha semanal bloqueada');
    final title = copy('An active week', 'Uma semana ativa');
    final date = material.formatMediumDate(history.selected);
    final workout = history.completed[history.selected];
    final status = workout == null
        ? recorded
        : copy(workout.english, workout.portuguese);
    return BaseScaffoldWidget(
      header: HealthActivityHeaderWidget(
        title: title,
        subtitle: copy('Challenges', 'Desafios'),
        onBack: onBack,
        action: () => onChanged(history.toggleFavorite()),
        favorite: history.favorite,
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.only(top: 24, bottom: 6),
              child: Column(
                children: [
                  Semantics(
                    liveRegion: true,
                    label: '$progress, $state',
                    excludeSemantics: true,
                    child: SizedBox.square(
                      dimension: 168,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: TweenAnimationBuilder<double>(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 240),
                              tween: Tween<double>(end: history.progress / 7),
                              builder: (context, value, child) =>
                                  CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 15,
                                    strokeAlign: 0,
                                    color: palette.nutrients.first,
                                    backgroundColor: palette.track,
                                  ),
                            ),
                          ),
                          const HealthMedalWidget(0, size: 96),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ExcludeSemantics(
                    child: HealthTextWidget(progress, size: 25, heavy: true),
                  ),
                  Row(
                    children: [
                      IconButton(
                        key: const ValueKey('health/activity-previous'),
                        tooltip: copy('Previous week', 'Semana anterior'),
                        onPressed: () => onChanged(history.shift(-1)),
                        icon: const BaseIconWidget(
                          BaseIconData.previous,
                          size: 18,
                        ),
                      ),
                      Expanded(
                        child: HealthTextWidget(
                          healthDateRange(copy, days.first, days.last),
                          size: 14,
                          secondary: true,
                          center: true,
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('health/activity-next'),
                        tooltip: copy('Next week', 'Próxima semana'),
                        onPressed: () => onChanged(history.shift(1)),
                        icon: const BaseIconWidget(
                          BaseIconData.following,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            HealthReportTitleWidget(
              copy('Your progress', 'Seu progresso'),
              vivid,
              BaseIconData.chart,
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 8,
              children: [
                for (final (index, day) in days.indexed)
                  HealthActivityDateWidget(
                    key: ValueKey('health/activity-day/$index'),
                    date: day,
                    label: names[index],
                    selected: day == history.selected,
                    recorded: history.completed.containsKey(day),
                    description:
                        '${material.formatFullDate(day)}, ${history.completed.containsKey(day) ? recorded : available}',
                    onTap: () => onChanged(history.select(day)),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            HealthReportTitleWidget(
              copy('How to participate', 'Como participar'),
              vivid,
              BaseIconData.checklist,
            ),
            HealthTextWidget(
              history.unlocked
                  ? state
                  : copy(
                      'Log one activity each day for seven days to earn the medal.',
                      'Registre uma atividade por dia para ganhar a medalha no fim dos sete dias.',
                    ),
              size: 15,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                BaseIconWidget(
                  history.unlocked
                      ? BaseIconData.circleCheckFilled
                      : BaseIconData.lock,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: HealthTextWidget(
                    '$date · ${history.recorded ? status : available}',
                    size: 14,
                  ),
                ),
              ],
            ),
            HealthTextWidget(
              copy(
                'Demo · No sensor data',
                'Demonstração · Sem leitura de sensores',
              ),
              size: 14,
              secondary: true,
            ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
        child: HealthActionWidget(
          history.unlocked
              ? copy('Next week', 'Próxima semana')
              : history.recorded
              ? copy('Choose another day', 'Escolher outro dia')
              : copy('Choose activity', 'Escolher atividade'),
          history.recorded
              ? () => onChanged(
                  history.select(
                    days.firstWhere(
                      (day) => !history.completed.containsKey(day),
                      orElse: () => history.shift(1).monday,
                    ),
                  ),
                )
              : onLibrary,
          key: const ValueKey('health/choose-activity'),
          primary: true,
        ),
      ),
    );
  }
}

final class HealthActivityDateWidget extends StatelessWidget {
  const HealthActivityDateWidget({
    super.key,
    required this.date,
    required this.label,
    required this.selected,
    required this.recorded,
    required this.description,
    required this.onTap,
  });
  final DateTime date;
  final String label, description;
  final bool selected, recorded;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final size = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(13) * 3.6,
    );
    return Semantics(
      selected: selected,
      button: true,
      onTap: onTap,
      label: description,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          child: Column(
            children: [
              HealthTextWidget(label, center: true, size: 13),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                alignment: Alignment.center,
                width: size - 6,
                height: size - 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: recorded ? palette.ink : palette.surface,
                  border: selected
                      ? Border.all(width: 2, color: palette.nutrients.first)
                      : null,
                ),
                child: recorded
                    ? BaseIconWidget(BaseIconData.check, color: palette.surface)
                    : HealthTextWidget('${date.day}', size: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
