import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../macros/macros_data.dart' show Nutrition;
import 'copy.dart';
import 'first_entry.dart';
import 'journey_widget.dart';
import 'macro_onboarding_widget.dart';
import 'nutrition_icon_widget.dart';

final class EntryActionsWidget extends StatelessWidget {
  const EntryActionsWidget({
    super.key,
    required this.title,
    required this.onPressed,
    this.secondary,
    this.onSecondary,
  });

  final String title;
  final String? secondary;
  final VoidCallback onPressed;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => BaseStepActionsWidget(
    fixed: true,
    primary: title,
    onPressed: onPressed,
    secondary: secondary,
    onSecondary: onSecondary,
    style: MacroAppearance.type(
      18,
      23,
      BaseThemeWidget.of(context).colors.contentInverse,
      weight: FontWeight.w800,
    ),
  );
}

final class MethodNoticeWidget extends StatelessWidget {
  const MethodNoticeWidget({super.key, required this.method});
  final int method;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FeatureIconWidget(method == 1 ? 2 : 3, size: 36),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: JourneyTextWidget(
            copy.methodHints.split(';')[method],
            23,
            29,
            bold: true,
          ),
        ),
        const SizedBox(height: 12),
        JourneyTextWidget(copy.manualNotice, 16, 23, muted: true),
        EntryActionsWidget(
          title: copy.methods.split(';').first,
          onPressed: () => Navigator.of(context).pop(true),
          secondary: MaterialLocalizations.of(context).cancelButtonLabel,
          onSecondary: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

final class BreakfastEditorWidget extends StatefulWidget {
  const BreakfastEditorWidget({super.key, required this.initial});
  final FirstEntry? initial;

  @override
  State<BreakfastEditorWidget> createState() => _BreakfastEditorWidgetState();
}

final class _BreakfastEditorWidgetState extends State<BreakfastEditorWidget> {
  final name = TextEditingController();
  final amount = TextEditingController();
  final calories = TextEditingController();
  final carbohydrate = TextEditingController();
  final protein = TextEditingController();
  final fat = TextEditingController();
  bool example = false;
  final errorAnchor = GlobalKey();
  bool invalid = false;
  bool initialized = false;
  bool closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      initialized = true;
      load(widget.initial);
    }
  }

  void load(FirstEntry? entry) {
    final copy = JourneyCopy.of(context);
    example = entry is YogurtExample;
    invalid = false;
    name.text = entry?.food.name ?? '';
    String input(double? value) {
      if (value == null) return '';
      final raw = value.toString().replaceFirst(RegExp(r'\.0$'), '');
      return copy.portuguese ? raw.replaceAll('.', ',') : raw;
    }

    amount.text = input(entry?.grams);
    final values = entry?.food.nutrition;
    calories.text = input(values?.calories);
    carbohydrate.text = input(values?.carbohydrate);
    protein.text = input(values?.protein);
    fat.text = input(values?.fat);
  }

  void changeServing(String _) {
    if (!example) {
      calories.clear();
      carbohydrate.clear();
      protein.clear();
      fat.clear();
    }
    setState(() => invalid = false);
  }

  @override
  void dispose() {
    for (final field in [name, amount, calories, carbohydrate, protein, fat]) {
      field.dispose();
    }
    super.dispose();
  }

  void close([FirstEntry? value]) {
    if (closing || ModalRoute.of(context)?.isCurrent != true) return;
    closing = true;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(value);
  }

  void review() {
    final grams = FirstEntry.parse(amount.text);
    if (name.text.trim().isNotEmpty && grams != null && grams > 0) {
      if (example) {
        close(YogurtExample(name.text, grams));
        return;
      }
      final energy = FirstEntry.parse(calories.text);
      final carbs = FirstEntry.parse(carbohydrate.text);
      final proteins = FirstEntry.parse(protein.text);
      final fats = FirstEntry.parse(fat.text);
      if (energy != null && carbs != null && proteins != null && fats != null) {
        close(
          ManualBreakfast(
            name.text.trim(),
            grams,
            Nutrition(energy, carbs, proteins, fats),
          ),
        );
        return;
      }
    }
    FocusScope.of(context).unfocus();
    setState(() => invalid = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = errorAnchor.currentContext;
      if (anchor != null) Scrollable.ensureVisible(anchor);
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final grams = FirstEntry.parse(amount.text);
    final base = YogurtExample(name.text).food;
    final sample = example && grams != null && grams > 0
        ? base.nutrition * (grams / base.quantity)
        : null;
    return BaseScaffoldWidget(
      minimum: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      header: Row(
        children: [
          BackButton(onPressed: close),
          Expanded(
            child: JourneyTextWidget(
              example ? copy.editExample : copy.methods.split(';').first,
              20,
              25,
              bold: true,
            ),
          ),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          JourneyTextWidget(
            example ? copy.baseServing : copy.explicitValues,
            15,
            21,
            muted: true,
          ),
          TextButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() => load(example ? null : YogurtExample(copy.yogurt)));
            },
            child: Text(
              example ? copy.methods.split(';').first : copy.useYogurt,
            ),
          ),
          for (final (controller, label) in [
            (name, copy.entryFood),
            (amount, copy.entryAmount),
            if (!example) ...[
              (calories, copy.entryEnergy),
              (carbohydrate, '${copy.entryCarbs} (g)'),
              (protein, '${copy.entryProtein} (g)'),
              (fat, '${copy.entryFat} (g)'),
            ],
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                key: ObjectKey(controller),
                controller: controller,
                readOnly: example && controller == name,
                decoration: InputDecoration(labelText: label, filled: true),
                keyboardType: controller == name
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(decimal: true),
                onChanged: controller == amount || controller == name
                    ? changeServing
                    : (_) => setState(() => invalid = false),
                textInputAction:
                    controller == fat || (example && controller == amount)
                    ? TextInputAction.done
                    : TextInputAction.next,
              ),
            ),
          if (sample != null) ...[
            JourneyTextWidget(
              '${copy.entryNumber(sample.calories)} kcal',
              22,
              28,
              bold: true,
            ),
            JourneyTextWidget(
              copy.entryMacros(sample.carbohydrate, sample.protein, sample.fat),
              16,
              23,
            ),
          ],
          if (invalid)
            Semantics(
              key: errorAnchor,
              liveRegion: true,
              child: JourneyTextWidget(
                copy.missingNutrition,
                16,
                23,
                strong: true,
              ),
            ),
        ],
      ),
      footer: EntryActionsWidget(
        title: copy.reviewEntry,
        onPressed: review,
        secondary: MaterialLocalizations.of(context).cancelButtonLabel,
        onSecondary: close,
      ),
    );
  }
}

