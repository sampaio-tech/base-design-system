sealed class MenuMeasurement {
  const MenuMeasurement(this.amount, this.imperial)
    : assert(amount >= 1 && amount <= 300);

  final int amount;
  final bool imperial;

  MenuMeasurement update({int? amount, bool? imperial});
}

final class MenuWeight extends MenuMeasurement {
  const MenuWeight({int kilograms = 70, bool imperial = false})
    : super(kilograms, imperial);

  @override
  MenuWeight update({int? amount, bool? imperial}) => MenuWeight(
    kilograms: amount ?? this.amount,
    imperial: imperial ?? this.imperial,
  );

  static double pounds(int kilograms) => kilograms / 0.45359237;
}

final class MenuHeight extends MenuMeasurement {
  const MenuHeight({int centimeters = 175, bool imperial = false})
    : super(centimeters, imperial);

  @override
  MenuHeight update({int? amount, bool? imperial}) => MenuHeight(
    centimeters: amount ?? this.amount,
    imperial: imperial ?? this.imperial,
  );

  static ({int feet, double inches}) split(int centimeters) {
    final tenths = (centimeters * 10 / 2.54).round();
    return (feet: tenths ~/ 120, inches: (tenths % 120) / 10);
  }
}
