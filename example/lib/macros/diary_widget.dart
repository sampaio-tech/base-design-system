part of 'macros_flow_widget.dart';

typedef MoveEntry = void Function(Entry, Meal?);

final class DiaryWidget extends StatelessWidget {
  const DiaryWidget({
    super.key,
    required this.day,
    required this.today,
    required this.footer,
    required this.targets,
    required this.journal,
    required this.showSnacks,
    required this.onAdd,
    required this.onMove,
    required this.onDay,
    required this.onMenu,
    required this.onCalendar,
    required this.onDetails,
  });
  final DateTime day, today;
  final Widget footer;
  final Targets targets;
  final Journal journal;
  final bool showSnacks;
  final ValueChanged<Meal> onAdd;
  final MoveEntry onMove;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onMenu, onCalendar, onDetails;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final total = journal.total(day);
    return BaseScaffoldWidget(
      header: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 9, 0),
        child: Row(
          children: [
            Expanded(
              child: TapWidget(
                Row(
                  children: [
                    const BaseIconWidget(BaseIconData.calendar, size: 22),
                    const SizedBox(width: 10),
                    Flexible(
                      child: LabelWidget(
                        day == today ? copy.today : copy.date(day),
                        size: day == today ? 25 : 17,
                      ),
                    ),
                    const BaseIconWidget(BaseIconData.chevronDown, size: 29),
                  ],
                ),
                onCalendar,
                label: copy.calendar,
              ),
            ),
            ControlWidget(
              BaseIconData.previous,
              copy('Previous day', 'Dia anterior'),
              () => onDay(DateTime(day.year, day.month, day.day - 1)),
              size: 35,
            ),
            ControlWidget(
              BaseIconData.following,
              copy('Next day', 'Próximo dia'),
              () => onDay(DateTime(day.year, day.month, day.day + 1)),
              size: 35,
            ),
            const SizedBox(width: 10),
            ControlWidget(BaseIconData.overflow, copy.options, onMenu),
          ],
        ),
      ),
      footer: footer,
      content: Column(
        children: [
          SummaryWidget(total, targets, onDetails),
          for (final (index, meal) in Meal.all.indexed)
            if (showSnacks ||
                meal is! Snacks ||
                journal.items(day, meal).isNotEmpty) ...[
              MealWidget(
                key: ValueKey(meal),
                meal: meal,
                entries: journal.items(day, meal).toList(),
                total: journal.total(day, meal),
                target: targets.portions[index],
                onAdd: () => onAdd(meal),
                onMove: onMove,
                compact: journal.items(day).isNotEmpty,
              ),
              if (index < 3) const RuleWidget(start: 20, end: 20),
            ],
        ],
      ),
    );
  }
}

