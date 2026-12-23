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

  @override
  Widget build(BuildContext context) {
    final step = widget.route.flow.steps[_index];
    final total = widget.route.flow.steps.length;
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
      title: step.title,
      description: step.description,
      bodyBeforeTitle: step is DemoWelcomeStep,
      backLabel: 'Go back',
      onBack: _previous,
      progress: _index == 0
          ? null
          : BaseStepIndicatorWidget(
              current: _index + 1,
              total: total,
              label: '${_index + 1} of $total',
            ),
      body: switch (step) {
        DemoWelcomeStep() => DemoWelcomeBodyWidget(step: step),
        DemoTextStep() => DemoTextBodyWidget(
          step: step,
          value: _state.textFor(step.field),
          onChanged: (value) =>
              setState(() => _state = _state.updateText(step.field, value)),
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
          expand: true,
          onPressed: _canContinue(step) ? _next : null,
        ),
      ],
    );
  }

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
    _index = index;
  });

  void _previous() {
    final returnTo = _returnToIndex;
    if (returnTo != null) {
      setState(() {
        _index = returnTo;
        _state = _stateBeforeEdit ?? _state;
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
  Widget build(BuildContext context) => BaseCardWidget(
    child: SizedBox(
      height: 280,
      child: Center(
        child: BaseIllustrationWidget(step.illustration, size: 208),
      ),
    ),
  );
}

final class DemoTextBodyWidget extends StatelessWidget {
  const DemoTextBodyWidget({
    super.key,
    required this.step,
    required this.value,
    required this.onChanged,
  });
  final DemoTextStep step;
  final String value;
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
        initialValue: value,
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
          subtitle: option.subtitle,
          selected: selected.contains(option.id),
          onPressed: () => onChanged(option.id),
          leading: option.illustration != null
              ? BaseIllustrationWidget(option.illustration!, size: 48)
              : option.icon != null
              ? BaseIconWidget(option.icon!)
              : null,
        ),
        const SizedBox(height: 8),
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
  Widget build(BuildContext context) => BaseCardWidget(
    style: const BaseOutlinedCardStyle(),
    child: Column(
      children: [
        Center(
          child: BaseAvatarWidget(
            label: 'Profile',
            fallback: state.textFor(const DemoNameField()).isEmpty
                ? 'P'
                : state
                      .textFor(const DemoNameField())
                      .substring(0, 1)
                      .toUpperCase(),
            size: 80,
          ),
        ),
        const SizedBox(height: 16),
        DemoReviewItemWidget(
          label: 'Name',
          value: state.textFor(const DemoNameField()),
          onEdit: () => onEdit(1),
        ),
        DemoReviewItemWidget(
          label: 'Username',
          value: state.textFor(const DemoUsernameField()),
          onEdit: () => onEdit(2),
        ),
        DemoReviewItemWidget(
          label: 'Birthday',
          value:
              '${state.birthday.year}-${state.birthday.month.toString().padLeft(2, '0')}-${state.birthday.day.toString().padLeft(2, '0')}',
          onEdit: () => onEdit(3),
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
          onEdit: () => onEdit(5),
        ),
        DemoReviewItemWidget(
          label: 'Measurements',
          value: '${state.height} cm · ${state.weight} kg',
          onEdit: () => onEdit(7),
        ),
      ],
    ),
  );
}

final class DemoReviewItemWidget extends StatelessWidget {
  const DemoReviewItemWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onEdit,
  });
  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => BaseListItemWidget(
    title: label,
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
        ? 'Fruit toast'
        : selected.contains('coffee')
        ? 'Morning coffee'
        : 'Garden pasta';
    final illustration = selected.contains('toast')
        ? BaseIllustrationData.toast
        : selected.contains('coffee')
        ? BaseIllustrationData.coffee
        : BaseIllustrationData.pasta;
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
