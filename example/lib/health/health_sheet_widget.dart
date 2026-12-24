part of 'health_flow_widget.dart';

final class HealthNoticeWidget extends StatelessWidget {
  const HealthNoticeWidget({
    super.key,
    required this.title,
    this.manual = false,
  });
  final bool manual;
  final String title;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthTextWidget(title, size: 24, heavy: true),
        const SizedBox(height: 16),
        HealthTextWidget(copy.unavailable, secondary: true),
        if (manual)
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(copy('Manual entry', 'Registro manual')),
          ),
        const SizedBox(height: 20),
        HealthActionWidget(
          MaterialLocalizations.of(context).closeButtonLabel,
          () => Navigator.pop(context),
        ),
      ],
    );
  }
}

final class HealthDateWidget extends StatelessWidget {
  const HealthDateWidget({super.key, required this.day});
  final DateTime day;
  @override
  Widget build(BuildContext context) {
    final today = HealthSession.today;
    final copy = HealthCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CalendarDatePicker(
          initialDate: day,
          firstDate: DateTime(today.year - 1),
          lastDate: DateTime(today.year + 1, 12, 31),
          onDateChanged: (value) => Navigator.pop(context, value),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            if (day.isAfter(DateTime(today.year - 1)))
              TextButton(
                key: const ValueKey('health/previous'),
                onPressed: () => Navigator.pop(
                  context,
                  DateTime(day.year, day.month, day.day - 1),
                ),
                child: Text(copy('Previous day', 'Dia anterior')),
              ),
            TextButton(
              key: const ValueKey('health/today'),
              onPressed: () => Navigator.pop(context, today),
              child: Text(copy.today),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(copy.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

final class HealthActionsWidget extends StatelessWidget {
  const HealthActionsWidget({super.key, required this.vivid});
  final bool vivid;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final options = [
      (
        BaseIconData.camera,
        const PhotoMethod(),
        copy('Photo or barcode', 'Foto ou código de barras'),
        copy('How the demo works', 'Como funciona a demonstração'),
      ),
      (
        BaseIconData.microphone,
        const VoiceMethod(),
        copy('Text or voice', 'Texto ou voz'),
        copy('Explore logging options', 'Ver opções de registro'),
      ),
      (
        BaseIconData.star,
        const FavoritesMethod(),
        copy.favorites,
        copy('View sample foods', 'Ver alimentos de exemplo'),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthTextWidget(copy.add, size: 24, heavy: true),
        const SizedBox(height: 10),
        for (final (index, option) in options.indexed) ...[
          if (index != 0) const Divider(indent: 56, height: 1),
          HealthRowWidget(
            option.$3,
            option.$4,
            option.$1,
            key: ValueKey('health/action/$index'),
            vivid: vivid,
            onTap: () => Navigator.pop<LoggingMethod>(context, option.$2),
          ),
        ],
        const SizedBox(height: 16),
        HealthActionWidget(copy.cancel, () => Navigator.pop(context)),
      ],
    );
  }
}

final class HealthEditorWidget extends StatefulWidget {
  const HealthEditorWidget({
    super.key,
    required this.session,
    required this.initial,
    required this.adding,
    required this.onBrowse,
  });
  final HealthSession session;
  final Meal initial;
  final bool adding;
  final ValueChanged<Meal> onBrowse;
  @override
  State<HealthEditorWidget> createState() => _HealthEditorWidgetState();
}

final class _HealthEditorWidgetState extends State<HealthEditorWidget> {
  late Journal draft = widget.session.journal;
  late Meal meal = widget.initial;
  Food? selection;
  bool submitted = false;
  void save() {
    if (submitted) return;
    submitted = true;
    final food = selection;
    Navigator.pop(
      context,
      food == null
          ? draft
          : draft.add(Entry(widget.session.day, meal, food, food.quantity)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final items = draft.items(widget.session.day, meal);
    final valid = widget.adding
        ? selection != null
        : draft != widget.session.journal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthTextWidget(
          widget.adding ? copy.favorites : copy(meal.english, meal.portuguese),
          size: 24,
          heavy: true,
        ),
        const SizedBox(height: 12),
        if (widget.adding) ...[
          Wrap(
            spacing: 8,
            children: [
              for (final option in HealthSession.meals)
                Semantics(
                  selected: meal == option,
                  inMutuallyExclusiveGroup: true,
                  child: BasePressButtonWidget(
                    style: FilledButton.styleFrom(
                      animationDuration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : BaseMotion.short.duration,
                      backgroundColor: meal == option
                          ? palette.ink
                          : palette.surface,
                      foregroundColor: meal == option
                          ? palette.onAction
                          : palette.ink,
                    ),
                    onPressed: () => setState(() => meal = option),
                    child: Text(copy(option.english, option.portuguese)),
                  ),
                ),
            ],
          ),
          for (final (index, food) in HealthSession.foods.indexed)
            Semantics(
              selected: selection == food,
              inMutuallyExclusiveGroup: true,
              checked: selection == food,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : BaseMotion.short.duration,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selection == food
                      ? palette.surface
                      : Colors.transparent,
                ),
                child: ListTile(
                  key: ValueKey('health/food/$index'),
                  title: HealthTextWidget(copy.food(food)),
                  subtitle: HealthTextWidget(
                    copy.energy(food.nutrition.calories),
                    size: 14,
                    secondary: true,
                  ),
                  trailing: BaseIconWidget(
                    selection == food
                        ? BaseIconData.circleCheckFilled
                        : BaseIconData.circle,
                    color: selection == food
                        ? palette.action
                        : palette.secondary,
                  ),
                  onTap: () => setState(() => selection = food),
                ),
              ),
            ),
          TextButton(
            key: const ValueKey('health/browse'),
            onPressed: () {
              if (submitted) return;
              submitted = true;
              Navigator.pop(context);
              widget.onBrowse(meal);
            },
            child: Text(
              copy('Browse and adjust portions', 'Buscar e ajustar porções'),
            ),
          ),
        ] else ...[
          for (final (index, item) in items.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: HealthTextWidget(copy.food(item.food)),
              subtitle: HealthTextWidget(
                '${copy.decimal(item.amount)} ${copy.unit(item.food.unit, item.amount)} · ${copy.energy(item.value.calories)}',
                secondary: true,
                size: 14,
              ),
              trailing: IconButton(
                key: ValueKey('health/remove/$index'),
                tooltip: '${copy("Remove", "Remover")} ${copy.food(item.food)}',
                icon: const BaseIconWidget(BaseIconData.trashCanFilled),
                onPressed: () => setState(() => draft = draft.move(item, null)),
              ),
            ),
          if (items.isEmpty)
            HealthTextWidget(
              copy('No foods', 'Nenhum alimento'),
              secondary: true,
            ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: HealthTextWidget(
              copy.energy(draft.total(widget.session.day, meal).calories),
              heavy: true,
              size: 22,
            ),
          ),
        ],
        const SizedBox(height: 16),
        HealthActionWidget(
          widget.adding ? copy.add : copy('Save', 'Salvar'),
          valid ? save : null,
          key: const ValueKey('health/save'),
          primary: true,
        ),
        const SizedBox(height: 8),
        HealthActionWidget(
          copy.cancel,
          () => Navigator.pop(context),
          key: const ValueKey('health/cancel'),
        ),
      ],
    );
  }
}
