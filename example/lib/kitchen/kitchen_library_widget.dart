import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/training_media_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_copy.dart';
import 'kitchen_parts_widget.dart';

final class KitchenLibraryWidget extends StatefulWidget {
  const KitchenLibraryWidget({
    super.key,
    required this.stage,
    required this.photos,
    required this.shelf,
    required this.imports,
    required this.book,
    required this.open,
    required this.pick,
    required this.openBook,
    required this.favorite,
    required this.rename,
    required this.title,
  });
  final KitchenStage stage;
  final KitchenPhotos? photos;
  final RecipeShelf shelf;
  final List<Dish> imports;
  final int book;
  final ValueChanged<KitchenStage> open;
  final ValueChanged<Dish> pick, favorite;
  final ValueChanged<RecipeBook> openBook, rename;
  final String Function(Dish) title;
  @override
  State<KitchenLibraryWidget> createState() => _KitchenLibraryWidgetState();
}

final class _KitchenLibraryWidgetState extends State<KitchenLibraryWidget> {
  late int filter = widget.stage is DiscoverDish ? 1 : 0;
  String? query;
  bool sorted = false;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        s = widget.stage,
        books = widget.shelf.books,
        colors = BaseThemeWidget.of(context).colors;
    final library = s is DishLibrary,
        discover = s is DiscoverDish,
        book = books[widget.book];
    final text = query ?? (discover ? c.tomato : '');
    final term = text.trim().toLowerCase();
    final source = s is OpenBook
        ? book.items
        : library && filter == 1
        ? books.last.items
        : library && filter == 2
        ? books[4].items
        : discover
        ? const <Dish>[
            Pasta(),
            Salad(),
            Salmon(),
            Rice(),
            Pancakes(),
            Chicken(),
            Mushrooms(),
            Pizza(),
            Toast(),
          ]
        : <Dish>[
            ...widget.imports,
            const Pasta(),
            const Pancakes(),
            ...const <Dish>[
              Salmon(),
              Pizza(),
              Chicken(),
              Mushrooms(),
              Salad(),
              Rice(),
              Toast(),
            ],
          ];
    final matches = source
        .where(
          (item) =>
              (!discover ||
                  filter == 0 ||
                  filter == 1 && item.minutes <= 30 ||
                  filter == 2 && item.meatless) &&
              [
                widget.title(item),
                ...c.ingredientsFor(item),
              ].any((value) => value.toLowerCase().contains(term)),
        )
        .toList();
    if (sorted) {
      matches.sort((a, b) => widget.title(a).compareTo(widget.title(b)));
    }
    final ordered = [...books];
    if (sorted) ordered.sort((a, b) => a.title.compareTo(b.title));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (library || s is Cookbooks)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => widget.open(
                    library ? const Cookbooks() : const DishLibrary(),
                  ),
                  child: Row(
                    children: [
                      Flexible(child: KitchenHeadingWidget(c.entries[s.index])),
                      const Icon(Icons.keyboard_arrow_down, size: 18),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: c.sort,
                onPressed: () => setState(() => sorted = !sorted),
                icon: Icon(sorted ? Icons.sort_by_alpha : Icons.swap_vert),
              ),
              if (!library)
                InkWell(
                  onTap: () => setState(() => sorted = !sorted),
                  child: JourneyTextWidget(c.sort, 14, 20, muted: true),
                ),
            ],
          ),
        if (s is OpenBook) ...[
          DishPhotoWidget(
            book.items.firstOrNull ?? const Pasta(),
            widget.photos,
            height: 147,
            label: c.recipes(book.count),
            icon: Icons.bolt,
            onTap: () => widget.rename(book),
          ),
          const SizedBox(height: 10),
        ] else if (!discover)
          const SizedBox(height: 8),
        KitchenSearchWidget(
          s is OpenBook ? c.within : c.search,
          (value) => setState(() => query = value),
          initial: text,
        ),
        SizedBox(
          height: discover
              ? 10
              : s is OpenBook
              ? 14
              : library
              ? 13
              : 16,
        ),
        if (library || discover) ...[
          TrainingSegmentsWidget(
            labels: library ? c.filters : c.limits,
            index: filter,
            onSelect: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 16),
        ],
        if (discover) ...[
          KitchenHeadingWidget(c.results(text)),
          const SizedBox(height: 16),
        ],
        if (s is Cookbooks && term.isEmpty)
          BookGridWidget(ordered, widget.photos, widget.openBook)
        else if (matches.isEmpty)
          JourneyTextWidget(c.empty, 16, 23, muted: true)
        else if (s is OpenBook)
          for (final item in matches)
            DishRowWidget(
              item,
              widget.photos,
              title: widget.title(item),
              onTap: () => widget.pick(item),
              action: IconButton(
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                isSelected: books.last.items.contains(item),
                tooltip: books.last.title,
                onPressed: () => widget.favorite(item),
                icon: Icon(
                  books.last.items.contains(item)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: colors.contentPrimary,
                ),
              ),
            )
        else
          DishGridWidget(
            matches,
            widget.photos,
            widget.pick,
            height: discover ? 156 : 151,
            spacing: discover ? 18 : 17,
            title: widget.title,
          ),
      ],
    );
  }
}
