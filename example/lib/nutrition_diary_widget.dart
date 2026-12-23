import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

@immutable
final class DiaryFood {
  const DiaryFood(
    this.name,
    this.amount,
    this.calories,
    this.carbohydrates,
    this.protein,
    this.fat,
  );
  final String name;
  final String amount;
  final int calories;
  final int carbohydrates;
  final int protein;
  final int fat;
}

@immutable
final class DiaryMeal {
  const DiaryMeal(this.name, this.icon, this.color, this.foods);
  final String name;
  final IconData icon;
  final Color color;
  final List<DiaryFood> foods;
  int get calories => foods.fold(0, (total, food) => total + food.calories);
  int get carbohydrates =>
      foods.fold(0, (total, food) => total + food.carbohydrates);
  int get protein => foods.fold(0, (total, food) => total + food.protein);
  int get fat => foods.fold(0, (total, food) => total + food.fat);
}

final class NutritionDiaryWidget extends StatefulWidget {
  const NutritionDiaryWidget({super.key, required this.onCatalogPressed});
  final VoidCallback onCatalogPressed;

  @override
  State<NutritionDiaryWidget> createState() => _NutritionDiaryWidgetState();
}

final class _NutritionDiaryWidgetState extends State<NutritionDiaryWidget> {
  static const _initialMeals = [
    DiaryMeal('Breakfast', Icons.local_cafe_rounded, Color(0xFF93643F), [
      DiaryFood('Greek yogurt', '170 g', 150, 15, 12, 2),
      DiaryFood('Banana', '1 medium', 100, 30, 1, 0),
    ]),
    DiaryMeal('Lunch', Icons.restaurant_rounded, Color(0xFFDC8525), [
      DiaryFood('Grilled chicken', '150 g', 320, 8, 45, 12),
    ]),
    DiaryMeal('Dinner', Icons.room_service_rounded, Color(0xFF8C8C8C), []),
    DiaryMeal('Snacks', Icons.eco_rounded, Color(0xFFE04836), []),
  ];

  List<DiaryMeal> _meals = _initialMeals;
  int _dayOffset = 0;
  bool _organizing = false;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final foods = _meals.expand((meal) => meal.foods);
    final calories = foods.fold(0, (total, food) => total + food.calories);
    final carbohydrates = foods.fold(
      0,
      (total, food) => total + food.carbohydrates,
    );
    final protein = foods.fold(0, (total, food) => total + food.protein);
    final fat = foods.fold(0, (total, food) => total + food.fat);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            BaseNavigationHeaderWidget(
              title: _dayOffset == 0
                  ? 'Today'
                  : _dayOffset == -1
                  ? 'Yesterday'
                  : _dayOffset == 1
                  ? 'Tomorrow'
                  : 'Day ${_dayOffset > 0 ? '+' : ''}$_dayOffset',
              actions: [
                BaseButtonWidget.icon(
                  icon: Icons.chevron_left,
                  semanticLabel: 'Previous day',
                  size: BaseButtonSize.compact,
                  onPressed: () => setState(() => _dayOffset--),
                ),
                BaseButtonWidget.icon(
                  icon: Icons.chevron_right,
                  semanticLabel: 'Next day',
                  size: BaseButtonSize.compact,
                  onPressed: () => setState(() => _dayOffset++),
                ),
                BaseButtonWidget.icon(
                  icon: Icons.search,
                  semanticLabel: 'Open component catalog',
                  size: BaseButtonSize.compact,
                  onPressed: widget.onCatalogPressed,
                ),
              ],
            ),
            const SizedBox(height: 18),
            BaseCardWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: BaseTextWidget(
                          'Calories consumed',
                          role: BaseTextRole.labelMedium,
                        ),
                      ),
                      BaseTextWidget('$calories', role: BaseTextRole.display),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(top: 14),
                        child: BaseTextWidget(
                          'kcal',
                          role: BaseTextRole.labelMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BaseProgressWidget(
                    segments: [
                      BaseProgressSegment(
                        value: carbohydrates.toDouble(),
                        color: colors.accent,
                      ),
                      BaseProgressSegment(
                        value: protein.toDouble(),
                        color: colors.positive,
                      ),
                      BaseProgressSegment(
                        value: fat.toDouble(),
                        color: colors.warning,
                      ),
                    ],
                    semanticLabel:
                        'Carbohydrates $carbohydrates grams, protein $protein grams, fat $fat grams',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DiaryMetricWidget(
                          label: 'Carbs',
                          value: carbohydrates,
                          color: colors.accent,
                        ),
                      ),
                      Expanded(
                        child: DiaryMetricWidget(
                          label: 'Protein',
                          value: protein,
                          color: colors.positive,
                        ),
                      ),
                      Expanded(
                        child: DiaryMetricWidget(
                          label: 'Fat',
                          value: fat,
                          color: colors.warning,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            BaseSectionHeaderWidget(
              title: 'Meals',
              trailing: BaseButtonWidget.label(
                label: _organizing ? 'Done' : 'Organize',
                icon: Icons.swap_vert_rounded,
                kind: BaseButtonKind.secondary,
                size: BaseButtonSize.compact,
                onPressed: () => setState(() => _organizing = !_organizing),
              ),
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < _meals.length; index++) ...[
              DiaryMealWidget(
                meal: _meals[index],
                isOrganizing: _organizing,
                onAddPressed: () => _addFood(index),
                onRemovePressed: (food) => _removeFood(index, food),
              ),
              if (index < _meals.length - 1)
                Divider(height: 1, color: colors.borderOpaque),
            ],
          ],
        ),
      ),
    );
  }

  void _addFood(int index) {
    final meal = _meals[index];
    setState(
      () => _meals = [
        for (var current = 0; current < _meals.length; current++)
          if (current == index)
            DiaryMeal(meal.name, meal.icon, meal.color, [
              ...meal.foods,
              const DiaryFood('Apple', '1 medium', 95, 25, 0, 0),
            ])
          else
            _meals[current],
      ],
    );
  }

  void _removeFood(int index, DiaryFood food) {
    final meal = _meals[index];
    final position = meal.foods.indexOf(food);
    setState(
      () => _meals = [
        for (var current = 0; current < _meals.length; current++)
          if (current == index)
            DiaryMeal(meal.name, meal.icon, meal.color, [
              for (
                var foodIndex = 0;
                foodIndex < meal.foods.length;
                foodIndex++
              )
                if (foodIndex != position) meal.foods[foodIndex],
            ])
          else
            _meals[current],
      ],
    );
  }
}

