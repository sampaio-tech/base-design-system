import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_copy.dart';

final class DishPhotoWidget extends StatelessWidget {
  const DishPhotoWidget(
    this.dish,
    this.photos, {
    super.key,
    this.height,
    this.radius = 16,
    this.label,
    this.icon = Icons.bolt,
    this.onTap,
    this.errorBuilder,
  });
  final ImageErrorWidgetBuilder? errorBuilder;
  final Dish dish;
  final KitchenPhotos? photos;
  final double? height;
  final String? label;
  final IconData icon;
  final double radius;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final image = photos?.call(dish),
        colors = BaseThemeWidget.of(context).colors;
    return InkWell(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: colors.backgroundSecondary,
                child: Center(
                  child: Icon(
                    Icons.restaurant_menu,
                    color: colors.contentSecondary,
                    semanticLabel: KitchenCopy.of(context).dishes[dish.index],
                  ),
                ),
              ),
              if (image != null)
                Image(
                  image: image,
                  errorBuilder: errorBuilder,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              PositionedDirectional(
                start: 12,
                bottom: 12,
                end: 6,
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : BaseMotion.short.duration,
                  child: label == null
                      ? const SizedBox.shrink()
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.backgroundPrimary,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ProfileIconWidget(icon, size: 20),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: JourneyTextWidget(
                                    label!,
                                    14,
                                    20,
                                    tracking: -.25,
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
        ),
      ),
    );
  }
}

