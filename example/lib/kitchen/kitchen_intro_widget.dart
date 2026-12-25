import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'kitchen_copy.dart';
import 'kitchen_data.dart';
import 'kitchen_parts_widget.dart';

final class KitchenIntroWidget extends StatelessWidget {
  const KitchenIntroWidget({
    super.key,
    required this.stage,
    required this.original,
    required this.photos,
    required this.dish,
    required this.selected,
    required this.onChoice,
    required this.pick,
    required this.open,
    required this.book,
    required this.additions,
    required this.changeSuggestion,
    required this.explain,
  });
  final KitchenStage stage;
  final bool original;
  final KitchenPhotos? photos;
  final Dish dish;
  final Set<int> selected;
  final RecipeBook book;
  final Set<Dish> additions;
  final ValueChanged<int> onChoice;
  final ValueChanged<Dish> pick, changeSuggestion;
  final ValueChanged<KitchenStage> open;
  final ValueChanged<String> explain;
  @override
  Widget build(BuildContext context) {
    final s = stage,
        c = KitchenCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final providerStyle = TextStyle(
      fontFamily: BaseThemeWidget.of(
        context,
      ).typography.familyFor(BaseTextRole.labelMedium),
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
    final labels = switch (s) {
      CookingGoals() => c.goals,
      CookingDays() => c.days,
      RecipeSources() => c.sources,
      FirstBook() => [c.books[0], c.books[4], c.books[5]],
      _ => const <String>[],
    };
    final icons = switch (s) {
      CookingGoals() => [
        Icons.apple,
        Icons.track_changes,
        Icons.rice_bowl,
        Icons.description,
        Icons.check_circle,
        Icons.star,
      ],
      CookingDays() => [
        Icons.egg,
        Icons.rice_bowl,
        Icons.bakery_dining,
        Icons.breakfast_dining,
      ],
      RecipeSources() => [
        Icons.description,
        Icons.camera_alt,
        Icons.grass,
        Icons.favorite,
        Icons.star,
      ],
      _ => [Icons.bolt, Icons.star, Icons.favorite],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s is KitchenWelcome) ...[
          DishPhotoWidget(
            dish,
            photos,
            height: 366,
            label: '${dish.minutes} ${c.minutes}',
          ),
          const SizedBox(height: 18),
          JourneyTextWidget(c.welcome, 40, 42, bold: true, tracking: -2.1),
          const SizedBox(height: 12),
          JourneyTextWidget(c.intro, 16, 23, muted: true),
        ] else if (s is KitchenQuestion) ...[
          KitchenHeadingWidget(c.questions[s.index - 1], large: true),
          const SizedBox(height: 14),
          JourneyTextWidget(c.hints[s.index - 1], 16, 23, muted: true),
          SizedBox(height: s is FirstBook ? 27 : 26),
          if (s is FirstBook) DishRowWidget(dish, photos, divider: false),
          for (final (i, label) in labels.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OptionWidget(
                title: label,
                icon: icons[i],
                multiple: s is CookingGoals || s is RecipeSources,
                selected: selected.contains(i),
                onTap: () => onChoice(i),
              ),
            ),
          if (s is CookingDays || s is FirstBook) ...[
            const SizedBox(height: 13),
            MemberNoteWidget(
              s is CookingDays ? c.quick : c.note,
              icon: s is CookingDays ? Icons.bolt : Icons.description,
            ),
          ],
          if (s is FirstDish)
            DishGridWidget(
              [...Dish.all.take(4), if (!Dish.all.take(4).contains(dish)) dish],
              photos,
              pick,
              selected: dish,
              height: 133,
              spacing: 18,
            ),
          if (s is ImportLesson) ...[
            DishPhotoWidget(
              dish,
              photos,
              height: original ? 264 : 216,
              label: c.video,
              icon: Icons.camera_alt,
              onTap: () => open(const SocialPost()),
            ),
            if (!original) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final (i, app) in ['Instagram', 'TikTok'].indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.backgroundSecondary,
                          foregroundColor: colors.contentPrimary,
                          minimumSize: const Size(0, 46),
                        ),
                        onPressed: () => open(const SocialPost()),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(
                              i == 0
                                  ? Icons.camera_alt_outlined
                                  : Icons.music_note,
                              color: i == 0
                                  ? Colors.pink
                                  : colors.contentPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(app),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            for (final i in [0, 1])
              InkWell(
                onTap: () =>
                    open(i == 0 ? const SocialPost() : const ImportPreview()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      ProfileIconWidget(
                        i == 0 ? Icons.description : Icons.check_circle,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JourneyTextWidget(
                              i == 0 ? c.share : 'ReciMe',
                              16,
                              22,
                            ),
                            JourneyTextWidget(
                              i == 0 ? c.postMenu : c.check,
                              14,
                              20,
                              muted: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ] else if (s is BookCreated) ...[
          DishPhotoWidget(
            dish,
            photos,
            height: 288,
            label: c.saved,
            icon: Icons.check_circle,
          ),
          const SizedBox(height: 16),
          KitchenHeadingWidget(c.created, large: true),
          const SizedBox(height: 12),
          JourneyTextWidget(
            c.inBook(c.dishes[dish.index], book.title),
            16,
            23,
            muted: true,
          ),
          const SizedBox(height: 20),
          KitchenHeadingWidget(c.later),
          const SizedBox(height: 9),
          for (final item in const <Dish>[Salmon(), Mushrooms()])
            DishRowWidget(
              item,
              photos,
              action: _BookSuggestionWidget(
                dish: item,
                saved: book.items.contains(item),
                reversible: additions.contains(item),
                onChange: changeSuggestion,
              ),
            ),
        ] else if (original) ...[
          ProductStripWidget(photos, account: true, original: true),
          const SizedBox(height: 17),
          KitchenHeadingWidget(c.takeBooks, large: true),
          const SizedBox(height: 14),
          JourneyTextWidget(c.devices, 16, 23, muted: true),
          const SizedBox(height: 24),
          for (final (i, label) in [
            c.providers.first,
            c.providers[1],
            c.email,
          ].indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == 2 ? 0 : 20),
              child: BasePressButtonWidget(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: i == 0
                      ? colors.backgroundInverse
                      : colors.backgroundSecondary,
                  foregroundColor: i == 0
                      ? colors.contentInverse
                      : colors.contentPrimary,
                ),
                onPressed: () => explain(label),
                child: Text(label, style: providerStyle),
              ),
            ),
        ] else ...[
          ProductStripWidget(photos, account: true),
          const SizedBox(height: 16),
          KitchenHeadingWidget(c.account, large: true),
          const SizedBox(height: 14),
          JourneyTextWidget(c.accountHint, 16, 23, muted: true),
          const SizedBox(height: 24),
          for (final (i, label) in c.providers.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: BasePressButtonWidget(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  backgroundColor: [
                    colors.backgroundInverse,
                    dark
                        ? colors.backgroundSecondary
                        : colors.backgroundPrimary,
                    const Color(0xff0866db),
                    colors.backgroundSecondary,
                  ][i],
                  foregroundColor: [
                    colors.contentInverse,
                    colors.contentPrimary,
                    Colors.white,
                    colors.contentPrimary,
                  ][i],
                  side: BorderSide(
                    color: i == 1
                        ? colors.contentSecondary.withValues(alpha: .55)
                        : Colors.transparent,
                  ),
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => explain(label),
                child: Row(
                  children: [
                    Icon(
                      [
                        Icons.apple,
                        Icons.account_circle_outlined,
                        Icons.facebook,
                        Icons.mail_outline,
                      ][i],
                      size: 24,
                    ),
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: providerStyle,
                      ),
                    ),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
            ),
          TextButton(
            onPressed: () => explain(c.sign),
            child: Text(c.sign, style: providerStyle),
          ),
        ],
      ],
    );
  }
}

final class _BookSuggestionWidget extends StatelessWidget {
  const _BookSuggestionWidget({
    required this.dish,
    required this.saved,
    required this.reversible,
    required this.onChange,
  });

  final Dish dish;
  final bool saved, reversible;
  final ValueChanged<Dish> onChange;

  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final name = copy.dishes[dish.index];
    if (saved && !reversible) {
      return Semantics(
        container: true,
        label: copy.alreadySaved(name),
        child: SizedBox.square(
          dimension: 48,
          child: Icon(
            Icons.check,
            color: BaseThemeWidget.of(context).colors.contentPrimary,
          ),
        ),
      );
    }
    return IconButton(
      tooltip: saved ? copy.undoSuggestion(name) : copy.addSuggestion(name),
      onPressed: () => onChange(dish),
      icon: Icon(saved ? Icons.undo : Icons.add),
    );
  }
}
