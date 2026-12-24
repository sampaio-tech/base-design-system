part of 'health_flow_widget.dart';

final class HealthActivityHeaderWidget extends StatelessWidget {
  const HealthActivityHeaderWidget({
    super.key,
    required this.title,
    required this.onBack,
    required this.action,
    this.subtitle,
    this.favorite = false,
    this.search = false,
  });
  final String title;
  final String? subtitle;
  final VoidCallback onBack, action;
  final bool favorite, search;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('health/activity-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: const BaseIconWidget(BaseIconData.back),
              ),
              Expanded(child: HealthTextWidget(subtitle ?? '', center: true)),
              IconButton(
                key: const ValueKey('health/activity-option'),
                tooltip: search
                    ? copy('Search workouts', 'Buscar treinos')
                    : favorite
                    ? copy(
                        'Unstar weekly challenge',
                        'Desfavoritar desafio semanal',
                      )
                    : copy(
                        'Star weekly challenge',
                        'Favoritar desafio semanal',
                      ),
                onPressed: action,
                icon: search
                    ? const BaseIconWidget(BaseIconData.search)
                    : HealthSportIconWidget(BaseIconData.star, vivid: favorite),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: HealthTextWidget(title, size: 30, heavy: true),
          ),
        ],
      ),
    );
  }
}

