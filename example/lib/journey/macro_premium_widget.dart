part of 'journey_widget.dart';

final class MacroPremiumWidget extends StatelessWidget {
  const MacroPremiumWidget({
    super.key,
    required this.step,
    required this.plan,
    required this.photograph,
    required this.onSelect,
    required this.onClose,
    required this.onAdvance,
    required this.onRestore,
    required this.onTerms,
    required this.onPrivacy,
  });

  final JourneyStep step;
  final Subscription plan;
  final ImageProvider<Object>? photograph;
  final ValueChanged<Subscription> onSelect;
  final VoidCallback onClose, onAdvance, onRestore, onTerms, onPrivacy;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = MacroAppearance.theme(context);
    final colors = theme.colors;
    final benefits = step is Benefits;
    final trial = step is Trial;
    final annual = plan is Annual;
    final (title, action) = switch (step) {
      Benefits() => (copy.benefits, copy.comparePlans),
      Comparison() => (
        copy.premiumQuestion,
        annual ? copy.reviewTrial : copy.subscribe,
      ),
      Trial() => (copy.trial, copy.simulateTrial),
      _ => throw StateError('Expected a subscription step'),
    };
    final terms = (annual ? copy.disclaimer : copy.monthlyConditions).split(
      '\n',
    );
    final compact = MediaQuery.sizeOf(context).width < 365;
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: const EdgeInsets.fromLTRB(20, 44, 20, 22),
        header: Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 10),
          child: Row(
            children: [
              const MacroRingWidget(size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MacroSecret Premium',
                      style: MacroAppearance.type(
                        18,
                        22,
                        colors.contentPrimary,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      copy.demoHeader,
                      style: MacroAppearance.type(
                        13,
                        20,
                        colors.contentSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
                icon: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.backgroundSecondary,
                  ),
                  child: BaseIconWidget(
                    BaseIconData.delete,
                    size: 38,
                    color: colors.contentPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (benefits) ...[
              MacroBreakfastBannerWidget(photograph: photograph),
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 10),
            Semantics(
              header: true,
              child: Text(
                title,
                style: MacroAppearance.type(
                  compact ? 28 : 32,
                  compact ? 32 : 36,
                  colors.contentPrimary,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            if (trial) ...[
              const SizedBox(height: 24),
              const TimelineWidget(),
            ] else ...[
              if (benefits) ...[
                const SizedBox(height: 10),
                for (final (index, name) in Concept.of(
                  context,
                ).features(copy).indexed.skip(2))
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      children: [
                        MacroFeatureWidget(index),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            name,
                            style: MacroAppearance.type(
                              17,
                              23,
                              colors.contentPrimary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 21),
              ] else ...[
                const SizedBox(height: 19),
                const MacroComparisonWidget(),
                const SizedBox(height: 19),
              ],
              MacroPlansWidget(plan: plan, onSelect: onSelect),
            ],
            const SizedBox(height: 12),
          ],
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(height: 1, thickness: 1, color: colors.borderOpaque),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text.rich(
                TextSpan(
                  text: '${terms.first}\n',
                  style: MacroAppearance.type(14, 20, colors.contentSecondary),
                  children: [
                    TextSpan(
                      text: terms.last,
                      style: MacroAppearance.type(
                        14,
                        20,
                        colors.contentPrimary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
            MacroActionWidget(action, onPressed: onAdvance),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 51),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  for (final (label, callback) in [
                    (copy.restore, onRestore),
                    (copy.terms, onTerms),
                    (copy.privacy, onPrivacy),
                  ])
                    TextButton(
                      onPressed: callback,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 51),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        label,
                        style: MacroAppearance.type(
                          13.5,
                          20,
                          colors.contentPrimary,
                          weight: FontWeight.w700,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class MacroBreakfastBannerWidget extends StatelessWidget {
  const MacroBreakfastBannerWidget({super.key, required this.photograph});
  final ImageProvider<Object>? photograph;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: MediaQuery.textScalerOf(context).scale(13) > 21 ? 210 : 128,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photograph case final image?)
              BreakfastPhotographWidget(photograph: image)
            else
              ColoredBox(
                color: colors.backgroundTertiary,
                child: const Center(child: MacroRingWidget(size: 62)),
              ),
            for (final breakfast in [true, false])
              PositionedDirectional(
                start: 11,
                end: 11,
                top: breakfast ? 11 : null,
                bottom: breakfast ? null : 11,
                child: Align(
                  alignment: breakfast
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (breakfast)
                          const NutritionIconWidget(Icons.local_cafe, size: 21)
                        else
                          const MacroRingWidget(size: 20, onWhite: true),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            breakfast
                                ? JourneyCopy.of(context).breakfast
                                : 'Macros',
                            style: MacroAppearance.type(
                              13,
                              18,
                              MacroAppearance.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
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

final class MacroPlansWidget extends StatelessWidget {
  const MacroPlansWidget({
    super.key,
    required this.plan,
    required this.onSelect,
  });

  final Subscription plan;
  final ValueChanged<Subscription> onSelect;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Column(
      children: [
        MacroPlanWidget(
          title: copy.annual,
          amount: copy.year,
          detail: copy.annualDetail,
          selected: plan is Annual,
          onSelect: () => onSelect(const Annual()),
        ),
        const SizedBox(height: 9),
        MacroPlanWidget(
          title: copy.monthly,
          amount: copy.monthlyAmount,
          detail: copy.withoutTrial,
          selected: plan is Monthly,
          onSelect: () => onSelect(const Monthly()),
        ),
      ],
    );
  }
}

final class MacroPlanWidget extends StatelessWidget {
  const MacroPlanWidget({
    super.key,
    required this.title,
    required this.amount,
    required this.detail,
    required this.selected,
    required this.onSelect,
  });

  final String title, amount, detail;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    const radius = BorderRadius.all(Radius.circular(15));
    return Semantics(
      container: true,
      label: '$title, $amount, $detail',
      checked: selected,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: true,
      excludeSemantics: true,
      onTap: onSelect,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 74),
        decoration: BoxDecoration(
          color: selected
              ? colors.backgroundTertiary
              : colors.backgroundPrimary,
          borderRadius: radius,
          border: Border.all(
            color: selected ? colors.accent : colors.borderOpaque,
            width: 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onSelect,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 13),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? colors.accent
                            : colors.contentSecondary,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: BaseSelectionMotionWidget(
                      selected: selected,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.accent,
                        ),
                        child: const SizedBox.square(dimension: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 6,
                          children: [
                            Text(
                              title,
                              style: MacroAppearance.type(
                                17,
                                23,
                                colors.contentPrimary,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              amount,
                              style: MacroAppearance.type(
                                17,
                                23,
                                colors.contentPrimary,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          detail,
                          style: MacroAppearance.type(
                            14,
                            19,
                            colors.contentSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class MacroFeatureWidget extends StatelessWidget {
  const MacroFeatureWidget(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 30,
        child: Center(
          child: switch (index) {
            1 => const MacroRingWidget(size: 24),
            4 => Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (height, color) in [
                  (14.0, const Color(0xff19bd97)),
                  (25.0, colors.accent),
                  (19.0, const Color(0xffff614d)),
                ])
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    width: 5.5,
                    height: height,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
            _ => BenefitIconWidget(index, size: index == 0 ? 24 : 30),
          },
        ),
      ),
    );
  }
}

final class MacroComparisonWidget extends StatelessWidget {
  const MacroComparisonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final features = Concept.of(context).features(copy);
    final heading = MacroAppearance.type(
      15,
      21,
      colors.contentSecondary,
      weight: FontWeight.w700,
    );
    final compact =
        MediaQuery.sizeOf(context).width < 390 ||
        MediaQuery.textScalerOf(context).scale(15) > 15;
    return Stack(
      children: [
        if (!compact)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: 91,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.backgroundTertiary,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        Column(
          children: [
            if (!compact)
              SizedBox(
                height: 42,
                child: Row(
                  children: [
                    Expanded(child: Text(copy.features, style: heading)),
                    SizedBox(
                      width: 90,
                      child: Text(
                        copy.free,
                        style: heading,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 91,
                      child: Text(
                        'Premium',
                        textAlign: TextAlign.center,
                        style: MacroAppearance.type(
                          15,
                          21,
                          colors.accent,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (final (index, name) in features.indexed)
              Semantics(
                container: true,
                excludeSemantics: true,
                label: copy.featureAvailability(name, index < 2),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 41),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.borderOpaque)),
                  ),
                  child: Row(
                    children: [
                      MacroFeatureWidget(index),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          compact
                              ? copy.featureAvailability(name, index < 2)
                              : name,
                          style: MacroAppearance.type(
                            15,
                            20,
                            colors.contentPrimary,
                          ),
                        ),
                      ),
                      if (!compact) ...[
                        SizedBox(
                          width: 90,
                          child: Center(
                            child: index < 2
                                ? BaseIconWidget(
                                    BaseIconData.check,
                                    size: 32,
                                    color: colors.contentPrimary,
                                  )
                                : SizedBox(
                                    width: 12,
                                    child: Divider(
                                      height: 2,
                                      thickness: 2,
                                      color: colors.contentSecondary,
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(
                          width: 91,
                          child: Center(
                            child: BaseIconWidget(
                              BaseIconData.circleCheckFilled,
                              size: 22,
                              color: colors.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

final class MacroTrialWidget extends StatelessWidget {
  const MacroTrialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          decoration: BoxDecoration(
            color: colors.backgroundTertiary,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TrialChargeWidget(
                label: copy.total,
                amount: copy.zero,
                emphasized: true,
                labelStyle: MacroAppearance.type(
                  16,
                  32,
                  colors.contentPrimary,
                  weight: FontWeight.w700,
                ),
                amountStyle: MacroAppearance.type(
                  26,
                  32,
                  colors.accent,
                  weight: FontWeight.w800,
                ),
              ),
              Divider(height: 29, color: colors.borderOpaque),
              TrialChargeWidget(
                label: copy.after,
                amount: copy.year,
                labelStyle: MacroAppearance.type(15, 24, colors.contentPrimary),
                amountStyle: MacroAppearance.type(
                  17,
                  24,
                  colors.contentPrimary,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        for (final (index, title, detail) in [
          (2, copy.today, copy.todayDetail),
          (4, copy.six, copy.sixDetail),
          (0, copy.seven, copy.sevenDetail),
        ])
          MergeSemantics(
            child: Stack(
              children: [
                if (index != 2)
                  PositionedDirectional(
                    start: 20.5,
                    top: 0,
                    height: 22,
                    width: 3,
                    child: ColoredBox(color: colors.borderOpaque),
                  ),
                if (index != 0)
                  PositionedDirectional(
                    start: 20.5,
                    top: 22,
                    bottom: 0,
                    width: 3,
                    child: ColoredBox(color: colors.borderOpaque),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.backgroundSecondary,
                      ),
                      child: SizedBox.square(
                        dimension: 44,
                        child: Center(
                          child: index == 0
                              ? BaseIconWidget(
                                  BaseIconData.calendar,
                                  color: colors.accent,
                                  size: 24,
                                )
                              : MacroFeatureWidget(index),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 6,
                          bottom: index == 0 ? 0 : 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: MacroAppearance.type(
                                18,
                                24,
                                colors.contentPrimary,
                                weight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              detail,
                              style: MacroAppearance.type(
                                15,
                                21,
                                colors.contentSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