final class SummaryWidget extends StatelessWidget {
  const SummaryWidget(this.total, this.targets, this.onDetails, {super.key});
  final Nutrition total;
  final Targets targets;
  final VoidCallback onDetails;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        LabelWidget(
                          '${total.calories.round()}',
                          size: 40,
                          key: const ValueKey('daily-energy'),
                        ),
                        LabelWidget(
                          '${copy.ofTotal} ${copy.integer(targets.calories)} kcal',
                          size: 17,
                          bold: false,
                          color: colors.sub,
                        ),
                      ],
                    ),
                  ),
                  TapWidget(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LabelWidget(copy('Details', 'Detalhes'), size: 15),
                        const BaseIconWidget(BaseIconData.following, size: 26),
                      ],
                    ),
                    onDetails,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProgressWidget(
                total.calories / targets.calories,
                colors.ink,
                colors.divider,
                9,
              ),
              const SizedBox(height: 19),
              Wrap(
                spacing: 12,
                runSpacing: 14,
                children: [
                  for (final (index, label) in copy.labels.indexed)
                    FractionallySizedBox(
                      widthFactor: narrow(context) ? 1 : .308,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              DotWidget(index),
                              const SizedBox(width: 6),
                              Expanded(child: LabelWidget(label, size: 13)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 5,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              LabelWidget(
                                '${total.grams[index].round()}',
                                size: 21,
                                key: ValueKey('daily-$index'),
                              ),
                              LabelWidget(
                                '/ ${targets.grams[index]} g',
                                size: 14,
                                bold: false,
                                color: colors.sub,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ProgressWidget(
                            total.grams[index] / max(1, targets.grams[index]),
                            colors.macros[index],
                            colors.tracks[index],
                            7,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const RuleWidget(thick: true),
      ],
    );
  }
}

final class ProgressWidget extends StatelessWidget {
  const ProgressWidget(
    this.value,
    this.color,
    this.background,
    this.height, {
    super.key,
  });
  final double value, height;
  final Color color, background;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Container(
      height: height,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: AnimatedContainer(
        duration: motion(context),
        width: value == 0 ? 0 : max(5, box.maxWidth * value.clamp(0, 1)),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    ),
  );
}

final class MealWidget extends StatelessWidget {
  const MealWidget({
    super.key,
    required this.meal,
    required this.entries,
    required this.total,
    required this.target,
    required this.onAdd,
    required this.onMove,
    required this.compact,
  });
  final Meal meal;
  final List<Entry> entries;
  final Nutrition total;
  final int target;
  final VoidCallback onAdd;
  final MoveEntry onMove;
  final bool compact;
  Future<void> options(BuildContext context) async {
    final copy = Copy.of(context);
    final result = await choose(context, copy.meal(meal), [
      option(copy.addFood, icon: BaseIconData.plus),
      option(copy.analysis, icon: BaseIconData.chart),
      for (final entry in entries)
        option(entry.food.name, spot: entry.food.icon),
    ]);
    if (!context.mounted || result == null) return;
    if (result == 0) {
      onAdd();
    } else if (result == 1) {
      await message(context, copy.meal(meal), copy.summary(total));
    } else {
      await entryOptions(context, entries[result - 2], onMove);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final name = copy.meal(meal);
    return DragTarget<Entry>(
      onWillAcceptWithDetails: (details) => details.data.meal != meal,
      onAcceptWithDetails: (details) => onMove(details.data, meal),
      builder: (context, candidates, rejected) => AnimatedContainer(
        duration: motion(context),
        color: candidates.isEmpty ? Colors.transparent : colors.soft,
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: compact ? 16 : 32,
        ),
        child: Column(
          children: [
            Row(
              children: [
                SpotWidget(meal.icon, size: 51),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelWidget(name, size: 19),
                      const SizedBox(height: 6),
                      LabelWidget(
                        '${total.calories.round()} ${copy.ofTotal} $target kcal',
                        size: 14,
                        bold: false,
                        color: colors.sub,
                        key: ValueKey('energy-${meal.english}'),
                      ),
                    ],
                  ),
                ),
                ControlWidget(
                  BaseIconData.overflow,
                  '${copy.more} · $name',
                  () => options(context),
                ),
                const SizedBox(width: 8),
                AddWidget(
                  '${copy.addFood} · $name',
                  onAdd,
                  key: ValueKey('add-${meal.english}'),
                ),
              ],
            ),
            if (entries.isNotEmpty) ...[
              const SizedBox(height: 17),
              ShareWidget(total),
              const SizedBox(height: 9),
              for (final entry in entries)
                EntryWidget(entry, onMove, key: ObjectKey(entry)),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

final class ShareWidget extends StatelessWidget {
  const ShareWidget(this.total, {super.key});
  final Nutrition total;
  @override
  Widget build(BuildContext context) {
    final colors = Palette.of(context);
    final copy = Copy.of(context);
    return Semantics(
      label: copy.summary(total),
      child: Row(
        children: [
          for (final (index, energy) in total.energy.indexed)
            if (energy > 0)
              Expanded(
                flex: max(1, (energy * 100).round()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: colors.macros[index],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

Future<void> entryOptions(
  BuildContext context,
  Entry entry,
  MoveEntry onMove,
) async {
  final copy = Copy.of(context);
  final destinations = Meal.all.where((meal) => meal != entry.meal).toList();
  final result = await choose(context, entry.food.name, [
    for (final meal in destinations)
      option('${copy.move} ${copy.meal(meal)}', spot: meal.icon),
    option(copy.remove, icon: BaseIconData.trashCanFilled),
  ]);
  if (context.mounted && result != null) {
    onMove(entry, result == destinations.length ? null : destinations[result]);
  }
}

final class EntryWidget extends StatelessWidget {
  const EntryWidget(this.entry, this.onMove, {super.key});
  final Entry entry;
  final MoveEntry onMove;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final food = entry.food;
    return LongPressDraggable<Entry>(
      data: entry,
      hapticFeedbackOnStart: false,
      maxSimultaneousDrags: 1,
      feedback: Material(
        color: colors.fill,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SpotWidget(food.icon),
        ),
      ),
      childWhenDragging: const SizedBox(height: 76),
      child: Semantics(
        customSemanticsActions: {
          for (final meal in Meal.all)
            if (meal != entry.meal)
              CustomSemanticsAction(
                label: '${copy.move} ${copy.meal(meal)}',
              ): () =>
                  onMove(entry, meal),
          CustomSemanticsAction(label: copy.remove): () => onMove(entry, null),
        },
        child: TapWidget(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                SpotWidget(food.icon, size: 40),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: LabelWidget(food.name)),
                          LabelWidget('${entry.value.calories.round()} kcal'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          LabelWidget(
                            '${copy.number(entry.amount)} ${food.unit}',
                            bold: false,
                            size: 14,
                            color: colors.sub,
                          ),
                          GramsWidget(entry.value),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          () => entryOptions(context, entry, onMove),
        ),
      ),
    );
  }
}

final class GramsWidget extends StatelessWidget {
  const GramsWidget(this.nutrition, {super.key});
  final Nutrition nutrition;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Wrap(
      spacing: 20,
      runSpacing: 4,
      children: [
        for (final (index, value) in nutrition.grams.indexed)
          Semantics(
            label: copy.labels[index],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DotWidget(index),
                const SizedBox(width: 7),
                LabelWidget('${copy.number(value)} g', size: 13, bold: false),
              ],
            ),
          ),
      ],
    );
  }
}