final class FirstDiaryWidget extends StatelessWidget {
  const FirstDiaryWidget({
    super.key,
    required this.session,
    required this.back,
    required this.finish,
    required this.premium,
  });

  final BreakfastSession session;
  final VoidCallback back, finish, premium;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final total = session.journal.total(session.day);
    return BaseScaffoldWidget(
      minimum: const EdgeInsets.fromLTRB(20, 44, 20, 24),
      header: Row(
        children: [
          BackButton(onPressed: back),
          Expanded(child: JourneyTextWidget(copy.diary, 23, 30, bold: true)),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          JourneyTextWidget(copy.localDiary, 16, 23, muted: true),
          const SizedBox(height: 28),
          if (session.saved) ...[
            JourneyTextWidget(copy.dailyTotal, 16, 22),
            JourneyTextWidget(
              '${copy.entryNumber(total.calories)} kcal',
              36,
              44,
              bold: true,
            ),
            const SizedBox(height: 16),
            for (final (label, grams) in [
              (copy.entryCarbs, total.carbohydrate),
              (copy.entryProtein, total.protein),
              (copy.entryFat, total.fat),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label),
                trailing: Text('${copy.entryNumber(grams)} g'),
              ),
          ] else
            JourneyTextWidget(copy.emptyDiary, 30, 36, bold: true),
          const Divider(height: 48),
          JourneyTextWidget(copy.breakfast, 22, 28, bold: true),
          for (final item in session.journal.items(session.day))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const NutritionIconWidget(Icons.local_cafe, size: 32),
              title: Text(item.food.name),
              subtitle: Text(
                '${copy.entryNumber(item.amount)} g · ${copy.entryNumber(item.value.calories)} kcal',
              ),
            ),
        ],
      ),
      footer: EntryActionsWidget(
        title: session.saved ? copy.finishEntry : copy.returnToEntry,
        onPressed: session.saved ? finish : back,
        secondary: copy.premiumDetails,
        onSecondary: premium,
      ),
    );
  }
}