final class DiaryMetricWidget extends StatelessWidget {
  const DiaryMetricWidget({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          SizedBox.square(
            dimension: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: BaseTextWidget(
              label,
              role: BaseTextRole.paragraphSmall,
              tone: BaseTextTone.secondary,
            ),
          ),
        ],
      ),
      const SizedBox(height: 2),
      BaseTextWidget('$value g', role: BaseTextRole.headingSmall),
    ],
  );
}

final class DiaryMealWidget extends StatelessWidget {
  const DiaryMealWidget({
    super.key,
    required this.meal,
    required this.isOrganizing,
    required this.onAddPressed,
    required this.onRemovePressed,
  });
  final DiaryMeal meal;
  final bool isOrganizing;
  final VoidCallback onAddPressed;
  final ValueChanged<DiaryFood> onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      children: [
        BaseListItemWidget(
          title: meal.name,
          subtitle: meal.foods.isEmpty
              ? null
              : 'C ${meal.carbohydrates} g  P ${meal.protein} g  F ${meal.fat} g',
          leading: SizedBox.square(
            dimension: 40,
            child: Icon(meal.icon, color: meal.color, size: 32),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (meal.foods.isNotEmpty) ...[
                BaseTextWidget(
                  '${meal.calories} kcal',
                  role: BaseTextRole.labelMedium,
                ),
                const SizedBox(width: 8),
              ],
              BaseButtonWidget.icon(
                icon: Icons.add,
                semanticLabel: 'Add food to ${meal.name}',
                kind: BaseButtonKind.primary,
                size: BaseButtonSize.compact,
                onPressed: onAddPressed,
              ),
            ],
          ),
        ),
        if (meal.foods.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 52, bottom: 8),
            child: Column(
              children: [
                for (var index = 0; index < meal.foods.length; index++) ...[
                  BaseListItemWidget(
                    title: meal.foods[index].name,
                    titleRole: BaseTextRole.paragraphMedium,
                    subtitle: meal.foods[index].amount,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BaseTextWidget(
                          '${meal.foods[index].calories} kcal',
                          role: BaseTextRole.paragraphSmall,
                        ),
                        const SizedBox(width: 8),
                        if (isOrganizing)
                          BaseButtonWidget.icon(
                            icon: Icons.remove_circle_outline,
                            semanticLabel: 'Remove ${meal.foods[index].name}',
                            kind: BaseButtonKind.tertiary,
                            size: BaseButtonSize.compact,
                            onPressed: () => onRemovePressed(meal.foods[index]),
                          )
                        else
                          SizedBox.square(
                            dimension: 32,
                            child: Icon(
                              Icons.drag_handle_rounded,
                              color: colors.contentSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (index < meal.foods.length - 1)
                    Divider(height: 1, color: colors.borderOpaque),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
