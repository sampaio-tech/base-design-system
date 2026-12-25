import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_artwork_widget.dart';
import 'kitchen_copy.dart';
import 'serving_controls_widget.dart';
import 'kitchen_parts_widget.dart';

final class IngredientWidget extends StatelessWidget {
  const IngredientWidget({
    super.key,
    required this.dish,
    required this.index,
    required this.portions,
    required this.checked,
    required this.toggle,
    this.bought = false,
    this.serving = false,
    this.dense = false,
  });
  final Dish dish;
  final int index, portions;
  final bool checked, bought, serving, dense;
  final VoidCallback? toggle;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final ingredient = c.ingredientsFor(dish)[index],
        measure = dish.measureAt(index),
        amount = c.amount(measure, portions);
    late final name = Text(
      ingredient,
      style: TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.normal,
        fontFamily: BaseThemeWidget.of(
          context,
        ).typography.familyFor(BaseTextRole.paragraphMedium),
        fontFamilyFallback: const ['Inter'],
        color: bought && checked
            ? colors.contentSecondary
            : colors.contentPrimary,
        decoration: bought && checked
            ? TextDecoration.lineThrough
            : TextDecoration.none,
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      enabled: toggle != null,
      label: '$ingredient, $amount',
      onTap: toggle,
      checked: checked,
      child: InkWell(
        excludeFromSemantics: true,
        onTap: toggle,
        child: serving
            ? ServingIngredientWidget(
                name: ingredient,
                amount: amount,
                checked: checked,
                index: index,
                pasta: dish is Pasta,
                dense: dense,
              )
            : Container(
                constraints: const BoxConstraints(minHeight: 48),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(width: .6, color: colors.borderOpaque),
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : BaseMotion.short.duration,
                      child: checked
                          ? const ProfileIconWidget(
                              Icons.check_circle,
                              size: 20,
                            )
                          : Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: colors.contentSecondary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: measure == null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                name,
                                JourneyTextWidget(amount, 14, 20, muted: true),
                              ],
                            )
                          : name,
                    ),
                    if (measure != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * .38,
                        ),
                        child: JourneyTextWidget(
                          amount,
                          14,
                          20,
                          tracking: -.22,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

final class RecipeTextEntryWidget extends StatelessWidget {
  const RecipeTextEntryWidget({
    super.key,
    required this.source,
    required this.initial,
    required this.changed,
    required this.close,
    required this.reviewExample,
  });

  final RecipeTextEntry source;
  final String initial;
  final ValueChanged<String> changed;
  final VoidCallback close;
  final VoidCallback reviewExample;

  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    return BaseScaffoldWidget(
      minimum: const EdgeInsets.fromLTRB(20, 47, 20, 32),
      header: Row(
        children: [
          Expanded(
            child: KitchenHeadingWidget(copy.options[source.paste ? 3 : 4]),
          ),
          CloseButton(onPressed: close),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          TextFormField(
            initialValue: initial,
            onChanged: changed,
            autocorrect: false,
            enableSuggestions: false,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              labelText: copy.recipeDraft,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          JourneyTextWidget(copy.draftNotice, 16, 23, muted: true),
          const SizedBox(height: 24),
          JourneyTextWidget(copy.separateRecipe, 15, 21, bold: true),
          const SizedBox(height: 6),
          KitchenHeadingWidget(copy.dishes.first),
          const SizedBox(height: 16),
        ],
      ),
      footer: ServingFooterWidget(
        open: reviewExample,
        label: copy.reviewExample,
        artwork: RecipeArtwork.book,
      ),
    );
  }
}

final class RecipeLinkReviewWidget extends StatelessWidget {
  const RecipeLinkReviewWidget(this.link, {super.key});
  final AcceptedRecipeLink link;

  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitchenHeadingWidget(link.host),
        const SizedBox(height: 12),
        JourneyTextWidget(copy.acceptedLink, 16, 23, bold: true),
        const SizedBox(height: 8),
        JourneyTextWidget(copy.separateExample, 16, 23, muted: true),
        const SizedBox(height: 20),
        ServingFooterWidget(
          open: () => Navigator.of(context).maybePop(true),
          label: copy.reviewExample,
          artwork: RecipeArtwork.book,
        ),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(false),
          child: Text(copy.cancel),
        ),
      ],
    );
  }
}