final class HealthChoiceWidget extends StatelessWidget {
  const HealthChoiceWidget(
    this.label,
    this.selected,
    this.onTap, {
    super.key,
    this.icon,
    this.square = false,
  });
  final String label;
  final bool selected, square;
  final VoidCallback onTap;
  final BaseIconData? icon;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.symmetric(vertical: square ? 0 : 3),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 140),
            constraints: BoxConstraints(minHeight: square ? 54 : 42),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(square ? 15 : 24),
              color: selected ? palette.ink : palette.surface,
            ),
            child: Row(
              mainAxisSize: square ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon case final symbol?) ...[
                  HealthSportIconWidget(symbol, vivid: true),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: HealthTextWidget(
                    label,
                    size: square ? 16 : 14,
                    color: selected ? palette.surface : palette.ink,
                    center: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class HealthLibraryWidget extends StatefulWidget {
  const HealthLibraryWidget({
    super.key,
    required this.vivid,
    required this.onBack,
    required this.onChoose,
  });
  final bool vivid;
  final VoidCallback onBack;
  final ValueChanged<HealthWorkout> onChoose;
  @override
  State<HealthLibraryWidget> createState() => _HealthLibraryWidgetState();
}

final class _HealthLibraryWidgetState extends State<HealthLibraryWidget> {
  ActivityCategory? category;
  bool? speed;
  bool searching = false;
  String query = '';
  void clear() {
    FocusScope.of(context).unfocus();
    setState(() {
      category = null;
      speed = null;
      searching = false;
      query = '';
    });
  }

  bool matches(HealthWorkout workout) =>
      (category == null || category == workout.category) &&
      (speed == null || speed == workout.speed) &&
      normalizeGalleryQuery(
        '${workout.english} ${workout.portuguese}',
      ).contains(normalizeGalleryQuery(query).trim());

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final vivid = widget.vivid;
    final featured = [
      if (searching) HealthWorkout.outdoor,
      ...HealthWorkout.featured,
    ].where(matches).toList();
    final outdoor = !searching && matches(HealthWorkout.outdoor);
    final filtered = searching || category != null || speed != null;
    final goals = [
      for (final fast in [false, true])
        HealthChoiceWidget(
          fast ? copy('Speed', 'Velocidade') : copy('Endurance', 'Resistência'),
          speed == fast,
          () => setState(() => speed = speed == fast ? null : fast),
          square: true,
          icon: vivid ? (fast ? BaseIconData.flame : BaseIconData.heart) : null,
        ),
    ];
    return BaseScaffoldWidget(
      header: HealthActivityHeaderWidget(
        title: copy('Workout library', 'Biblioteca de treinos'),
        onBack: widget.onBack,
        search: true,
        action: () => setState(() {
          searching = !searching;
          query = '';
        }),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (searching)
              TextField(
                key: const ValueKey('health/workout-search'),
                autofocus: true,
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  labelText: copy('Search workouts', 'Buscar treinos'),
                ),
              ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                HealthChoiceWidget(
                  copy('All', 'Todos'),
                  category == null,
                  () => setState(() => category = null),
                ),
                for (final option in ActivityCategory.all)
                  HealthChoiceWidget(
                    copy(option.english, option.portuguese),
                    category == option,
                    () => setState(() => category = option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (outdoor)
              HealthRunnerWidget(
                onPressed: () => widget.onChoose(HealthWorkout.outdoor),
              ),
            const SizedBox(height: 8),
            HealthReportTitleWidget(
              copy('Goals', 'Objetivos'),
              vivid,
              BaseIconData.target,
            ),
            if (stacked(context))
              ...goals
            else
              Row(
                children: [
                  Expanded(child: goals.first),
                  const SizedBox(width: 8),
                  Expanded(child: goals.last),
                ],
              ),
            const SizedBox(height: 10),
            HealthReportTitleWidget(
              searching
                  ? copy('Workouts', 'Treinos')
                  : copy('Featured workouts', 'Treinos em destaque'),
              vivid,
              BaseIconData.fitness,
            ),
            if (featured.isEmpty)
              HealthTextWidget(
                copy(
                  'No matching featured workouts.',
                  'Nenhum destaque para estes filtros.',
                ),
                secondary: true,
              ),
            for (final workout in featured) ...[
              if (workout != featured.first)
                const Divider(height: 1, indent: 56),
              HealthActivityRowWidget(
                title: copy(workout.english, workout.portuguese),
                subtitle: workout.details(copy),
                vivid: vivid,
                icon: workout.speed
                    ? BaseIconData.flame
                    : workout.category is MobilityCategory
                    ? BaseIconData.heart
                    : BaseIconData.fitness,
                onTap: () => widget.onChoose(workout),
              ),
            ],
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
        child: HealthActionWidget(
          filtered
              ? copy('Clear filters', 'Limpar filtros')
              : copy('View all workouts', 'Ver todos os treinos'),
          filtered ? clear : () => setState(() => searching = true),
        ),
      ),
    );
  }
}

final class HealthActivityRowWidget extends StatelessWidget {
  const HealthActivityRowWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.vivid,
    required this.icon,
    required this.onTap,
    this.progress,
  });
  final String title, subtitle;
  final bool vivid;
  final BaseIconData icon;
  final VoidCallback onTap;
  final double? progress;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final ratio = progress;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: ratio == null ? 67 : 91),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: palette.surface,
                child: HealthSportIconWidget(icon, vivid: vivid),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HealthTextWidget(title),
                    const SizedBox(height: 3),
                    HealthTextWidget(subtitle, size: 14, secondary: true),
                    if (ratio != null) ...[
                      const SizedBox(height: 8),
                      ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: ratio,
                          color: palette.nutrients.first,
                          backgroundColor: palette.track,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (ratio != null)
                HealthTextWidget('${(100 * ratio).round()}%', heavy: true),
              BaseIconWidget(
                BaseIconData.following,
                size: 19,
                color: palette.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class HealthWorkoutSheetWidget extends StatefulWidget {
  const HealthWorkoutSheetWidget({
    super.key,
    required this.workout,
    required this.history,
  });
  final HealthWorkout workout;
  final ActivityHistory history;
  @override
  State<HealthWorkoutSheetWidget> createState() =>
      _HealthWorkoutSheetWidgetState();
}

final class _HealthWorkoutSheetWidgetState
    extends State<HealthWorkoutSheetWidget> {
  bool closed = false;
  void finish(bool confirmed) {
    if (closed) return;
    closed = true;
    Navigator.pop(context, confirmed);
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final history = widget.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthTextWidget(
          copy(widget.workout.english, widget.workout.portuguese),
          size: 24,
          heavy: true,
        ),
        const SizedBox(height: 10),
        HealthTextWidget(widget.workout.details(copy)),
        HealthTextWidget(
          MaterialLocalizations.of(context).formatFullDate(history.selected),
        ),
        const SizedBox(height: 12),
        HealthTextWidget(
          copy(
            'Demo only. No sensors or tracking.',
            'Demonstração sem sensores ou monitoramento.',
          ),
          secondary: true,
        ),
        const SizedBox(height: 20),
        if (history.recorded)
          HealthTextWidget(
            copy('Day already counted', 'Dia já registrado'),
            heavy: true,
          )
        else
          HealthActionWidget(
            copy('Confirm activity', 'Confirmar atividade'),
            () => finish(true),
            primary: true,
            key: const ValueKey('health/confirm-activity'),
          ),
        const SizedBox(height: 8),
        HealthActionWidget(copy.cancel, () => finish(false)),
      ],
    );
  }
}
