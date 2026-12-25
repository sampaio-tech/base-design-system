import 'package:flutter/foundation.dart';

@immutable
sealed class LunchPlan {
  const LunchPlan();

  Set<int> get days;

  LunchSelection get draft => switch (this) {
    PendingLunchPlan() => const LunchSelection.suggested(),
    _ => LunchSelection._(days),
  };
}

final class PendingLunchPlan extends LunchPlan {
  const PendingLunchPlan();

  @override
  Set<int> get days => const {};
}

final class DeferredLunchPlan extends LunchPlan {
  const DeferredLunchPlan();

  @override
  Set<int> get days => const {};
}

final class ConfirmedLunchPlan extends LunchPlan {
  const ConfirmedLunchPlan._(this.days);

  @override
  final Set<int> days;
}

@immutable
final class LunchSelection {
  const LunchSelection.suggested() : days = const {0, 1, 2, 3};
  const LunchSelection._(this.days);

  final Set<int> days;

  LunchSelection toggle(int day) {
    RangeError.checkValueInInterval(day, 0, 6, 'day');
    final updated = {...days};
    if (!updated.add(day)) updated.remove(day);
    return LunchSelection._(Set.unmodifiable(updated));
  }

  LunchPlan confirm() =>
      days.isEmpty ? const DeferredLunchPlan() : ConfirmedLunchPlan._(days);
}
