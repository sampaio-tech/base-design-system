import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'demo_flow.dart';

final class DemoFlowWidget extends StatefulWidget {
  const DemoFlowWidget({super.key, required this.route});
  final DemoRoute route;

  @override
  State<DemoFlowWidget> createState() => _DemoFlowWidgetState();
}

final class _DemoFlowWidgetState extends State<DemoFlowWidget> {
  late int _index = widget.route.index;
  late DemoFlowState _state = DemoFlowState.initial(
    sample: widget.route.index > 0,
  );
  bool _completed = false;
  int? _returnToIndex;
  DemoFlowState? _stateBeforeEdit;
  final _controllers = <DemoTextField, TextEditingController>{};
  TextEditingValue? _valueBeforeEdit;

  TextEditingController _controllerFor(DemoTextField field) =>
      _controllers.putIfAbsent(
        field,
        () => TextEditingController(text: _state.textFor(field)),
      );

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.route.flow.steps[_index];
    final isHealth = widget.route.flow.id == 'health-onboarding';
    final isWelcome = step is DemoWelcomeStep;
    final isSignIn = step is DemoChoiceStep && step.field is DemoSignInField;
    final isRecipeGrid =
        step is DemoChoiceStep && step.field is DemoRecipeField;
    final hasProgress = !isWelcome && !isSignIn && (isHealth || _index <= 6);
    final total = isHealth ? widget.route.flow.steps.length : 6;
    final current = isHealth ? _index + 1 : _index;
    if (_completed) {
      return BaseWizardWidget(
        header: widget.route.flow.headerTitle,
        title: 'All set',
        description: 'Your example changes are saved in this session.',
        body: const BaseCardWidget(
          child: Column(
            children: [
              BaseIconWidget(BaseIconData.circleCheckFilled, size: 56),
              SizedBox(height: 12),
              BaseTextWidget('Completed', role: BaseTextRole.headingMedium),
              BaseTextWidget(
                'Return to explore another interactive example.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        backLabel: 'Back to examples',
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          BaseButtonWidget.label(
            label: 'Back to examples',
            expand: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );
    }
    return BaseWizardWidget(
      key: ValueKey(widget.route.flow.routeIdFor(_index)),
      header: widget.route.flow.headerTitle,
      layout: const BaseOnboardingWizardLayout(),
      section: isHealth && !isWelcome
          ? (_index < 5 || _index == 9 ? 'Your profile' : 'Preferences')
          : null,
      title: step.title,
      description: step.description,
      bodyBeforeTitle: step is DemoWelcomeStep,
      backLabel: 'Go back',
      onBack: isWelcome ? null : _previous,
      progress: hasProgress
          ? BaseStepIndicatorWidget(
              current: current,
              total: total,
              label: '$current of $total',
              inline: true,
            )
          : null,
      leadingBody: isSignIn ? const DemoRecipeSignInHeroWidget() : null,
      footer: isWelcome
          ? DemoTextLinkWidget(
              label: 'I already have an account',
              onPressed: () => _showAccountPreview(context),
            )
          : isSignIn
          ? DemoTextLinkWidget(
              label: 'Continue without an account',
              onPressed: _next,
            )
          : isRecipeGrid
          ? DemoTextLinkWidget(
              label: 'Find another recipe',
              onPressed: () => setState(() => _index = 3),
            )
          : null,
      body: switch (step) {
        DemoWelcomeStep() => DemoWelcomeBodyWidget(step: step),
        DemoTextStep() => DemoTextBodyWidget(
          step: step,
          controller: _controllerFor(step.field),
          onChanged: (value) =>
              setState(() => _state = _state.updateText(step.field, value)),
        ),
        DemoChoiceStep() when isRecipeGrid => DemoRecipeGridWidget(
          step: step,
          selected: _state.selectedFor(step.field),
          onChanged: (id) => setState(
            () => _state = _state.select(step.field, id, multiple: false),
          ),
        ),
        DemoChoiceStep() when isSignIn => DemoSignInOptionsWidget(
          step: step,
          onSelected: (id) {
            setState(
              () => _state = _state.select(step.field, id, multiple: false),
            );
            _showAccountPreview(context);
          },
        ),
        DemoChoiceStep() => DemoChoiceBodyWidget(
          step: step,
          selected: _state.selectedFor(step.field),
          onChanged: (id) => setState(
            () =>
                _state = _state.select(step.field, id, multiple: step.multiple),
          ),
        ),
        DemoBirthdayStep() => BaseDateWheelWidget(
          initialDate: _state.birthday,
          minimumDate: DateTime(1900),
          maximumDate: DateTime.now(),
          onChanged: (value) =>
              setState(() => _state = _state.updateBirthday(value)),
        ),
        DemoMeasurementsStep() => DemoMeasurementsBodyWidget(
          state: _state,
          onHeightChanged: (value) =>
              setState(() => _state = _state.updateHeight(value)),
          onWeightChanged: (value) =>
              setState(() => _state = _state.updateWeight(value)),
        ),
        DemoProfileReviewStep() => DemoProfileReviewWidget(
          state: _state,
          onEdit: _edit,
        ),
        DemoFoodReviewStep() => DemoFoodReviewWidget(
          portion: _state.portion,
          onPortionChanged: (value) =>
              setState(() => _state = _state.updatePortion(value)),
        ),
        DemoRecipeReadyStep() => DemoRecipeReadyWidget(state: _state),
      },
      actions: [
        BaseButtonWidget.label(
          label: step.primaryLabel,
          size: BaseButtonSize.large,
          expand: true,
          onPressed: isSignIn
              ? () => _showAccountPreview(context)
              : _canContinue(step)
              ? _next
              : null,
        ),
      ],
    );
  }

  Future<void> _showAccountPreview(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => BaseDialogWidget(
      title: 'Account preview',
      description:
          'Sign-in is not connected to a service in this example. You can explore the screens without creating an account.',
      actions: [
        BaseButtonWidget.label(
          label: 'Continue exploring',
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  bool _canContinue(DemoStep step) => switch (step) {
    DemoTextStep() => _validText(step.field, _state.textFor(step.field)),
    DemoChoiceStep() => _state.selectedFor(step.field).isNotEmpty,
    _ => true,
  };

  bool _validText(DemoTextField field, String value) {
    final text = value.trim();
    if (text.isEmpty) return false;
    final uri = Uri.tryParse(text);
    return switch (field) {
      DemoUsernameField() => RegExp(r'^[a-zA-Z0-9.]+$').hasMatch(text),
      DemoLinkField() =>
        uri != null &&
            uri.hasAuthority &&
            (uri.scheme == 'https' || uri.scheme == 'http'),
      DemoNameField() || DemoBookField() => true,
    };
  }

  void _edit(int index) => setState(() {
    _returnToIndex = _index;
    _stateBeforeEdit = _state;
    final step = widget.route.flow.steps[index];
    _valueBeforeEdit = step is DemoTextStep
        ? _controllerFor(step.field).value
        : null;
    _index = index;
  });

  void _previous() {
    final step = widget.route.flow.steps[_index];
    final returnTo = _returnToIndex;
    if (returnTo != null) {
      setState(() {
        _index = returnTo;
        _state = _stateBeforeEdit ?? _state;
        if ((step, _valueBeforeEdit) case (
          DemoTextStep(:final field),
          final value?,
        )) {
          _controllerFor(field).value = value;
        }
        _valueBeforeEdit = null;
        _returnToIndex = null;
        _stateBeforeEdit = null;
      });
      return;
    }
    if (_index == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _index--);
  }

  void _next() => setState(() {
    final returnTo = _returnToIndex;
    if (returnTo != null) {
      _index = returnTo;
      _returnToIndex = null;
      _stateBeforeEdit = null;
      _valueBeforeEdit = null;
      return;
    }
    if (_index + 1 == widget.route.flow.steps.length) {
      _completed = true;
      return;
    }
    _index++;
  });
}

final class DemoWelcomeBodyWidget extends StatelessWidget {
  const DemoWelcomeBodyWidget({super.key, required this.step});
  final DemoWelcomeStep step;

  @override
  Widget build(BuildContext context) {
    final nutrition = step.illustration == BaseIllustrationData.foodProfile;
    return ClipRRect(
      borderRadius: BorderRadius.circular(nutrition ? 24 : 16),
      child: SizedBox(
        height: nutrition ? 315 : 366,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: nutrition
                  ? const Color(0xffd4e5fc)
                  : const Color(0xffdde6cf),
            ),
            Positioned(
              top: -36,
              right: -76,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: nutrition
                      ? const Color(0xffaccbfa)
                      : const Color(0xffa5bb91),
                ),
                child: const SizedBox.square(dimension: 220),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -60,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: nutrition
                      ? const Color(0xff689af1)
                      : const Color(0xffcadbb0),
                ),
                child: const SizedBox.square(dimension: 280),
              ),
            ),
            if (!nutrition)
              const BaseIllustrationWidget(
                BaseIllustrationData.pestoPasta,
                fit: BoxFit.cover,
              )
            else
              Center(
                child: BaseIllustrationWidget(
                  nutrition
                      ? BaseIllustrationData.foodProfile
                      : BaseIllustrationData.pestoPasta,
                  size: nutrition ? 268 : 360,
                ),
              ),
            if (nutrition) ...[
              Positioned(
                top: 30,
                left: 16,
                child: Transform.rotate(
                  angle: -0.12,
                  child: const DemoHeroBadgeWidget(
                    label: 'Breakfast',
                    illustration: BaseIllustrationData.coffee,
                  ),
                ),
              ),
              Positioned(
                bottom: 25,
                right: 16,
                child: Transform.rotate(
                  angle: 0.09,
                  child: const DemoHeroBadgeWidget(
                    label: 'View macros',
                    illustration: BaseIllustrationData.macroChart,
                  ),
                ),
              ),
            ] else
              const Positioned(
                bottom: 16,
                left: 16,
                child: DemoHeroBadgeWidget(
                  label: '20 minutes',
                  icon: BaseIconData.clock,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class DemoTextBodyWidget extends StatelessWidget {
  const DemoTextBodyWidget({
    super.key,
    required this.step,
    required this.controller,
    required this.onChanged,
  });
  final DemoTextStep step;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (step.field is DemoBookField) ...[
        const BaseCardWidget(
          child: Center(
            child: BaseIllustrationWidget(
              BaseIllustrationData.recipeBook,
              size: 96,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
      BaseTextFieldWidget(
        label: step.label,
        hint: step.hint,
        controller: controller,
        keyboardType: step.keyboardType,
        onChanged: onChanged,
      ),
      if (step.field is DemoLinkField) ...[
        const SizedBox(height: 16),
        const BaseBannerWidget(
          title: 'Local preview',
          description:
              'This example validates a link without connecting to a service.',
        ),
      ],
    ],
  );
}

final class DemoChoiceBodyWidget extends StatelessWidget {
  const DemoChoiceBodyWidget({
    super.key,
    required this.step,
    required this.selected,
    required this.onChanged,
  });
  final DemoChoiceStep step;
  final Set<String> selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final option in step.options) ...[
        BaseOptionCardWidget(
          label: option.label,
          style: step.multiple
              ? const BaseOutlinedOptionCardStyle()
              : const BaseSoftRadioOptionCardStyle(),
          subtitle: option.subtitle,
          selected: selected.contains(option.id),
          onPressed: () => onChanged(option.id),
          leading: option.illustration != null
              ? BaseIllustrationWidget(
                  option.illustration!,
                  size: step.field is DemoHealthGoalField ? 32 : 48,
                )
              : option.icon != null
              ? BaseIconWidget(
                  option.icon!,
                  size: 32,
                  color: step.field is DemoHealthGoalField
                      ? (option.id == 'gain'
                            ? const Color(0xffeb8600)
                            : const Color(0xffdf3347))
                      : null,
                )
              : null,
        ),
        const SizedBox(height: 10),
      ],
      if (step.field is DemoHealthGoalField) ...[
        const SizedBox(height: 14),
        const BaseCardWidget(
          child: Row(
            children: [
              BaseIllustrationWidget(BaseIllustrationData.goalTarget, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: BaseTextWidget(
                  'You can track your meals without setting a weight target.',
                  tone: BaseTextTone.secondary,
                  role: BaseTextRole.paragraphSmall,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

final class DemoMeasurementsBodyWidget extends StatelessWidget {
  const DemoMeasurementsBodyWidget({
    super.key,
    required this.state,
    required this.onHeightChanged,
    required this.onWeightChanged,
  });
  final DemoFlowState state;
  final ValueChanged<int> onHeightChanged;
  final ValueChanged<int> onWeightChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BaseCardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BaseTextWidget('Height', role: BaseTextRole.labelMedium),
            const SizedBox(height: 12),
            Center(
              child: BaseStepperWidget(
                value: state.height,
                min: 100,
                max: 230,
                unit: ' cm',
                decreaseLabel: 'Decrease height',
                increaseLabel: 'Increase height',
                onChanged: onHeightChanged,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      BaseCardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BaseTextWidget('Weight', role: BaseTextRole.labelMedium),
            const SizedBox(height: 12),
            Center(
              child: BaseStepperWidget(
                value: state.weight,
                min: 30,
                max: 250,
                unit: ' kg',
                decreaseLabel: 'Decrease weight',
                increaseLabel: 'Increase weight',
                onChanged: onWeightChanged,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

final class DemoProfileReviewWidget extends StatelessWidget {
  const DemoProfileReviewWidget({
    super.key,
    required this.state,
    required this.onEdit,
  });
  final DemoFlowState state;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      DemoReviewItemWidget(
        label: 'Name',
        value: '@${state.textFor(const DemoUsernameField())}',
        title: state.textFor(const DemoNameField()),
        icon: BaseIconData.edit,
        onEdit: () => onEdit(1),
      ),
      DemoReviewItemWidget(
        label: 'Goal',
        value: switch (state
            .selectedFor(const DemoHealthGoalField())
            .firstOrNull) {
          'lose' => 'Lose weight',
          'maintain' => 'Maintain weight',
          'gain' => 'Gain weight',
          _ => 'Not set',
        },
        icon: BaseIconData.target,
        color: const Color(0xffdf3347),
        onEdit: () => onEdit(5),
      ),
      DemoReviewItemWidget(
        label: 'Activity',
        value: switch (state
            .selectedFor(const DemoActivityField())
            .firstOrNull) {
          'light' => 'Lightly active',
          'moderate' => 'Moderate',
          'high' => 'Very active',
          _ => 'Not set',
        },
        icon: BaseIconData.fitness,
        onEdit: () => onEdit(6),
      ),
      DemoReviewItemWidget(
        label: 'Measurements',
        value: '${state.height} cm · ${state.weight} kg',
        icon: BaseIconData.heart,
        color: const Color(0xff00875a),
        onEdit: () => onEdit(7),
      ),
      DemoReviewItemWidget(
        label: 'Daily summary',
        value: state.selectedFor(const DemoMetricField()).isEmpty
            ? 'Not set'
            : state.selectedFor(const DemoMetricField()).join(' · '),
        icon: BaseIconData.chart,
        onEdit: () => onEdit(8),
      ),
    ],
  );
}

final class DemoReviewItemWidget extends StatelessWidget {
  const DemoReviewItemWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onEdit,
    required this.icon,
    this.color = const Color(0xff276ef1),
    this.title,
  });
  final BaseIconData icon;
  final Color color;
  final String? title;
  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => BaseListItemWidget(
    title: title ?? label,
    titleRole: BaseTextRole.paragraphMedium,
    leading: BaseIconWidget(icon, size: 32, color: color),
    subtitle: value.isEmpty ? 'Not set' : value,
    showDivider: true,
    trailing: BaseButtonWidget.assetIcon(
      icon: BaseIconData.edit,
      semanticLabel: 'Edit $label',
      kind: const BaseTertiaryButtonKind(),
      onPressed: onEdit,
    ),
  );
}

final class DemoFoodReviewWidget extends StatelessWidget {
  const DemoFoodReviewWidget({
    super.key,
    required this.portion,
    required this.onPortionChanged,
  });
  final int portion;
  final ValueChanged<int> onPortionChanged;

  @override
  Widget build(BuildContext context) {
    final calories = (portion * 150 / 170).round();
    final protein = (portion * 12 / 170).round();
    final carbohydrates = (portion * 15 / 170).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseCardWidget(
          child: Column(
            children: [
              const BaseIllustrationWidget(BaseIllustrationData.meal, size: 96),
              const SizedBox(height: 8),
              const BaseTextWidget(
                'Plain yogurt',
                role: BaseTextRole.headingMedium,
              ),
              BaseTextWidget('$calories kcal', role: BaseTextRole.display),
              const SizedBox(height: 16),
              BaseStepperWidget(
                value: portion,
                min: 10,
                max: 500,
                step: 10,
                unit: ' g',
                decreaseLabel: 'Decrease portion',
                increaseLabel: 'Increase portion',
                onChanged: onPortionChanged,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BaseListItemWidget(
          title: 'Protein',
          trailing: BaseTextWidget(
            '$protein g',
            role: BaseTextRole.labelMedium,
          ),
          showDivider: true,
        ),
        BaseListItemWidget(
          title: 'Carbohydrates',
          trailing: BaseTextWidget(
            '$carbohydrates g',
            role: BaseTextRole.labelMedium,
          ),
        ),
      ],
    );
  }
}

final class DemoRecipeReadyWidget extends StatelessWidget {
  const DemoRecipeReadyWidget({super.key, required this.state});
  final DemoFlowState state;

  @override
  Widget build(BuildContext context) {
    final selected = state.selectedFor(const DemoRecipeField());
    final name = selected.contains('toast')
        ? 'Berry pancakes'
        : selected.contains('coffee')
        ? 'Grilled chicken'
        : selected.contains('bowl')
        ? 'Salmon bowl'
        : 'Garden pasta';
    final illustration = selected.contains('toast')
        ? BaseIllustrationData.berryPancakes
        : selected.contains('coffee')
        ? BaseIllustrationData.grilledChicken
        : selected.contains('bowl')
        ? BaseIllustrationData.salmonBowl
        : BaseIllustrationData.pestoPasta;
    final collection = state.textFor(const DemoBookField()).trim();
    return BaseCardWidget(
      child: Column(
        children: [
          const BaseIllustrationWidget(
            BaseIllustrationData.recipeBook,
            size: 104,
          ),
          const SizedBox(height: 12),
          BaseTextWidget(
            collection.isEmpty ? 'My collection' : collection,
            role: BaseTextRole.headingMedium,
          ),
          const SizedBox(height: 16),
          BaseListItemWidget(
            title: name,
            subtitle: 'Saved recipe',
            leading: BaseIllustrationWidget(illustration, size: 48),
            trailing: const BaseIconWidget(BaseIconData.circleCheckFilled),
          ),
        ],
      ),
    );
  }
}

final class DemoTextLinkWidget extends StatelessWidget {
  const DemoTextLinkWidget({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    child: Text(
      label,
      style: BaseThemeWidget.of(context).typography
          .style(BaseTextRole.paragraphSmall)
          .copyWith(
            color: BaseThemeWidget.of(context).colors.contentPrimary,
            decoration: TextDecoration.underline,
          ),
    ),
  );
}

final class DemoHeroBadgeWidget extends StatelessWidget {
  const DemoHeroBadgeWidget({
    super.key,
    required this.label,
    this.illustration,
    this.icon,
  });
  final String label;
  final BaseIllustrationData? illustration;
  final BaseIconData? icon;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (illustration != null)
            BaseIllustrationWidget(illustration!, size: 22),
          if (icon != null)
            BaseIconWidget(icon!, size: 22, color: const Color(0xff276ef1)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

final class DemoRecipeGridWidget extends StatelessWidget {
  const DemoRecipeGridWidget({
    super.key,
    required this.step,
    required this.selected,
    required this.onChanged,
  });
  final DemoChoiceStep step;
  final Set<String> selected;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          constraints.maxWidth < 250 ||
              MediaQuery.textScalerOf(context).scale(16) > 24
          ? 1
          : 2;
      final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          for (final option in step.options)
            SizedBox(
              width: width,
              child: BaseMediaOptionWidget(
                title: option.label,
                subtitle: option.subtitle,
                media: option.illustration == null
                    ? const SizedBox.shrink()
                    : BaseIllustrationWidget(
                        option.illustration!,
                        size: 130,
                        fit: BoxFit.cover,
                      ),
                selectedLabel: 'Selected',
                selected: selected.contains(option.id),
                onPressed: () => onChanged(option.id),
              ),
            ),
        ],
      );
    },
  );
}

final class DemoRecipeSignInHeroWidget extends StatelessWidget {
  const DemoRecipeSignInHeroWidget({super.key});
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(
        flex: 3,
        child: DemoRecipeHeroPanelWidget(
          illustration: BaseIllustrationData.salmonBowl,
          height: 152,
        ),
      ),
      SizedBox(width: 10),
      Expanded(
        flex: 4,
        child: DemoRecipeHeroPanelWidget(
          illustration: BaseIllustrationData.berryPancakes,
          height: 188,
        ),
      ),
      SizedBox(width: 10),
      Expanded(
        flex: 3,
        child: DemoRecipeHeroPanelWidget(
          illustration: BaseIllustrationData.pestoPasta,
          height: 152,
        ),
      ),
    ],
  );
}

final class DemoRecipeHeroPanelWidget extends StatelessWidget {
  const DemoRecipeHeroPanelWidget({
    super.key,
    required this.illustration,
    required this.height,
  });
  final BaseIllustrationData illustration;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      height: height,
      child: ColoredBox(
        color: BaseThemeWidget.of(context).colors.backgroundSecondary,
        child: BaseIllustrationWidget(
          illustration,
          size: height,
          fit: BoxFit.cover,
        ),
      ),
    ),
  );
}

final class DemoSignInOptionsWidget extends StatelessWidget {
  const DemoSignInOptionsWidget({
    super.key,
    required this.step,
    required this.onSelected,
  });
  final DemoChoiceStep step;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final option in step.options.where(
        (option) => option.id != 'later',
      )) ...[
        BaseButtonWidget.label(
          label: option.label,
          assetIcon: option.icon,
          size: BaseButtonSize.large,
          kind: option.id == 'device'
              ? BaseButtonKind.primary
              : BaseButtonKind.secondary,
          onPressed: () => onSelected(option.id),
        ),
        const SizedBox(height: 16),
      ],
    ],
  );
}
