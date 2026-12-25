part of 'coral_flow_widget.dart';

final class CoralDockWidget extends StatelessWidget {
  const CoralDockWidget({
    super.key,
    required this.analysis,
    required this.go,
    required this.add,
    required this.saved,
  });
  final bool analysis;
  final ValueChanged<CoralStage> go;
  final VoidCallback add, saved;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = CoralColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              for (final (index, (icon, title, action))
                  in <(BaseIconData, String, VoidCallback)>[
                    (
                      BaseIconData.menu,
                      copy('Diary', 'Diário'),
                      () => go(const CoralDiary()),
                    ),
                    (
                      BaseIconData.chart,
                      copy.analysis,
                      () => go(const CoralSummary()),
                    ),
                    (BaseIconData.plus, copy.add, add),
                    (
                      BaseIconData.bookmark,
                      CoralFilter.saved.label(copy),
                      saved,
                    ),
                    (
                      BaseIconData.person,
                      copy('Profile', 'Perfil'),
                      () => go(const CoralGoal()),
                    ),
                  ].indexed)
                Expanded(
                  child: Center(
                    child: index == 2
                        ? ControlWidget(
                            icon,
                            title,
                            action,
                            background: colors.primary,
                            color: CoralColors.onAction,
                            size: 32,
                            diameter: 48,
                          )
                        : TapWidget(
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BaseIconWidget(
                                  icon,
                                  size: 24,
                                  color: index == (analysis ? 1 : 0)
                                      ? colors.accent
                                      : Palette.of(context).sub,
                                ),
                                const SizedBox(height: 3),
                                LabelWidget(
                                  title,
                                  size: 12,
                                  center: true,
                                  color: index == (analysis ? 1 : 0)
                                      ? colors.accent
                                      : Palette.of(context).sub,
                                ),
                              ],
                            ),
                            action,
                            key: ValueKey('coral/tab/$index'),
                            selected: index == (analysis ? 1 : 0),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

final class CoralDiaryWidget extends StatefulWidget {
  const CoralDiaryWidget({
    super.key,
    required this.session,
    required this.summary,
    required this.back,
    required this.onChanged,
    required this.calendar,
    required this.actions,
    required this.search,
    required this.dock,
    required this.anchors,
    required this.reveal,
  });
  final CoralSession session;
  final bool summary;
  final VoidCallback back, calendar;
  final ValueChanged<CoralSession> onChanged;
  final Future<bool> Function(Entry) actions;
  final ValueChanged<Meal> search, reveal;
  final List<GlobalKey> anchors;
  final CoralDockWidget dock;

  @override
  State<CoralDiaryWidget> createState() => _CoralDiaryWidgetState();
}

final class _CoralDiaryWidgetState extends State<CoralDiaryWidget>
    with SingleTickerProviderStateMixin {
  late final _CoralDrag drag;

  @override
  void initState() {
    super.initState();
    drag = _CoralDrag(this, widget.anchors);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) drag.stop();
  }

  @override
  void didUpdateWidget(CoralDiaryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.day != widget.session.day ||
        oldWidget.session.journal != widget.session.journal) {
      drag.stop();
    }
  }

  @override
  void dispose() {
    drag.dispose();
    super.dispose();
  }

