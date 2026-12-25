import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_artwork_widget.dart';
import 'serving_controls_widget.dart';
import 'kitchen_copy.dart';
import 'kitchen_parts_widget.dart';
import 'recipe_method_widget.dart';

final class MealPlanWidget extends StatelessWidget {
  const MealPlanWidget({
    super.key,
    required this.plan,
    required this.day,
    required this.setDay,
    required this.edit,
    required this.select,
    required this.photos,
    required this.title,
  });
  final MealPlan plan;
  final int day;
  final ValueChanged<int> setDay, edit;
  final ValueChanged<Dish> select;
  final String Function(Dish) title;
  final KitchenPhotos? photos;

  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final week = MealWeekDates(day);
    final dates = List.generate(7, week.dateAt, growable: false);
    final calendar = MaterialLocalizations.of(context);
    final meals = [for (int i = 0; i < 3; i++) plan.at(day, i)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: KitchenHeadingWidget(c.range(dates.first, dates.last)),
            ),
            for (final direction in [-1, 1])
              IconButton(
                tooltip: direction < 0 ? c.previousWeek : c.nextWeek,
                style: const ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.padded,
                  visualDensity: VisualDensity.standard,
                ),
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                color: colors.contentPrimary,
                onPressed: () => setDay(day + direction * 7),
                icon: Icon(
                  direction < 0 ? Icons.chevron_left : Icons.chevron_right,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            for (final (i, date) in dates.indexed)
              Expanded(
                child: Semantics(
                  key: ValueKey(date),
                  container: true,
                  label: calendar.formatFullDate(date),
                  selected: day == week.monday + i,
                  button: true,
                  child: InkWell(
                    onTap: () => setDay(week.monday + i),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : BaseMotion.short.duration,
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: day == week.monday + i
                            ? colors.contentPrimary
                            : null,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: ExcludeSemantics(
                        child: Column(
                          children: [
                            for (final text in [c.weekdays[i], '${date.day}'])
                              Text(
                                text,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: RegExp('[0-9]').hasMatch(text)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: day == week.monday + i
                                      ? colors.contentInverse
                                      : colors.contentPrimary,
                                  fontSize:
                                      text.length == 1 &&
                                          !RegExp('[0-9]').hasMatch(text)
                                      ? 13
                                      : 16,
                                  height: 1.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (final (i, meal) in meals.indexed) ...[
          const SizedBox(height: 22),
          InkWell(
            onTap: () => edit(i),
            child: KitchenHeadingWidget(c.meals[i]),
          ),
          const SizedBox(height: 10),
          if (meal == null)
            OutlinedButton(onPressed: () => edit(i), child: Text(c.add))
          else
            DishRowWidget(
              meal,
              photos,
              title: title(meal),
              divider: false,
              onTap: () => select(meal),
              action: IconButton(
                tooltip: c.meals[i],
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                color: colors.contentPrimary,
                onPressed: () => edit(i),
                icon: const Icon(Icons.chevron_right),
              ),
            ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

final class GroceryWidget extends StatelessWidget {
  const GroceryWidget({
    super.key,
    required this.basket,
    required this.group,
    required this.onGroup,
    required this.toggle,
    required this.title,
  });
  final GroceryBasket basket;
  final int group;
  final ValueChanged<int> onGroup;
  final void Function(GroceryBatch, int) toggle;
  final String Function(Dish) title;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final batches = basket.batches;
    final multiple = batches.length > 1;
    final done = batches.fold<int>(
      0,
      (sum, batch) => sum + batch.checked.length,
    );
    final total = batches.fold<int>(
      0,
      (sum, batch) => sum + batch.items.length,
    );
    final sections = [
      for (final batch in batches) (batch: batch, aisles: batch.sections),
    ];
    final groups = [
      if (group == 1)
        for (final batch in batches)
          (
            heading: title(batch.dish),
            batch: batch,
            indices: batch.items.toList(),
          )
      else
        for (final aisle in GroceryAisle.order)
          for (final entry in sections)
            for (final section in entry.aisles)
              if (section.aisle == aisle)
                (
                  heading: c.aisle(aisle),
                  batch: entry.batch,
                  indices: section.indices,
                ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrainingSegmentsWidget(
          labels: c.grouping,
          index: group,
          onSelect: onGroup,
        ),
        const SizedBox(height: 27),
        Row(
          children: [
            Expanded(child: KitchenHeadingWidget(c.week)),
            KitchenHeadingWidget(
              '$done ${JourneyCopy.of(context).ofWord} $total',
            ),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 5,
          color: colors.contentPrimary,
          backgroundColor: colors.borderOpaque,
        ),
        for (final section in groups) ...[
          const SizedBox(height: 22),
          KitchenHeadingWidget(section.heading),
          if (multiple)
            JourneyTextWidget(
              group == 0
                  ? '${title(section.batch.dish)} · ${c.servings(section.batch.servings)}'
                  : c.servings(section.batch.servings),
              14,
              20,
            ),
          const SizedBox(height: 10),
          for (final item in section.indices)
            IngredientWidget(
              key: ValueKey((section.batch.identity, item)),
              dish: section.batch.dish,
              index: item,
              portions: section.batch.servings,
              checked: section.batch.checked.contains(item),
              bought: true,
              toggle: () => toggle(section.batch, item),
            ),
        ],
        const SizedBox(height: 21),
        MemberNoteWidget(
          multiple && done < total
              ? c.remainingItems(total - done)
              : c.missing(
                  total - done,
                  batches.first.dish,
                  title(batches.first.dish),
                ),
          icon: Icons.check_circle,
        ),
      ],
    );
  }
}

final class PlannedRecipeSheetWidget extends StatelessWidget {
  const PlannedRecipeSheetWidget({
    super.key,
    required this.choices,
    required this.title,
  });
  final List<MealSlot> choices;
  final String Function(Dish) title;

  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final day = choices.first.day;
    final date = MealWeekDates(day).dateAt(day % 7);
    final palette = ServingPalette.of(context);
    void close(MealSlot? choice) {
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.of(context, rootNavigator: true).pop(choice);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const KitchenArtworkWidget(RecipeArtwork.groceries),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                header: true,
                child: ServingTextWidget(
                  copy.choosePlannedRecipe,
                  22,
                  bold: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ServingTextWidget(
          MaterialLocalizations.of(context).formatFullDate(date),
          16,
          muted: true,
        ),
        const SizedBox(height: 12),
        for (final choice in choices) ...[
          Divider(height: 1, color: palette.rule),
          ListTile(
            key: ValueKey((choice.day, choice.meal)),
            contentPadding: EdgeInsets.zero,
            minTileHeight: 68,
            minVerticalPadding: 10,
            title: ServingTextWidget(
              copy.meals[choice.meal],
              14,
              accent: true,
              bold: true,
            ),
            subtitle: ServingTextWidget(title(choice.dish), 17, bold: true),
            trailing: Icon(Icons.chevron_right, color: palette.action),
            onTap: () => close(choice),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => close(null),
          child: ServingTextWidget(copy.cancel, 16, bold: true),
        ),
      ],
    );
  }
}

final class GenerateListWidget extends StatelessWidget {
  const GenerateListWidget({
    super.key,
    required this.generate,
    required this.focusNode,
    required this.style,
    required this.meals,
    required this.day,
  });
  final VoidCallback generate;
  final FocusNode focusNode;
  final TextStyle style;
  final MealPlan meals;
  final int day;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 21),
      child: BasePressButtonWidget(
        style: FilledButton.styleFrom(
          backgroundColor: colors.contentPrimary,
          foregroundColor: colors.contentInverse,
          textStyle: style,
          minimumSize: const Size(0, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        focusNode: focusNode,
        onPressed: meals.choicesFor(day).isEmpty ? null : generate,
        child: Text(c.generate),
      ),
    );
  }
}
