part of 'macros_flow_widget.dart';

final class TargetsWidget extends StatefulWidget {
  const TargetsWidget({
    super.key,
    required this.footer,
    required this.targets,
    required this.lower,
    required this.days,
    required this.onDays,
    required this.onCalories,
    required this.onSplit,
    required this.onOther,
    required this.mealIndex,
    required this.onMeal,
  });
  final Widget footer;
  final Targets targets;
  final bool lower;
  final Set<int> days;
  final ValueChanged<Set<int>> onDays;
  final VoidCallback onCalories, onOther, onMeal;
  final ValueChanged<bool> onSplit;
  final int mealIndex;
  @override
  State<TargetsWidget> createState() => _TargetsWidgetState();
}

final class _TargetsWidgetState extends State<TargetsWidget> {
  final scroll = ScrollController();
  Set<int> get days => widget.days;
  @override
  void initState() {
    super.initState();
    if (widget.lower) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> options() async {
    final copy = Copy.of(context);
    final index = await choose(context, copy('Goals', 'Metas'), [
      option(copy.goal, spot: Illustration.fire),
      option(copy.adjust, spot: Illustration.pie),
      option(copy.changeMeals, spot: Illustration.bowl),
    ]);
    if (mounted && index != null) {
      if (index == 0) {
        widget.onCalories();
      } else {
        widget.onSplit(index == 2);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final targets = widget.targets;
    final meal = Meal.all[widget.mealIndex];
    final compact = narrow(context) || MediaQuery.sizeOf(context).height < 790;
    final controls = Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 20),
            child: TapWidget(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LabelWidget(copy.usual, size: 18),
                  const BaseIconWidget(BaseIconData.chevronDown, size: 27),
                ],
              ),
              options,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 4,
          runSpacing: 6,
          children: [
            for (final (index, day) in copy.days.indexed)
              SizedBox(
                width: compact ? 78 : 48,
                child: TapWidget(
                  AnimatedContainer(
                    duration: motion(context),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: days.contains(index) ? colors.soft : colors.fill,
                    ),
                    constraints: const BoxConstraints(minHeight: 44),
                    child: LabelWidget(
                      day,
                      size: 14,
                      color: days.contains(index) ? colors.green : colors.sub,
                    ),
                  ),
                  () {
                    if (days.contains(index)) {
                      if (days.length > 1) {
                        widget.onDays(
                          Set.unmodifiable(days.difference({index})),
                        );
                      }
                    } else {
                      widget.onDays(Set.unmodifiable({...days, index}));
                    }
                  },
                  selected: days.contains(index),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
    final chart = RingWidget(
      targets.macros.map((item) => item.toDouble()).toList(),
      148,
      22,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: LabelWidget(copy.integer(targets.calories), size: 23),
              ),
            ),
            LabelWidget('kcal', size: 14, bold: false, color: colors.sub),
          ],
        ),
      ),
    );
    final legend = Column(
      children: [
        for (final (index, label) in copy.labels.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DotWidget(index),
                    const SizedBox(width: 9),
                    Expanded(child: LabelWidget(label, size: 15)),
                    LabelWidget('${targets.macros[index]}%', size: 16),
                  ],
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 17),
                  child: LabelWidget(
                    '${targets.grams[index]} g · ${copy.integer(targets.grams[index] * (index == 2 ? 9 : 4))} kcal',
                    size: 14,
                    bold: false,
                    color: colors.sub,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return BaseScaffoldWidget(
      controller: scroll,
      footer: widget.footer,
      header: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: LabelWidget(
                    copy('Goals', 'Metas'),
                    size: 29,
                    key: const ValueKey('goal-title'),
                  ),
                ),
                ControlWidget(BaseIconData.overflow, copy.more, options),
              ],
            ),
          ),
          if (!compact) controls,
          const RuleWidget(),
        ],
      ),
      content: Column(
        children: [
          if (compact) controls,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
            child: TapWidget(
              Row(
                children: [
                  const SpotWidget(Illustration.fire, size: 52),
                  const SizedBox(width: 17),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelWidget(
                          copy.goal,
                          bold: false,
                          color: colors.sub,
                          size: 15,
                        ),
                        const SizedBox(height: 4),
                        LabelWidget(
                          '${copy.integer(targets.calories)} kcal',
                          size: 25,
                        ),
                      ],
                    ),
                  ),
                  const BaseIconWidget(BaseIconData.following, size: 26),
                ],
              ),
              widget.onCalories,
            ),
          ),
          const RuleWidget(thick: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 31, 20, 41),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelWidget(
                  copy('Macronutrients', 'Macronutrientes'),
                  size: 24,
                ),
                const SizedBox(height: 16),
                if (compact) ...[
                  Center(child: chart),
                  legend,
                ] else
                  ListenableBuilder(
                    listenable: scroll,
                    builder: (context, child) {
                      final showTotals =
                          scroll.hasClients &&
                          scroll.position.hasContentDimensions &&
                          scroll.position.extentBefore > 150 &&
                          scroll.position.extentAfter < 56;
                      return Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Opacity(opacity: showTotals ? 0 : 1, child: child),
                          if (showTotals)
                            Row(
                              children: [
                                for (final (index, label)
                                    in copy.labels.indexed)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            DotWidget(index),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: LabelWidget(
                                                label,
                                                size: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        LabelWidget(
                                          '${targets.grams[index]} g',
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      );
                    },
                    child: Row(
                      children: [
                        chart,
                        const SizedBox(width: 22),
                        Expanded(child: legend),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const RuleWidget(),
                const SizedBox(height: 12),
                TapWidget(
                  Row(
                    children: [
                      Expanded(
                        child: LabelWidget(copy('Diet type', 'Tipo de dieta')),
                      ),
                      LabelWidget(
                        copy('Standard', 'Padrão'),
                        bold: false,
                        color: colors.sub,
                      ),
                      const BaseIconWidget(BaseIconData.following, size: 26),
                    ],
                  ),
                  () => widget.onSplit(false),
                ),
                const SizedBox(height: 14),
                ActionWidget(
                  copy.adjust,
                  () => widget.onSplit(false),
                  goal: true,
                ),
              ],
            ),
          ),
          const RuleWidget(thick: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: TapWidget(
              Row(
                children: [
                  const SpotWidget(Illustration.apple, size: 40),
                  const SizedBox(width: 17),
                  Expanded(child: LabelWidget(copy.other)),
                  const BaseIconWidget(BaseIconData.following, size: 26),
                ],
              ),
              widget.onOther,
            ),
          ),
          const RuleWidget(start: 20, end: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelWidget(copy.distribution, size: 22),
                const SizedBox(height: 17),
                TapWidget(
                  Row(
                    children: [
                      SpotWidget(meal.icon, size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: LabelWidget(copy.meal(meal), size: 17),
                                ),
                                LabelWidget(
                                  '${targets.portions[widget.mealIndex]} kcal',
                                  size: 17,
                                ),
                              ],
                            ),
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 26,
                              runSpacing: 6,
                              children: [
                                for (final (index, grams)
                                    in targets.grams.indexed)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DotWidget(index),
                                      const SizedBox(width: 7),
                                      LabelWidget(
                                        '${(grams * targets.meals[widget.mealIndex] / 100).round()} g',
                                        size: 15,
                                        bold: false,
                                        color: colors.sub,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  widget.onMeal,
                ),
                const SizedBox(height: 25),
                ActionWidget(
                  copy.changeMeals,
                  () => widget.onSplit(true),
                  goal: true,
                  key: const ValueKey('distribution'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class ProfileWidget extends StatelessWidget {
  const ProfileWidget({
    super.key,
    required this.footer,
    required this.weight,
    required this.water,
    required this.onWeight,
    required this.onWater,
  });
  final Widget footer;
  final double weight;
  final int water;
  final VoidCallback onWeight, onWater;
  @override
  Widget build(BuildContext context) {
    final colors = Palette.of(context);
    final copy = Copy.of(context);
    final about = copy(
      'Illustrative values only. No medical advice or account data.',
      'Valores ilustrativos. Sem recomendações médicas ou dados de conta.',
    );
    void explain() =>
        message(context, copy('Demo profile', 'Perfil de demonstração'), about);
    final metrics = [
      (Illustration.scale, copy.weight, '${copy.number(weight)} kg', onWeight),
      (
        Illustration.fire,
        copy('Basal metabolic rate (BMR)', 'Metabolismo basal (TMB)'),
        '${copy.integer(1911)} kcal',
        explain,
      ),
      (
        Illustration.tape,
        copy('Body mass index (BMI)', 'Índice de massa corporal (IMC)'),
        (weight / (1.65 * 1.65))
            .toStringAsFixed(2)
            .replaceAll('.', copy('.', ',')),
        explain,
      ),
      (
        Illustration.pie,
        copy('Body fat', 'Gordura corporal'),
        '',
        () => locked(context),
      ),
      (Illustration.water, copy.water, '${copy.integer(water)} ml', onWater),
    ];
    return BaseScaffoldWidget(
      footer: footer,
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Expanded(child: LabelWidget(copy('Profile', 'Perfil'), size: 29)),
            ControlWidget(
              BaseIconData.edit,
              copy.edit,
              () async {
                final result = await choose(context, copy.edit, [
                  option(copy.weight, spot: Illustration.scale),
                  option(copy.water, spot: Illustration.water),
                ]);
                if (!context.mounted) return;
                if (result == 0) onWeight();
                if (result == 1) onWater();
              },
              size: 21,
              background: colors.fill,
            ),
          ],
        ),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
            child: Row(
              children: [
                SpotWidget(
                  Illustration.person,
                  size: narrow(context) ? 45 : 80,
                ),
                for (final (label, value) in [
                  (copy('Height', 'Altura'), '165 cm'),
                  (copy('Sex', 'Sexo'), copy('Male', 'Homem')),
                  (copy('Age', 'Idade'), copy('25 years', '25 anos')),
                ])
                  Expanded(
                    child: Column(
                      children: [
                        LabelWidget(
                          label,
                          size: 14,
                          bold: false,
                          color: colors.sub,
                        ),
                        const SizedBox(height: 8),
                        LabelWidget(value, size: 17, center: true),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          for (final (label, value) in [
            (
              copy('Activity level', 'Nível de atividade'),
              copy('Moderate', 'Moderado'),
            ),
            (copy('Goal', 'Objetivo'), copy('Lose weight', 'Perder peso')),
          ]) ...[
            const RuleWidget(start: 20, end: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: TapWidget(
                Row(
                  children: [
                    Expanded(
                      child: LabelWidget(label, color: colors.sub, bold: false),
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: LabelWidget(value),
                      ),
                    ),
                    const BaseIconWidget(BaseIconData.following, size: 26),
                  ],
                ),
                explain,
              ),
            ),
          ],
          const RuleWidget(thick: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: LabelWidget(
              copy('Metrics and goals', 'Medidas e metas'),
              size: 24,
            ),
          ),
          for (final (icon, label, value, action) in metrics) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              child: TapWidget(
                Row(
                  children: [
                    SpotWidget(icon),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabelWidget(
                            label,
                            size: value.isEmpty ? 16 : 14,
                            bold: value.isEmpty,
                            color: value.isEmpty ? colors.ink : colors.sub,
                          ),
                          if (value.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            LabelWidget(value, size: 18),
                          ],
                        ],
                      ),
                    ),
                    if (value.isEmpty) ...[
                      const BaseIconWidget(BaseIconData.lock, size: 18),
                      LabelWidget('Plus', size: 14, color: colors.sub),
                    ],
                    const BaseIconWidget(BaseIconData.following, size: 26),
                  ],
                ),
                action,
              ),
            ),
            if (icon != Illustration.water)
              const RuleWidget(start: 82, end: 20),
          ],
        ],
      ),
    );
  }
}
