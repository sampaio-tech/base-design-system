import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import 'kitchen_artwork_widget.dart';
import 'kitchen_copy.dart';
import 'kitchen_data.dart';
import 'recipe_method_widget.dart';
import 'serving_controls_widget.dart';

final class RecipeOverviewWidget extends StatelessWidget {
  const RecipeOverviewWidget({
    super.key,
    required this.dish,
    required this.title,
    required this.photos,
    required this.portions,
    required this.checked,
    required this.toggle,
    required this.edit,
    required this.onPortions,
    required this.section,
    required this.select,
  });
  final Dish dish;
  final String title;
  final KitchenPhotos? photos;
  final int portions, section;
  final Set<int> checked;
  final ValueChanged<int> toggle, select;
  final VoidCallback edit, onPortions;
  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final palette = ServingPalette.of(context);
    final ingredients = copy.ingredientsFor(dish);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        RecipeImageWidget(dish, photos, height: 165, onTap: edit),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: edit,
                child: ServingTextWidget(title, 27, bold: true),
              ),
            ),
            RecipeEditWidget(edit: edit),
          ],
        ),
        InkWell(
          onTap: onPortions,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Wrap(
              runAlignment: WrapAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BaseIconWidget(
                      BaseIconData.clock,
                      color: palette.secondary,
                      size: 19,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: ServingTextWidget(
                        '${dish.minutes} min · ${copy.home}',
                        14,
                        muted: true,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: ServingTextWidget(
                        copy.servings(portions),
                        15,
                        bold: true,
                        accent: true,
                      ),
                    ),
                    BaseIconWidget(
                      BaseIconData.following,
                      size: 26,
                      color: palette.action,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            for (final (index, label) in copy.sections.indexed)
              Expanded(
                child: RecipeTabWidget(
                  label: label,
                  selected: index == section,
                  onPressed: () => select(index),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        if (section == 0)
          for (int index = 0; index < ingredients.length; index++)
            IngredientWidget(
              dish: dish,
              index: index,
              portions: portions,
              checked: checked.contains(index),
              toggle: () => toggle(index),
              serving: true,
              dense: true,
            )
        else
          for (final (index, direction)
              in copy.directions(dish, portions).indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 14 : 21),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.tint,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ServingTextWidget(
                        '${index + 1}',
                        15,
                        bold: true,
                        accent: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 3, end: 8),
                      child: ServingTextWidget(direction, 16, height: 1.44),
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 10),
      ],
    );
  }
}

final class RecipeTabWidget extends StatelessWidget {
  const RecipeTabWidget({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: selected ? 3 : 1,
                color: selected ? palette.action : palette.rule,
              ),
            ),
          ),
          child: ServingTextWidget(
            label,
            17,
            bold: true,
            center: true,
            accent: selected,
            muted: !selected,
          ),
        ),
      ),
    );
  }
}

final class CookingGuideWidget extends StatelessWidget {
  const CookingGuideWidget({
    super.key,
    required this.dish,
    required this.photos,
    required this.portions,
    required this.step,
    required this.clock,
    required this.start,
  });
  final Dish dish;
  final KitchenPhotos? photos;
  final int portions, step;
  final CookingClock clock;
  final VoidCallback start;
  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 17),
        RecipeImageWidget(dish, photos, height: 174),
        const SizedBox(height: 18),
        ServingTextWidget(copy.titles(dish)[step], 29, bold: true),
        const SizedBox(height: 17),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: ServingTextWidget(
            copy.directions(dish, portions)[step],
            18,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 28),
        CookingTimerWidget(clock: clock, start: start),
        const SizedBox(height: 36),
        Row(
          children: [
            if (dish is Pasta) ...[
              if (step == 0)
                const KitchenArtworkWidget(RecipeArtwork.cup, size: 45)
              else
                IngredientSpotWidget(switch (step) {
                  1 => 1,
                  2 => 2,
                  _ => 4,
                }),
              const SizedBox(width: 15),
            ],
            Expanded(
              child: ServingTextWidget(
                dish is Pasta ? copy.tips[step] : copy.demo,
                16,
                height: 1.5,
                muted: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

final class CookingTimerWidget extends StatelessWidget {
  const CookingTimerWidget({
    super.key,
    required this.clock,
    required this.start,
  });
  final CookingClock clock;
  final VoidCallback start;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    final copy = KitchenCopy.of(context);
    final display =
        '${(clock.left ~/ 60).toString().padLeft(2, "0")}:${(clock.left % 60).toString().padLeft(2, "0")}';
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    return Container(
      decoration: BoxDecoration(
        color: palette.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Wrap(
        spacing: 6,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BaseIconWidget(
                    BaseIconData.timer,
                    size: 22,
                    color: palette.action,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: ServingTextWidget(
                      copy.timerLabel,
                      15,
                      bold: true,
                      accent: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: ServingTextWidget(display, 41, bold: true),
              ),
            ],
          ),
          FilledButton.icon(
            onPressed: start,
            style: FilledButton.styleFrom(
              minimumSize: const Size(131, 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              animationDuration: duration,
              backgroundColor: clock.running
                  ? palette.action
                  : BaseThemeWidget.of(context).colors.backgroundPrimary,
              foregroundColor: clock.running
                  ? palette.onAction
                  : palette.action,
            ),
            icon: BaseIconWidget(
              clock.running ? BaseIconData.pause : BaseIconData.play,
              size: 21,
              color: clock.running ? palette.onAction : palette.action,
            ),
            label: ServingTextWidget(
              clock.running ? copy.pause : copy.start,
              16,
              bold: true,
              onAction: clock.running,
              accent: !clock.running,
            ),
          ),
        ],
      ),
    );
  }
}
