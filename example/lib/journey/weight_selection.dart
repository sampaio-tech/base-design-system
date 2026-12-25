import 'package:flutter/foundation.dart';

@immutable
sealed class WeightGoal {
  const WeightGoal(this.index);

  final int index;

  static const options = [LoseWeight(), MaintainWeight(), GainWeight()];
}

final class LoseWeight extends WeightGoal {
  const LoseWeight() : super(0);
}

final class MaintainWeight extends WeightGoal {
  const MaintainWeight() : super(1);
}

final class GainWeight extends WeightGoal {
  const GainWeight() : super(2);
}

@immutable
final class WeightSelection {
  const WeightSelection._({
    required this.reference,
    required this.goal,
    required this.metric,
    required this.choice,
  });

  const WeightSelection.example()
    : this._(
        reference: 70,
        goal: const MaintainWeight(),
        metric: true,
        choice: null,
      );

  static const minimum = 20;
  static const maximum = 350;
  static const rulerPositions = maximum - minimum + 1;

  final int reference;
  final WeightGoal goal;
  final bool metric;
  final int? choice;

  int get kilograms => choice ?? reference;
  int get position => kilograms - minimum + 1;
  String get unit => metric ? 'kg' : 'lb';
  bool get matchesGoal => switch (goal) {
    LoseWeight() => kilograms < reference,
    MaintainWeight() => kilograms == reference,
    GainWeight() => kilograms > reference,
  };

  WeightSelection withReference(int value) => WeightSelection._(
    reference: RangeError.checkValueInInterval(value, minimum, maximum),
    goal: goal,
    metric: metric,
    choice: choice,
  );

  WeightSelection withGoal(WeightGoal value) => WeightSelection._(
    reference: reference,
    goal: value,
    metric: metric,
    choice: choice,
  );

  WeightSelection withMetric(bool value) => WeightSelection._(
    reference: reference,
    goal: goal,
    metric: value,
    choice: choice,
  );

  static int kilogramsAt(int position) {
    RangeError.checkValueInInterval(position, 1, rulerPositions);
    return position + minimum - 1;
  }

  WeightSelection moveTo(int position) {
    final value = kilogramsAt(position);
    return WeightSelection._(
      reference: reference,
      goal: goal,
      metric: metric,
      choice: value == reference ? null : value,
    );
  }

  String display(int value, {required bool portuguese}) {
    if (metric) return value.toString();
    final pounds = (value * 2.20462).toStringAsFixed(1);
    return portuguese ? pounds.replaceFirst('.', ',') : pounds;
  }
}
