part of 'coral_flow_widget.dart';

final class CoralWelcomeWidget extends StatelessWidget {
  const CoralWelcomeWidget({super.key, required this.start});
  final VoidCallback start;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final account = copy('I have an account', 'Já tenho uma conta');
    return BaseScaffoldWidget(
      content: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HealthTextWidget('MacroSecret', size: 26, heavy: true),
            const SizedBox(height: 22),
            const CoralBannerWidget(food: CoralSession.pancakes, welcome: true),
            const SizedBox(height: 24),
            HealthTextWidget(
              copy('What’s on your plate?', 'O que tem no seu prato?'),
              size: 37,
              heavy: true,
            ),
            const SizedBox(height: 14),
            LabelWidget(
              copy(
                'Log meals and track calories and macros throughout the day.',
                'Registre refeições e acompanhe calorias e macros ao longo do dia.',
              ),
              bold: false,
              color: Palette.of(context).sub,
            ),
          ],
        ),
      ),
      footer: CoralFooterWidget(
        copy('Start', 'Começar'),
        start,
        secondary: account,
        alternative: () => message(
          context,
          account,
          copy(
            'This local demo does not connect to accounts.',
            'Esta demonstração local não conecta contas.',
          ),
        ),
      ),
    );
  }
}

final class CoralProgressWidget extends StatelessWidget {
  const CoralProgressWidget(this.step, this.back, {super.key});
  final int step;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, end: 20),
      child: Row(
        children: [
          ControlWidget(
            BaseIconData.arrowLeft,
            MaterialLocalizations.of(context).backButtonTooltip,
            back,
            key: const ValueKey('coral/back'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LinearProgressIndicator(
              value: step / 2,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
              color: CoralColors.of(context).primary,
              backgroundColor: Palette.of(context).divider,
            ),
          ),
          const SizedBox(width: 18),
          LabelWidget('$step ${copy.ofTotal} 2', size: 15),
        ],
      ),
    );
  }
}

final class CoralGoalWidget extends StatelessWidget {
  const CoralGoalWidget({
    super.key,
    required this.session,
    required this.onChanged,
    required this.back,
    required this.next,
  });
  final CoralSession session;
  final ValueChanged<CoralSession> onChanged;
  final VoidCallback back, next;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final palette = Palette.of(context);
    final colors = CoralColors.of(context);
    return BaseScaffoldWidget(
      header: CoralProgressWidget(1, back),
      content: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HealthTextWidget(
              copy('What is your goal?', 'Qual é seu objetivo?'),
              size: 32,
              heavy: true,
            ),
            const SizedBox(height: 12),
            LabelWidget(
              copy(
                'You can change this later.',
                'Você pode mudar sua escolha depois.',
              ),
              bold: false,
              color: palette.sub,
            ),
            const SizedBox(height: 28),
            for (final (index, value) in CoralObjective.options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Semantics(
                  checked: session.objective == value,
                  inMutuallyExclusiveGroup: true,
                  child: TapWidget(
                    AnimatedContainer(
                      duration: motion(context),
                      constraints: const BoxConstraints(minHeight: 70),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: session.objective == value
                            ? colors.tint
                            : palette.fill,
                        border: Border.all(
                          width: 2,
                          color: session.objective == value
                              ? colors.accent
                              : Colors.transparent,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          BaseIllustrationWidget(
                            const [
                              BaseIllustrationData.goalFlame,
                              BaseIllustrationData.goalTarget,
                              BaseIllustrationData.goalEnergy,
                            ][index],
                            size: 36,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: LabelWidget(value.label(copy), size: 17),
                          ),
                          Stack(
                            children: [
                              Container(
                                height: 22,
                                width: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    width: 2,
                                    color: palette.sub,
                                  ),
                                ),
                              ),
                              BaseSelectionMotionWidget(
                                selected: session.objective == value,
                                child: Container(
                                  height: 22,
                                  width: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      width: 6,
                                      color: colors.accent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    () => onChanged(session.select(value)),
                    selected: session.objective == value,
                    key: ValueKey('coral/goal/$index'),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.fill,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const HealthSpotWidget(BaseIconData.heart, vivid: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LabelWidget(
                      copy(
                        'You can also use the diary without a weight goal.',
                        'Você também pode usar o diário sem definir uma meta de peso.',
                      ),
                      size: 15,
                      bold: false,
                      color: palette.sub,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: CoralFooterWidget(
        copy('Continue', 'Continuar'),
        session.objective == null ? null : next,
        secondary: copy('Skip', 'Pular'),
        alternative: () {
          onChanged(session.select(null));
          next();
        },
      ),
    );
  }
}

final class CoralPreferencesWidget extends StatelessWidget {
  const CoralPreferencesWidget({
    super.key,
    required this.session,
    required this.onChanged,
    required this.back,
    required this.next,
  });
  final CoralSession session;
  final ValueChanged<CoralSession> onChanged;
  final VoidCallback back, next;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final palette = Palette.of(context);
    final details = [
      copy('Day total', 'Total do dia'),
      copy('Carbs, protein and fat', 'Carboidratos, proteínas e gorduras'),
      copy('Glasses and bottles', 'Copos e garrafas'),
      copy('Changes over time', 'Variação ao longo do tempo'),
    ];
    return BaseScaffoldWidget(
      header: CoralProgressWidget(2, back),
      content: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HealthTextWidget(
              copy(
                'What will appear in your diary?',
                'O que vai aparecer no diário?',
              ),
              size: 32,
              heavy: true,
            ),
            const SizedBox(height: 12),
            LabelWidget(
              copy(
                'Choose what you want to track.',
                'Escolha os dados que quer acompanhar.',
              ),
              bold: false,
              color: palette.sub,
            ),
            const SizedBox(height: 22),
            for (final (index, metric) in CoralMetric.options.indexed) ...[
              if (index > 0) const Divider(height: 1),
              MergeSemantics(
                child: InkWell(
                  key: ValueKey('coral/metric/$index'),
                  onTap: () => onChanged(session.toggle(metric)),
                  excludeFromSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    child: Row(
                      children: [
                        if (metric == CoralMetric.water)
                          const SpotWidget(Illustration.water, size: 33)
                        else
                          BaseIllustrationWidget(
                            const [
                              BaseIllustrationData.goalFlame,
                              BaseIllustrationData.macroChart,
                              BaseIllustrationData.goalTarget,
                              BaseIllustrationData.goalTarget,
                            ][index],
                            size: 33,
                          ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LabelWidget(metric.label(copy)),
                              const SizedBox(height: 4),
                              LabelWidget(
                                details[index],
                                bold: false,
                                color: palette.sub,
                                size: 13,
                              ),
                            ],
                          ),
                        ),
                        CupertinoSwitch(
                          value: session.visible.contains(metric),
                          activeTrackColor: CoralColors.of(context).primary,
                          thumbColor: session.visible.contains(metric)
                              ? CoralColors.onAction
                              : Colors.white,
                          onChanged: (enabled) =>
                              onChanged(session.toggle(metric)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      footer: CoralFooterWidget(copy('Open diary', 'Abrir diário'), next),
    );
  }
}
