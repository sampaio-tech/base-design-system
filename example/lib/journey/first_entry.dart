import 'package:flutter/foundation.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart';

@immutable
sealed class FirstEntry {
  const FirstEntry(this.grams);
  final double grams;
  Food get food;

  static double? parse(String input) {
    final text = input.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) return null;
    final value = double.tryParse(text);
    return value != null && value.isFinite ? value : null;
  }

  Entry forDay(DateTime day) => Entry(day, const Breakfast(), food, grams);
}

final class YogurtExample extends FirstEntry {
  const YogurtExample(this.name, [super.grams = 170]);
  final String name;

  @override
  Food get food => Food(
    name,
    'Example',
    170,
    'g',
    const Nutrition(150, 20, 12, 2),
    Illustration.cup,
  );
}

final class ManualBreakfast extends FirstEntry {
  const ManualBreakfast(this.name, super.grams, this.nutrition);
  final String name;
  final Nutrition nutrition;

  @override
  Food get food =>
      Food(name, 'Manual', grams, 'g', nutrition, Illustration.cup);
}

@immutable
final class BreakfastSession {
  const BreakfastSession(
    this.day, {
    this.draft,
    this.journal = const Journal.empty(),
  });
  final DateTime day;
  final FirstEntry? draft;
  final Journal journal;

  bool get saved => journal.entries.isNotEmpty;

  BreakfastSession review(FirstEntry value) =>
      saved ? this : BreakfastSession(day, draft: value);

  BreakfastSession confirm() {
    final value = draft;
    if (saved || value == null) return this;
    return BreakfastSession(
      day,
      draft: value,
      journal: journal.add(value.forDay(day)),
    );
  }
}
