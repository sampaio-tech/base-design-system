import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/copy.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'kitchen_data.dart';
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
    required this.generate,
    required this.style,
  });
  final MealPlan plan;
  final int day;
  final ValueChanged<int> setDay, edit;
  final ValueChanged<Dish> select;
  final String Function(Dish) title;
  final KitchenPhotos? photos;
  final VoidCallback generate;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final monday = day - day % 7, first = DateTime(2025, 5, 12 + monday);
    final meals = [for (int i = 0; i < 3; i++) plan.at(day, i)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: KitchenHeadingWidget(
                c.range(first, first.add(const Duration(days: 6))),
              ),
            ),
            for (final direction in [-1, 1])
              IconButton(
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
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Semantics(
                  selected: day == monday + i,
                  button: true,
                  child: InkWell(
                    onTap: () => setDay(monday + i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: day == monday + i ? colors.contentPrimary : null,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        children: [
                          for (final text in [
                            c.weekdays[i],
                            '${DateTime(2025, 5, 12 + monday + i).day}',
                          ])
                            Text(
                              text,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: day == monday + i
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
                onPressed: () => edit(i),
                icon: const Icon(Icons.chevron_right),
              ),
            ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.contentPrimary,
            foregroundColor: colors.contentInverse,
            textStyle: style,
            minimumSize: const Size(0, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: meals.nonNulls.isEmpty ? null : generate,
          child: Text(c.generate),
        ),
      ],
    );
  }
}

final class GroceryWidget extends StatelessWidget {
  const GroceryWidget({
    super.key,
    required this.batch,
    required this.group,
    required this.onGroup,
    required this.toggle,
    required this.title,
  });
  final GroceryBatch batch;
  final int group;
  final ValueChanged<int> onGroup, toggle;
  final String title;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final done = batch.checked.length, total = batch.items.length;
    final groups = group == 1
        ? [batch.items.toList()]
        : const [
            [1, 4],
            [0, 2, 5],
            [3],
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
        for (final (i, items) in groups.indexed)
          if (items.any(batch.items.contains)) ...[
            const SizedBox(height: 22),
            KitchenHeadingWidget(group == 1 ? title : c.aisles[i]),
            const SizedBox(height: 10),
            for (final item in items.where(batch.items.contains))
              IngredientWidget(
                dish: batch.dish,
                index: item,
                portions: batch.servings,
                checked: batch.checked.contains(item),
                bought: true,
                toggle: () => toggle(item),
              ),
          ],
        const SizedBox(height: 21),
        MemberNoteWidget(
          c.missing(total - done, title),
          icon: Icons.check_circle,
        ),
      ],
    );
  }
}