  void transfer(Entry entry, Meal target) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final session = widget.session;
    final next = session.move(entry, target);
    if (!identical(session, next)) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = CoralColors.of(context);
    final session = widget.session;
    final summary = widget.summary;
    final dock = widget.dock;
    final day = session.day;
    final date = day == CoralSession.today ? copy.today : copy.date(day);
    final totals = session.totals();
    final energy = copy.integer(totals.calories.round());
    final items = session.journal.items(day);
    final meals = items.map((item) => item.meal).toSet().length;
    final grams = totals.nutrients?.grams;
    final count = items.length;
    final mealUnit = meals == 1
        ? copy('meal', 'refeição')
        : copy('meals', 'refeições');
    final foodUnit = count == 1
        ? copy('food', 'alimento')
        : copy('foods', 'alimentos');
    final showEnergy =
        summary || session.visible.contains(CoralMetric.calories);
    final showMacros = summary || session.visible.contains(CoralMetric.macros);
    final selected = summary ? null : CoralColors.onAction;
    final material = MaterialLocalizations.of(context);
    final page = BaseScaffoldWidget(
      controller: summary ? null : drag.controller,
      header: summary
          ? CoralHeaderWidget(
              copy('Summary', 'Resumo'),
              widget.back,
              calendar: widget.calendar,
            )
          : ColoredBox(
              color: colors.primary,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                child: Row(
                  children: [
                    ControlWidget(
                      BaseIconData.calendar,
                      copy.calendar,
                      widget.calendar,
                      color: selected,
                    ),
                    const Spacer(),
                    ControlWidget(
                      BaseIconData.previous,
                      copy('Previous day', 'Dia anterior'),
                      () => widget.onChanged(
                        session.update(date: DateUtils.addDaysToDate(day, -1)),
                      ),
                      color: selected,
                      key: const ValueKey('coral/previous'),
                    ),
                    Flexible(
                      flex: 5,
                      child: Semantics(
                        label: material.formatFullDate(day),
                        child: TapWidget(
                          HealthTextWidget(
                            date,
                            size: 18,
                            heavy: true,
                            color: selected,
                            center: true,
                          ),
                          widget.calendar,
                        ),
                      ),
                    ),
                    ControlWidget(
                      BaseIconData.following,
                      copy('Next day', 'Próximo dia'),
                      () => widget.onChanged(
                        session.update(date: DateUtils.addDaysToDate(day, 1)),
                      ),
                      color: selected,
                      key: const ValueKey('coral/next'),
                    ),
                    const Spacer(),
                    ControlWidget(
                      BaseIconData.search,
                      copy.search,
                      () => widget.search(const Snacks()),
                      color: selected,
                    ),
                  ],
                ),
              ),
            ),
      footer: dock,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary) ...[
              const SizedBox(height: 10),
              HealthTextWidget(date, secondary: true),
              const SizedBox(height: 6),
              HealthTextWidget('$energy kcal', size: 40, heavy: true),
              const SizedBox(height: 6),
              HealthTextWidget(
                '$meals $mealUnit · $count $foodUnit',
                secondary: true,
              ),
              const SizedBox(height: 21),
            ] else
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (showEnergy)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: HealthTextWidget(
                            energy,
                            size: 32,
                            heavy: true,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const HealthTextWidget('kcal', secondary: true),
                      ],
                    )
                  else
                    LabelWidget(copy('Diary', 'Diário'), size: 20),
                  TapWidget(
                    LabelWidget(
                      copy('View summary', 'Ver resumo'),
                      size: 15,
                      color: colors.accent,
                    ),
                    () => dock.go(const CoralSummary()),
                    key: const ValueKey('coral/summary'),
                  ),
                ],
              ),
            if (showMacros) ...[
              const SizedBox(height: 6),
              if (grams == null)
                HealthTextWidget(
                  copy('Incomplete macros', 'Macros incompletos'),
                  secondary: true,
                )
              else
                CoralNutrientsWidget(values: grams),
              const SizedBox(height: 13),
            ],
            if (summary) ...[
              const SizedBox(height: 19),
              HealthTextWidget(
                copy('Calories by meal', 'Calorias por refeição'),
                heavy: true,
                size: 22,
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                HealthTextWidget(
                  copy('No foods logged', 'Nenhum alimento registrado'),
                  secondary: true,
                ),
              for (final meal in CoralSession.meals)
                if (session.journal.items(day, meal).isNotEmpty) ...[
                  TapWidget(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          CoralArtWidget(
                            session.journal.items(day, meal).first.food,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: LabelWidget(mealName(copy, meal))),
                          Flexible(
                            child: LabelWidget(
                              '${copy.integer(session.totals(meal).calories.round())} kcal',
                            ),
                          ),
                        ],
                      ),
                    ),
                    () => widget.reveal(meal),
                  ),
                  const Divider(height: 1),
                ],
              if (totals.shares.isNotEmpty) ...[
                const SizedBox(height: 32),
                HealthTextWidget(
                  copy('Energy distribution', 'Distribuição de energia'),
                  size: 22,
                  heavy: true,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      for (final (index, value) in totals.shares.indexed)
                        if ((value * 100).round() > 0)
                          Expanded(
                            flex: (value * 100).round(),
                            child: Container(
                              height: 16,
                              color: colors.nutrients[index],
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CoralNutrientsWidget(values: totals.shares, percent: true),
              ],
            ] else ...[
              for (final (index, meal) in CoralSession.meals.indexed)
                CoralMealWidget._(
                  key: widget.anchors[index],
                  meal: meal,
                  session: session,
                  actions: widget.actions,
                  add: () => widget.search(meal),
                  drag: drag,
                  transfer: transfer,
                ),
              for (final metric in const [
                CoralMetric.water,
                CoralMetric.weight,
              ])
                if (session.visible.contains(metric))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: HealthTextWidget(
                      '${metric.label(copy)} · ${copy("No records", "Sem registros")}',
                      secondary: true,
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
    if (summary) return page;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: colors.primary,
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: page,
          ),
        ),
      ),
    );
  }
}

