final class MeasurementSeries {
  const MeasurementSeries() : kilograms = const [];
  const MeasurementSeries._(this.kilograms);

  final List<double> kilograms;

  static double? parse(String input) {
    final text = input.trim().replaceAll(',', '.');
    if (!RegExp(r'^(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)$').hasMatch(text)) {
      return null;
    }
    final value = double.tryParse(text);
    return value != null && _valid(value) ? value : null;
  }

  static bool _valid(double value) => value >= .1 && value < 1000;

  MeasurementSeries append(double value) {
    if (!_valid(value)) throw ArgumentError.value(value);
    return MeasurementSeries._(List.unmodifiable([...kilograms, value]));
  }

  double get minimum => kilograms.reduce((a, b) => a < b ? a : b);
  double get maximum => kilograms.reduce((a, b) => a > b ? a : b);

  List<double> get points {
    if (kilograms.isEmpty) return const [];
    final low = minimum;
    final high = maximum;
    return List.unmodifiable([
      for (final value in kilograms)
        high == low ? .5 : .1 + .8 * ((value - low) / (high - low)),
    ]);
  }
}