final class DishRowWidget extends StatelessWidget {
  const DishRowWidget(
    this.dish,
    this.photos, {
    super.key,
    this.action,
    this.onTap,
    this.title,
    this.divider = true,
    this.portions = 2,
  });
  final Dish dish;
  final KitchenPhotos? photos;
  final Widget? action;
  final VoidCallback? onTap;
  final String? title;
  final bool divider;
  final int portions;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: divider
              ? Border(
                  bottom: BorderSide(
                    color: BaseThemeWidget.of(context).colors.borderOpaque,
                    width: .7,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 68,
              child: DishPhotoWidget(dish, photos, height: 60, radius: 14),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JourneyTextWidget(
                    title ?? c.dishes[dish.index],
                    16,
                    21,
                    bold: true,
                    tracking: -.48,
                  ),
                  JourneyTextWidget(
                    c.caption(dish, portions: portions),
                    14,
                    20,
                    muted: true,
                    tracking: -.38,
                  ),
                ],
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

final class DishGridWidget extends StatelessWidget {
  const DishGridWidget(
    this.items,
    this.photos,
    this.onSelect, {
    super.key,
    this.selected,
    this.title,
    this.height = 151,
    this.spacing = 18,
  });
  final String Function(Dish)? title;
  final List<Dish> items;
  final Dish? selected;
  final KitchenPhotos? photos;
  final ValueChanged<Dish> onSelect;
  final double height, spacing;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context);
    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: spacing),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final j in [i, i + 1]) ...[
                  if (j != i) const SizedBox(width: 12),
                  Expanded(
                    child: j >= items.length
                        ? const SizedBox.shrink()
                        : Semantics(
                            selected: items[j] == selected,
                            button: true,
                            child: InkWell(
                              onTap: () => onSelect(items[j]),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DishPhotoWidget(
                                    items[j],
                                    photos,
                                    height: height,
                                    label: items[j] == selected
                                        ? c.chosen
                                        : null,
                                    icon: Icons.check_circle,
                                  ),
                                  const SizedBox(height: 6),
                                  JourneyTextWidget(
                                    title?.call(items[j]) ??
                                        c.dishes[items[j].index],
                                    16,
                                    21,
                                    bold: true,
                                    tracking: -.14,
                                  ),
                                  JourneyTextWidget(
                                    c.caption(items[j]),
                                    14,
                                    20,
                                    muted: true,
                                    tracking: -.42,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

final class BookGridWidget extends StatelessWidget {
  const BookGridWidget(this.books, this.photos, this.onOpen, {super.key});
  final List<RecipeBook> books;
  final KitchenPhotos? photos;
  final ValueChanged<RecipeBook> onOpen;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context);
    return Column(
      children: [
        for (int i = 0; i < books.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 17),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final j in [i, i + 1]) ...[
                  if (j != i) const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => onOpen(books[j]),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              height: 112,
                              child: Row(
                                children: [
                                  if (books[j].items.isEmpty)
                                    const Expanded(child: Icon(Icons.menu_book))
                                  else ...[
                                    Expanded(
                                      flex: 2,
                                      child: DishPhotoWidget(
                                        books[j].items.first,
                                        photos,
                                        radius: 0,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          for (final k in [1, 2]) ...[
                                            if (k == 2)
                                              const SizedBox(height: 2),
                                            Expanded(
                                              child: DishPhotoWidget(
                                                books[j].items[k %
                                                    books[j].items.length],
                                                photos,
                                                radius: 0,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          JourneyTextWidget(
                            books[j].title,
                            16,
                            21,
                            bold: true,
                            tracking: -.14,
                          ),
                          JourneyTextWidget(
                            c.recipes(books[j].count),
                            14,
                            20,
                            muted: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

final class KitchenSearchWidget extends StatelessWidget {
  const KitchenSearchWidget(
    this.label,
    this.change, {
    super.key,
    this.initial = '',
    this.link = false,
  });
  final String label, initial;
  final bool link;
  final ValueChanged<String> change;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return TextFormField(
      initialValue: initial,
      onChanged: change,
      autocorrect: !link,
      enableSuggestions: !link,
      keyboardType: link ? TextInputType.url : TextInputType.text,
      textInputAction: TextInputAction.done,
      style: TextStyle(
        fontSize: 15,
        color: colors.contentPrimary,
        fontFamily: 'Inter',
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: colors.contentSecondary),
        prefixIcon: Icon(
          link ? Icons.link : Icons.search,
          color: colors.contentSecondary,
        ),
        filled: true,
        fillColor: colors.backgroundSecondary,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(30),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }
}

final class KitchenTabsWidget extends StatelessWidget {
  const KitchenTabsWidget(
    this.selected,
    this.open, {
    super.key,
    this.original = false,
  });
  final bool original;
  final int selected;
  final ValueChanged<KitchenStage> open;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors,
        c = KitchenCopy.of(context);
    return Container(
      padding: EdgeInsets.only(
        top: 11,
        bottom: MediaQuery.paddingOf(context).bottom.clamp(33, double.infinity),
      ),
      decoration: BoxDecoration(
        color: colors.backgroundPrimary,
        border: Border(top: BorderSide(color: colors.borderOpaque)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labels = c.tabs;
          final actions = [
            for (final (i, icon) in [
              Icons.bookmark_border,
              Icons.calendar_month_outlined,
              Icons.add,
              Icons.shopping_cart_outlined,
              Icons.menu,
            ].indexed)
              Semantics(
                button: true,
                selected: i == selected,
                child: InkWell(
                  onTap: () => open(
                    const [
                      Cookbooks(),
                      MealWeek(),
                      AddDish(),
                      GroceryList(),
                      KitchenAccount(),
                    ][i],
                  ),
                  child: i == 2
                      ? CircleAvatar(
                          backgroundColor: colors.contentPrimary,
                          radius: _actionWidth / 2,
                          child: Transform.translate(
                            offset: Offset(0, original ? -10 : 0),
                            child: Icon(
                              icon,
                              size: 30,
                              color: colors.backgroundPrimary,
                              semanticLabel: c.add,
                            ),
                          ),
                        )
                      : ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: kMinInteractiveDimension,
                          ),
                          child: Center(
                            heightFactor: 1,
                            child: TweenAnimationBuilder<Color?>(
                              tween: ColorTween(
                                end: i == selected
                                    ? colors.contentPrimary
                                    : colors.contentSecondary,
                              ),
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : BaseMotion.short.duration,
                              builder: (context, color, child) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icon, size: 24, color: color),
                                  const SizedBox(height: 4),
                                  JourneyTextWidget(
                                    labels[i],
                                    12,
                                    18,
                                    center: true,
                                    strong: i == selected,
                                    muted: i != selected,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
          ];
          final available = constraints.maxWidth;
          final widths = _minimumWidths(context, labels);
          if (widths.every((width) => width <= available / actions.length)) {
            return Row(
              children: [for (final action in actions) Expanded(child: action)],
            );
          }
          final side = (available - _actionWidth) / 2;
          if (widths[0] + widths[1] > side || widths[3] + widths[4] > side) {
            return Row(
              children: [
                for (final index in [0, 2, 3])
                  if (index == 2)
                    SizedBox(width: _actionWidth, child: actions[index])
                  else
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [actions[index], actions[index + 1]],
                      ),
                    ),
              ],
            );
          }
          final left = (side / 2).clamp(widths[0], side - widths[1]).toDouble();
          final right = (side / 2)
              .clamp(widths[3], side - widths[4])
              .toDouble();
          return Row(
            children: [
              for (final (index, width) in [
                left,
                side - left,
                _actionWidth,
                right,
                side - right,
              ].indexed)
                SizedBox(width: width, child: actions[index]),
            ],
          );
        },
      ),
    );
  }

  static const double _actionWidth = 50;

  List<double> _minimumWidths(BuildContext context, List<String> labels) {
    final typography = BaseThemeWidget.of(context).typography;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    final widths = List<double>.filled(labels.length, kMinInteractiveDimension);
    widths[2] = _actionWidth;
    try {
      for (final active in [false, true]) {
        final style = DefaultTextStyle.of(context).style.merge(
          TextStyle(
            fontFamily: typography.familyFor(
              active ? BaseTextRole.emphasis : BaseTextRole.paragraphMedium,
            ),
            fontFamilyFallback: const ['Inter'],
            fontWeight: active || MediaQuery.boldTextOf(context)
                ? FontWeight.bold
                : FontWeight.normal,
            fontSize: 12,
            letterSpacing: 0,
          ),
        );
        for (final index in [0, 1, 3, 4]) {
          painter.text = TextSpan(text: labels[index], style: style);
          painter.layout();
          final minimum = painter.width.ceilToDouble() + 2;
          if (minimum > widths[index]) widths[index] = minimum;
        }
      }
    } finally {
      painter.dispose();
    }
    return widths;
  }
}

final class KitchenHeadingWidget extends StatelessWidget {
  const KitchenHeadingWidget(this.title, {super.key, this.large = false});
  final String title;
  final bool large;
  @override
  Widget build(BuildContext context) => JourneyTextWidget(
    title,
    large ? 32 : 22,
    large ? 36 : 28,
    bold: true,
    tracking: large ? -1.63 : -.85,
  );
}

final class ProductStripWidget extends StatelessWidget {
  const ProductStripWidget(
    this.photos, {
    super.key,
    this.original = false,
    this.account = false,
    this.errorBuilder,
  });
  final ImageErrorWidgetBuilder? errorBuilder;
  final KitchenPhotos? photos;
  final bool account, original;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: account ? (original ? 188 : 174) : 138,
    child: Row(
      children: [
        for (final (i, dish) in [
          if (account) const Salad() else const Pancakes(),
          if (account) const Pancakes() else const Salad(),
          const Pizza(),
        ].indexed) ...[
          if (i != 0) const SizedBox(width: 10),
          Expanded(
            flex: i == 1 ? 13 : 10,
            child: DishPhotoWidget(
              dish,
              photos,
              errorBuilder: errorBuilder,
              height: i == 1
                  ? (account ? (original ? 188 : 174) : 138)
                  : (account ? (original ? 152 : 138) : 102),
            ),
          ),
        ],
      ],
    ),
  );
}
