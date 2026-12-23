import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

@immutable
sealed class DemoTextField {
  const DemoTextField();
}

final class DemoNameField extends DemoTextField {
  const DemoNameField();
}

final class DemoUsernameField extends DemoTextField {
  const DemoUsernameField();
}

final class DemoLinkField extends DemoTextField {
  const DemoLinkField();
}

final class DemoBookField extends DemoTextField {
  const DemoBookField();
}

@immutable
sealed class DemoChoiceField {
  const DemoChoiceField();
}

final class DemoIdentityField extends DemoChoiceField {
  const DemoIdentityField();
}

final class DemoHealthGoalField extends DemoChoiceField {
  const DemoHealthGoalField();
}

final class DemoActivityField extends DemoChoiceField {
  const DemoActivityField();
}

final class DemoMetricField extends DemoChoiceField {
  const DemoMetricField();
}

final class DemoFoodMethodField extends DemoChoiceField {
  const DemoFoodMethodField();
}

final class DemoRecipeGoalField extends DemoChoiceField {
  const DemoRecipeGoalField();
}

final class DemoCookingFrequencyField extends DemoChoiceField {
  const DemoCookingFrequencyField();
}

final class DemoRecipeField extends DemoChoiceField {
  const DemoRecipeField();
}

final class DemoRecipeSourceField extends DemoChoiceField {
  const DemoRecipeSourceField();
}

final class DemoSignInField extends DemoChoiceField {
  const DemoSignInField();
}

@immutable
final class DemoOption {
  const DemoOption(
    this.id,
    this.label, {
    this.subtitle,
    this.icon,
    this.illustration,
  });
  final String id;
  final String label;
  final String? subtitle;
  final BaseIconData? icon;
  final BaseIllustrationData? illustration;
}

@immutable
sealed class DemoStep {
  const DemoStep({
    required this.title,
    required this.description,
    this.primaryLabel = 'Continue',
  });
  final String title;
  final String description;
  final String primaryLabel;
}

final class DemoWelcomeStep extends DemoStep {
  const DemoWelcomeStep({
    required super.title,
    required super.description,
    required this.illustration,
    super.primaryLabel = 'Get started',
  });
  final BaseIllustrationData illustration;
}

final class DemoTextStep extends DemoStep {
  const DemoTextStep({
    required super.title,
    required super.description,
    required this.field,
    required this.label,
    required this.hint,
    this.keyboardType,
    super.primaryLabel,
  });
  final DemoTextField field;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
}

final class DemoChoiceStep extends DemoStep {
  const DemoChoiceStep({
    required super.title,
    required super.description,
    required this.field,
    required this.options,
    this.multiple = false,
    super.primaryLabel,
  });
  final DemoChoiceField field;
  final List<DemoOption> options;
  final bool multiple;
}

final class DemoBirthdayStep extends DemoStep {
  const DemoBirthdayStep({required super.title, required super.description});
}

final class DemoMeasurementsStep extends DemoStep {
  const DemoMeasurementsStep({
    required super.title,
    required super.description,
  });
}

final class DemoProfileReviewStep extends DemoStep {
  const DemoProfileReviewStep({
    required super.title,
    required super.description,
    super.primaryLabel,
  });
}

final class DemoFoodReviewStep extends DemoStep {
  const DemoFoodReviewStep({
    required super.title,
    required super.description,
    super.primaryLabel,
  });
}

final class DemoRecipeReadyStep extends DemoStep {
  const DemoRecipeReadyStep({
    required super.title,
    required super.description,
    super.primaryLabel,
  });
}

@immutable
final class DemoFlowDefinition {
  const DemoFlowDefinition({
    required this.id,
    required this.title,
    required this.steps,
    this.header,
  });
  final String id;
  final String title;
  final List<DemoStep> steps;
  final String? header;
  String get headerTitle => header ?? title;

  String routeIdFor(int index) {
    final page = (index ~/ 3 + 1).toString().padLeft(2, '0');
    final panel = (index % 3 + 1).toString().padLeft(2, '0');
    return '$id/page-$page-panel-$panel';
  }
}

@immutable
final class DemoRoute {
  const DemoRoute({required this.flow, required this.index});
  final DemoFlowDefinition flow;
  final int index;
  String get id => flow.routeIdFor(index);
  DemoStep get step => flow.steps[index];
}

@immutable
final class DemoFlowState {
  const DemoFlowState._({
    required this.textValues,
    required this.choices,
    required this.birthday,
    this.height = 174,
    this.weight = 68,
    this.portion = 170,
  });

  factory DemoFlowState.initial({bool sample = false}) {
    return DemoFlowState._(
      birthday: DateTime(1995, 6, 15),
      textValues: sample
          ? const {
              DemoNameField(): 'Riley',
              DemoUsernameField(): 'riley',
              DemoLinkField(): 'https://example.com/recipe',
              DemoBookField(): 'Weeknight recipes',
            }
          : const {},
      choices: sample
          ? const {
              DemoIdentityField(): {'prefer-not'},
              DemoHealthGoalField(): {'maintain'},
              DemoActivityField(): {'light'},
              DemoMetricField(): {'energy', 'protein'},
              DemoFoodMethodField(): {'manual'},
              DemoRecipeGoalField(): {'save', 'plan'},
              DemoCookingFrequencyField(): {'three'},
              DemoRecipeField(): {'pasta'},
              DemoRecipeSourceField(): {'web'},
              DemoSignInField(): {'later'},
            }
          : const {},
    );
  }

  final Map<DemoTextField, String> textValues;
  final Map<DemoChoiceField, Set<String>> choices;
  final DateTime birthday;
  final int height;
  final int weight;
  final int portion;

  String textFor(DemoTextField field) => textValues[field] ?? '';
  Set<String> selectedFor(DemoChoiceField field) => choices[field] ?? const {};

  DemoFlowState updateText(DemoTextField field, String value) =>
      _copy(textValues: Map.unmodifiable({...textValues, field: value}));

  DemoFlowState select(
    DemoChoiceField field,
    String id, {
    required bool multiple,
  }) {
    final previous = selectedFor(field);
    final selection = multiple
        ? {
            for (final value in previous)
              if (value != id) value,
            if (!previous.contains(id)) id,
          }
        : {id};
    return _copy(
      choices: Map.unmodifiable({
        ...choices,
        field: Set.unmodifiable(selection),
      }),
    );
  }

  DemoFlowState updateBirthday(DateTime value) => _copy(birthday: value);
  DemoFlowState updateHeight(int value) => _copy(height: value);
  DemoFlowState updateWeight(int value) => _copy(weight: value);
  DemoFlowState updatePortion(int value) => _copy(portion: value);

  DemoFlowState _copy({
    Map<DemoTextField, String>? textValues,
    Map<DemoChoiceField, Set<String>>? choices,
    DateTime? birthday,
    int? height,
    int? weight,
    int? portion,
  }) => DemoFlowState._(
    textValues: textValues ?? this.textValues,
    choices: choices ?? this.choices,
    birthday: birthday ?? this.birthday,
    height: height ?? this.height,
    weight: weight ?? this.weight,
    portion: portion ?? this.portion,
  );
}