final class RecipeMethodWidget extends StatelessWidget {
  const RecipeMethodWidget({
    super.key,
    required this.stage,
    required this.dish,
    required this.photos,
    required this.name,
    required this.edit,
    required this.portions,
    required this.setPortions,
    required this.checked,
    required this.toggle,
    required this.section,
    required this.setSection,
    required this.open,
    required this.step,
    required this.clock,
    required this.start,
    required this.books,
    required this.shelf,
    required this.link,
    required this.localExample,
    required this.listed,
    required this.updateLink,
  });
  final KitchenStage stage;
  final Dish dish;
  final KitchenPhotos? photos;
  final String name;
  final VoidCallback? edit;
  final VoidCallback start;
  final int portions, section, step;
  final ValueChanged<int> setPortions, toggle, setSection;
  final Set<int> checked, books, listed;
  static const destinationIndices = [0, 5, 4];
  final RecipeShelf shelf;
  final ValueChanged<KitchenStage> open;
  final CookingClock clock;
  final RecipeLinkInput link;
  final bool localExample;
  final ValueChanged<String> updateLink;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        s = stage,
        colors = BaseThemeWidget.of(context).colors;
    final detail = s is DishDetail,
        save = s is SaveDish,
        select = s is GrocerySelection,
        preview = s is ImportPreview;
    final seconds = clock.left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (localExample) ...[
          JourneyTextWidget(c.exampleLabel, 15, 21, bold: true),
          const SizedBox(height: 12),
        ],
        if (s is CookingStep) ...[
          LinearProgressIndicator(
            value: (step + 1) / 4,
            color: colors.contentPrimary,
            backgroundColor: colors.borderOpaque,
            minHeight: 5,
          ),
          const SizedBox(height: 20),
          DishPhotoWidget(dish, photos, height: 174),
          const SizedBox(height: 18),
          KitchenHeadingWidget(c.titles(dish)[step], large: true),
          const SizedBox(height: 12),
          JourneyTextWidget(
            c.directions(dish, portions)[step],
            16,
            23,
            muted: true,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    alignment: AlignmentDirectional.centerStart,
                    fit: BoxFit.scaleDown,
                    child: JourneyTextWidget(
                      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
                      38,
                      46,
                      bold: true,
                      tracking: -1.5,
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: start,
                    child: JourneyTextWidget(
                      clock.running ? c.pause : c.start,
                      16,
                      22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          MemberNoteWidget(
            dish is Pasta ? c.tips[step] : c.demo,
            icon: Icons.water_drop,
          ),
        ] else if (s is ImportLink) ...[
          KitchenHeadingWidget(c.paste, large: true),
          const SizedBox(height: 14),
          JourneyTextWidget(c.publicLink, 16, 23, muted: true),
          const SizedBox(height: 10),
          KitchenSearchWidget(
            'https://example.org/…',
            updateLink,
            link: true,
            initial: link.value,
          ),
          const SizedBox(height: 16),
          if (link is EmptyRecipeLink) ...[
            DishPhotoWidget(dish, photos, height: 238),
            const SizedBox(height: 18),
            JourneyTextWidget(c.exampleLabel, 15, 21, bold: true),
            const SizedBox(height: 4),
            KitchenHeadingWidget(name),
            const SizedBox(height: 8),
            JourneyTextWidget(c.exampleContents, 16, 23, muted: true),
          ] else
            Semantics(
              liveRegion: true,
              child: JourneyTextWidget(
                link is AcceptedRecipeLink ? c.acceptedLink : c.invalidLink,
                16,
                23,
                bold: true,
              ),
            ),
        ] else if (detail || save) ...[
          DishPhotoWidget(dish, photos, height: 185, onTap: edit),
          const SizedBox(height: 16),
          InkWell(onTap: edit, child: KitchenHeadingWidget(name, large: true)),
          const SizedBox(height: 12),
          InkWell(
            onTap: localExample ? null : () => open(const ServingSize()),
            child: JourneyTextWidget(
              '${c.caption(dish, portions: detail ? portions : 2)} · ${save ? '6 ${c.ingredients.toLowerCase()}' : c.home}',
              16,
              23,
              muted: true,
              tracking: -.48,
            ),
          ),
          SizedBox(height: save ? 19 : 16),
          if (save) ...[
            KitchenHeadingWidget(c.destination),
            const SizedBox(height: 12),
            for (final i in destinationIndices)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OptionWidget(
                  title: shelf.books[i].title,
                  detail:
                      destinationIndices.any(
                        (other) =>
                            other != i &&
                            shelf.books[other].title == shelf.books[i].title,
                      )
                      ? c.recipes(shelf.books[i].count)
                      : null,
                  icon: i == 0
                      ? Icons.bolt
                      : i == 5
                      ? Icons.favorite
                      : Icons.star,
                  multiple: true,
                  selected: books.contains(i),
                  onTap: () => toggle(i),
                ),
              ),
          ] else ...[
            TrainingSegmentsWidget(
              labels: c.sections,
              index: section,
              onSelect: setSection,
            ),
            const SizedBox(height: 12),
            if (section == 1)
              for (final (i, item) in c.directions(dish, portions).indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: JourneyTextWidget(
                    '${i + 1}. $item',
                    16,
                    23,
                    muted: true,
                  ),
                ),
          ],
        ] else ...[
          DishRowWidget(
            dish,
            photos,
            title: name,
            portions: select || (s is ServingSize && dish is! Pasta)
                ? portions
                : 2,
            action: edit == null
                ? null
                : IconButton(
                    onPressed: edit,
                    tooltip: c.edit,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
          ),
          SizedBox(height: preview ? 12 : 3),
          if (preview) ...[
            const SizedBox(height: 10),
            KitchenHeadingWidget(c.ingredients),
            const SizedBox(height: 10),
          ] else
            Row(
              children: [
                Expanded(
                  child: KitchenHeadingWidget(
                    select ? '6 ${c.ingredients.toLowerCase()}' : c.entries[22],
                  ),
                ),
                if (select)
                  ActionChip(
                    shape: const StadiumBorder(),
                    side: BorderSide.none,
                    backgroundColor: colors.backgroundSecondary,
                    label: Text(c.servings(portions)),
                    onPressed: () => open(const ServingSize()),
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.backgroundSecondary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: '−',
                          onPressed: portions > 1
                              ? () => setPortions(portions - 1)
                              : null,
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                        Semantics(
                          liveRegion: true,
                          child: JourneyTextWidget('$portions', 16, 22),
                        ),
                        IconButton(
                          tooltip: '+',
                          onPressed: portions < 24
                              ? () => setPortions(portions + 1)
                              : null,
                          icon: const Icon(Icons.add, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
        if (select || preview || s is ServingSize || (detail && section == 0))
          for (int i = 0; i < 6; i++)
            IngredientWidget(
              dish: dish,
              index: i,
              portions: portions,
              checked: checked.contains(i),
              toggle: preview || (select && listed.contains(i))
                  ? null
                  : () => toggle(i),
            ),
        if (preview) ...[
          const SizedBox(height: 21),
          KitchenHeadingWidget(c.method),
          const SizedBox(height: 13),
          JourneyTextWidget(
            dish is Pasta ? c.first : c.directions(dish, portions).first,
            16,
            23,
            muted: true,
          ),
        ] else if (select || s is ServingSize) ...[
          const SizedBox(height: 24),
          MemberNoteWidget(
            select
                ? (listed.isEmpty ? c.unchecked : c.alreadyListed)
                : dish is Pasta
                ? c.adjustment(portions)
                : c.unknownAmount,
            icon: select ? Icons.check_circle : Icons.rice_bowl,
          ),
        ],
      ],
    );
  }
}

final class ServingRecipeWidget extends StatelessWidget {
  const ServingRecipeWidget({
    super.key,
    required this.dish,
    required this.photos,
    required this.name,
    required this.portions,
    required this.setPortions,
    required this.checked,
    required this.toggle,
  });
  final Dish dish;
  final KitchenPhotos? photos;
  final String name;
  final int portions;
  final Set<int> checked;
  final ValueChanged<int> setPortions, toggle;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    final ingredientCount = KitchenCopy.of(context).ingredientsFor(dish).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        RecipeImageWidget(dish, photos, height: 149),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(child: ServingTextWidget(name, 24, bold: true)),
            const SizedBox(width: 8),
            BaseIconWidget(
              BaseIconData.clock,
              size: 18,
              color: palette.secondary,
            ),
            const SizedBox(width: 8),
            ServingTextWidget('${dish.minutes} min', 15, muted: true),
          ],
        ),
        const SizedBox(height: 33),
        ServingCounterWidget(count: portions, change: setPortions),
        const SizedBox(height: 16),
        Divider(height: 1, color: palette.rule),
        for (int index = 0; index < ingredientCount; index++)
          IngredientWidget(
            dish: dish,
            index: index,
            portions: portions,
            checked: checked.contains(index),
            toggle: () => toggle(index),
            serving: true,
          ),
      ],
    );
  }
}

final class RecipeImageWidget extends StatelessWidget {
  const RecipeImageWidget(
    this.dish,
    this.photos, {
    super.key,
    required this.height,
    this.onTap,
  });
  final Dish dish;
  final KitchenPhotos? photos;
  final double height;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: height,
        child: OverflowBox(
          minWidth: 0,
          maxWidth: double.infinity,
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: DishPhotoWidget(
              dish,
              photos,
              height: height,
              radius: 0,
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