final class CoralNutrientsWidget extends StatelessWidget {
  const CoralNutrientsWidget({
    super.key,
    required this.values,
    this.percent = false,
    this.portion = false,
  });
  final List<double> values;
  final bool percent, portion;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = CoralColors.of(context);
    final reverse = percent || portion;
    final compact = narrow(context);
    final labels = compact
        ? [
            copy('Carbs', 'Carb.'),
            copy('Protein', 'Prot.'),
            copy('Fat', 'Gord.'),
          ]
        : copy.labels;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, value) in values.indexed)
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: reverse ? 0 : 8),
              child: Column(
                crossAxisAlignment: reverse
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (!reverse)
                    LabelWidget(
                      labels[index],
                      size: 13,
                      color: Palette.of(context).sub,
                    ),
                  const SizedBox(height: 4),
                  HealthTextWidget(
                    '${copy.number(value)}${percent ? "%" : " g"}',
                    size: reverse ? 20 : 18,
                    heavy: true,
                    center: reverse,
                  ),
                  const SizedBox(height: 6),
                  if (reverse)
                    LabelWidget(
                      labels[index],
                      size: 13,
                      center: true,
                      bold: false,
                      color: Palette.of(context).sub,
                    )
                  else
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: colors.nutrients[index],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

final class CoralMealWidget extends StatelessWidget {
  const CoralMealWidget._({
    super.key,
    required this.meal,
    required this.session,
    required this.actions,
    required this.add,
    required _CoralDrag drag,
    required this.transfer,
  }) : _drag = drag;
  final Meal meal;
  final CoralSession session;
  final Future<bool> Function(Entry) actions;
  final _CoralDrag _drag;
  final void Function(Entry, Meal) transfer;
  final VoidCallback add;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = CoralColors.of(context);
    final drag = _drag;
    final entries = session.journal.items(session.day, meal);
    final total = session.totals(meal);
    final grams = total.nutrients?.grams;
    final energy = session.visible.contains(CoralMetric.calories);
    final title = mealName(copy, meal);
    final index = CoralSession.meals.indexOf(meal);
    return ValueListenableBuilder<Meal?>(
      valueListenable: drag.destination,
      builder: (context, target, child) => AnimatedContainer(
        duration: motion(context),
        color: target == meal ? colors.tint : Colors.transparent,
        padding: const EdgeInsets.only(bottom: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: HealthTextWidget(title, size: 19, heavy: true),
                ),
                if (energy)
                  Flexible(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LabelWidget(
                        '${copy.integer(total.calories.round())} kcal',
                        size: 15,
                      ),
                    ),
                  ),
                ControlWidget(
                  BaseIconData.plus,
                  '${copy.add} · $title',
                  add,
                  key: ValueKey('coral/add/$index'),
                  diameter: 34,
                  color: colors.accent,
                  background: colors.tint,
                ),
              ],
            ),
            if (entries.isNotEmpty &&
                session.visible.contains(CoralMetric.macros))
              HealthTextWidget(
                grams == null
                    ? copy('Incomplete macros', 'Macros incompletos')
                    : '${copy.number(grams[0])} g carb.    ${copy.number(grams[1])} g prot.    ${copy.number(grams[2])} g ${copy("fat", "gord.")}',
                secondary: true,
                size: 13,
              ),
            for (final (position, entry) in entries.indexed)
              Listener(
                key: ObjectKey(entry),
                onPointerDown: (event) => drag.down(entry, event),
                onPointerMove: drag.move,
                onPointerCancel: drag.cancel,
                onPointerUp: (event) => drag.release(event, transfer),
                child: LongPressDraggable<Entry>(
                  data: entry,
                  maxSimultaneousDrags: 1,
                  onDragStarted: () => drag.start(entry),
                  hapticFeedbackOnStart: false,
                  feedback: Material(
                    color: colors.tint,
                    borderRadius: BorderRadius.circular(15),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CoralArtWidget(entry.food, size: 45),
                    ),
                  ),
                  child: _CoralEntryButtonWidget(
                    key: ValueKey('coral/item/$index/$position'),
                    label: '${copy.more} · ${foodName(copy, entry.food)}',
                    showOptions: () => actions(entry),
                    child: Row(
                      children: [
                        CoralArtWidget(entry.food, size: 30),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LabelWidget(foodName(copy, entry.food), size: 15),
                              HealthTextWidget(
                                foodAmount(copy, entry.food, entry.amount),
                                secondary: true,
                                size: 13,
                              ),
                            ],
                          ),
                        ),
                        if (energy)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 76),
                            child: LabelWidget(
                              copy.integer(entry.value.calories.round()),
                              size: 15,
                            ),
                          ),
                        const SizedBox(width: 12),
                        BaseIconWidget(
                          BaseIconData.grab,
                          size: 23,
                          color: Palette.of(context).sub,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _CoralEntryButtonWidget extends StatefulWidget {
  const _CoralEntryButtonWidget({
    super.key,
    required this.child,
    required this.label,
    required this.showOptions,
  });

  final Widget child;
  final String label;
  final Future<bool> Function() showOptions;

  @override
  State<_CoralEntryButtonWidget> createState() =>
      _CoralEntryButtonWidgetState();
}

final class _CoralEntryButtonWidgetState
    extends State<_CoralEntryButtonWidget> {
  final trigger = FocusNode();

  Future<void> open() async {
    trigger.requestFocus();
    final cancelled = await widget.showOptions();
    if (!mounted || !cancelled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        trigger.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    trigger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: widget.label,
      child: BasePressButtonWidget(
        focusNode: trigger,
        onPressed: open,
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          foregroundColor: Palette.of(context).ink,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: widget.child,
      ),
    ),
  );
}
