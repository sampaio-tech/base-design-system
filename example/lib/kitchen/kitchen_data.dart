import 'package:flutter/material.dart';

sealed class KitchenEdition {
  const KitchenEdition();
  static const values = <KitchenEdition>[KitchenRevision(), KitchenOriginal()];
  String get key => this is KitchenOriginal ? 'original' : 'kitchen';
  String get label => this is KitchenOriginal ? 'ReciMe' : 'ReciMe v2';
}

final class KitchenOriginal extends KitchenEdition {
  const KitchenOriginal();
}

final class KitchenRevision extends KitchenEdition {
  const KitchenRevision();
}

sealed class KitchenStage {
  const KitchenStage();
  static const order = <KitchenStage>[
    KitchenWelcome(),
    CookingGoals(),
    CookingDays(),
    ImportLesson(),
    FirstDish(),
    RecipeSources(),
    FirstBook(),
    BookCreated(),
    KitchenAccount(),
    TrialExplainer(),
    TrialPicker(),
    KitchenPlans(),
    Cookbooks(),
    DishLibrary(),
    OpenBook(),
    SocialPost(),
    ImportPreview(),
    SaveDish(),
    AddDish(),
    ImportLink(),
    DiscoverDish(),
    DishDetail(),
    ServingSize(),
    CookingStep(),
    MealWeek(),
    GrocerySelection(),
    GroceryList(),
  ];
  int get index => order.indexWhere((item) => item.runtimeType == runtimeType);
}

sealed class KitchenQuestion extends KitchenStage {
  const KitchenQuestion();
}

sealed class KitchenPlus extends KitchenStage {
  const KitchenPlus();
}

final class KitchenWelcome extends KitchenStage {
  const KitchenWelcome();
}

final class CookingGoals extends KitchenQuestion {
  const CookingGoals();
}

final class CookingDays extends KitchenQuestion {
  const CookingDays();
}

final class ImportLesson extends KitchenQuestion {
  const ImportLesson();
}

final class FirstDish extends KitchenQuestion {
  const FirstDish();
}

final class RecipeSources extends KitchenQuestion {
  const RecipeSources();
}

final class FirstBook extends KitchenQuestion {
  const FirstBook();
}

final class BookCreated extends KitchenStage {
  const BookCreated();
}

final class KitchenAccount extends KitchenStage {
  const KitchenAccount();
}

final class TrialExplainer extends KitchenPlus {
  const TrialExplainer();
}

final class TrialPicker extends KitchenPlus {
  const TrialPicker();
}

final class KitchenPlans extends KitchenPlus {
  const KitchenPlans();
}

final class Cookbooks extends KitchenStage {
  const Cookbooks();
}

final class DishLibrary extends KitchenStage {
  const DishLibrary();
}

final class OpenBook extends KitchenStage {
  const OpenBook();
}

final class SocialPost extends KitchenStage {
  const SocialPost();
}

final class ImportPreview extends KitchenStage {
  const ImportPreview();
}

final class SaveDish extends KitchenStage {
  const SaveDish();
}

final class AddDish extends KitchenStage {
  const AddDish();
}

final class RecipeTextEntry extends KitchenStage {
  const RecipeTextEntry.paste() : paste = true;
  const RecipeTextEntry.write() : paste = false;
  final bool paste;
}

final class ImportLink extends KitchenStage {
  const ImportLink();
}

final class DiscoverDish extends KitchenStage {
  const DiscoverDish();
}

final class DishDetail extends KitchenStage {
  const DishDetail();
}

final class ServingSize extends KitchenStage {
  const ServingSize();
}

final class CookingStep extends KitchenStage {
  const CookingStep();
}

final class MealWeek extends KitchenStage {
  const MealWeek();
}

final class GrocerySelection extends KitchenStage {
  const GrocerySelection();
}

final class GroceryList extends KitchenStage {
  const GroceryList();
}

sealed class IngredientMeasure {
  const IngredientMeasure();
}

sealed class ScaledMeasure extends IngredientMeasure {
  const ScaledMeasure(this.forTwo);
  final int forTwo;
  double forServings(int portions) => forTwo * portions / 2;
}

final class IngredientGrams extends ScaledMeasure {
  const IngredientGrams(super.forTwo);
}

final class IngredientTablespoons extends ScaledMeasure {
  const IngredientTablespoons(super.forTwo);
}

final class IngredientLeaves extends ScaledMeasure {
  const IngredientLeaves(super.forTwo);
}

final class ToTaste extends IngredientMeasure {
  const ToTaste();
}

sealed class Dish {
  const Dish();
  IngredientMeasure? measureAt(int index) => null;
  static const all = <Dish>[
    Pasta(),
    Pancakes(),
    Chicken(),
    Salmon(),
    Mushrooms(),
    Salad(),
    Pizza(),
    Toast(),
    Rice(),
  ];
  int get index => all.indexWhere((item) => item.runtimeType == runtimeType);
  int get minutes => const [20, 20, 30, 25, 25, 15, 40, 10, 25][index];
  bool get meatless => this is! Chicken && this is! Salmon;
  String get asset => const [
    "pasta",
    "pancakes",
    "chicken",
    "salmon",
    "mushrooms",
    "salad",
    "pizza",
    "toast",
    "rice",
  ][index];
}

final class Pasta extends Dish {
  const Pasta();

  @override
  IngredientMeasure measureAt(int index) => const <IngredientMeasure>[
    IngredientGrams(200),
    IngredientGrams(150),
    IngredientTablespoons(3),
    IngredientGrams(30),
    IngredientLeaves(6),
    ToTaste(),
  ][index];
}

final class ImportedSample extends Pasta {
  const ImportedSample(this.key);
  final int key;
  @override
  int get index => 0;
}

final class Pancakes extends Dish {
  const Pancakes();
}

final class Chicken extends Dish {
  const Chicken();
}

final class Salmon extends Dish {
  const Salmon();
}

final class Mushrooms extends Dish {
  const Mushrooms();
}

final class Salad extends Dish {
  const Salad();
}

final class Pizza extends Dish {
  const Pizza();
}

final class Toast extends Dish {
  const Toast();
}

final class Rice extends Dish {
  const Rice();
}

typedef KitchenPhotos = ImageProvider<Object>? Function(Dish dish);

@immutable
sealed class KitchenData {
  const KitchenData();
}

final class RecipeBook extends KitchenData {
  const RecipeBook(this.title, this.items, this.count);
  final String title;
  final List<Dish> items;
  final int count;
  RecipeBook include(Dish dish) => items.contains(dish)
      ? this
      : RecipeBook(title, List.unmodifiable([dish, ...items]), count + 1);
  RecipeBook remove(Dish dish) => !items.contains(dish)
      ? this
      : RecipeBook(
          title,
          List.unmodifiable(items.where((value) => value != dish)),
          count - 1,
        );
  RecipeBook rename(String name) => RecipeBook(name, items, count);
}

final class FirstBookSelection extends KitchenData {
  const FirstBookSelection(this.index) : additions = const {};
  const FirstBookSelection._(this.index, this.additions);

  final int index;
  final Set<Dish> additions;

  FirstBookSelection reopen() => FirstBookSelection._(index, additions);

  ({RecipeShelf shelf, FirstBookSelection selection})? change(
    RecipeShelf shelf,
    Dish dish,
  ) {
    final book = shelf.books[index];
    final saved = book.items.contains(dish);
    if (saved && !additions.contains(dish)) return null;
    final next = {...additions};
    if (saved) {
      next.remove(dish);
    } else {
      next.add(dish);
    }
    return (
      shelf: shelf.replace(
        index,
        saved ? book.remove(dish) : book.include(dish),
      ),
      selection: FirstBookSelection._(index, Set.unmodifiable(next)),
    );
  }
}

final class RecipeShelf extends KitchenData {
  const RecipeShelf._(this.books);
  factory RecipeShelf.sample(List<String> labels) => RecipeShelf._(
    List.unmodifiable([
      for (final (i, items) in const <List<Dish>>[
        [Pasta(), Salmon(), Mushrooms(), Chicken(), Rice()],
        [Pancakes(), Toast(), Salad()],
        [Salad(), Pasta(), Rice()],
        [Pizza(), Chicken(), Pancakes()],
        [Mushrooms(), Pizza(), Salmon()],
        [Toast(), Pancakes(), Chicken()],
      ].indexed)
        RecipeBook(labels[i], items, const [12, 8, 6, 14, 7, 10][i]),
    ]),
  );
  final List<RecipeBook> books;
  RecipeShelf replace(int index, RecipeBook book) => RecipeShelf._(
    List.unmodifiable([...books.take(index), book, ...books.skip(index + 1)]),
  );
  RecipeShelf save(Dish dish, Set<int> indices) => RecipeShelf._(
    List.unmodifiable([
      for (final (i, book) in books.indexed)
        indices.contains(i) ? book.include(dish) : book,
    ]),
  );
  RecipeShelf favorite(Dish dish) => replace(
    5,
    books.last.items.contains(dish)
        ? books.last.remove(dish)
        : books.last.include(dish),
  );
}

final class MealWeekDates extends KitchenData {
  const MealWeekDates(this.day);
  final int day;

  int get monday => day - day % 7;
  DateTime dateAt(int index) => DateTime.utc(2025, 5, 12 + monday + index);
}

final class MealSlot extends KitchenData {
  const MealSlot(this.day, this.meal, this.dish);
  final int day, meal;
  final Dish dish;
}

final class MealPlan extends KitchenData {
  const MealPlan(this.slots);
  static const sample = MealPlan([
    MealSlot(0, 0, Pancakes()),
    MealSlot(0, 1, Salmon()),
    MealSlot(0, 2, Pasta()),
  ]);
  final List<MealSlot> slots;
  Dish? at(int day, int meal) => slots
      .where((slot) => slot.day == day && slot.meal == meal)
      .firstOrNull
      ?.dish;
  List<MealSlot> choicesFor(int day) => List.unmodifiable([
    for (int meal = 0; meal < 3; meal++)
      if (at(day, meal) case final dish?) MealSlot(day, meal, dish),
  ]);
  MealPlan set(int day, int meal, Dish? dish) => MealPlan(
    List.unmodifiable([
      for (final slot in slots)
        if (slot.day != day || slot.meal != meal) slot,
      if (dish != null) MealSlot(day, meal, dish),
    ]),
  );
}

sealed class GroceryAisle {
  const GroceryAisle();
  static const produce = ProduceAisle(),
      pantry = PantryAisle(),
      dairy = DairyAisle(),
      meat = MeatAndFishAisle(),
      bakery = BakeryAisle(),
      eggs = EggAisle();
  static const order = <GroceryAisle>[
    produce,
    pantry,
    dairy,
    meat,
    bakery,
    eggs,
  ];

  static List<GroceryAisle> forDish(Dish dish) => switch (dish) {
    Pasta() ||
    Pancakes() ||
    Mushrooms() => const [pantry, produce, pantry, dairy, produce, pantry],
    Chicken() => const [meat, produce, pantry, produce, produce, pantry],
    Salmon() => const [meat, produce, pantry, pantry, produce, pantry],
    Salad() ||
    Rice() => const [pantry, produce, pantry, produce, produce, pantry],
    Pizza() => const [bakery, pantry, pantry, dairy, produce, pantry],
    Toast() => const [bakery, eggs, pantry, dairy, produce, pantry],
  };
}

final class ProduceAisle extends GroceryAisle {
  const ProduceAisle();
}

final class PantryAisle extends GroceryAisle {
  const PantryAisle();
}

final class DairyAisle extends GroceryAisle {
  const DairyAisle();
}

final class MeatAndFishAisle extends GroceryAisle {
  const MeatAndFishAisle();
}

final class BakeryAisle extends GroceryAisle {
  const BakeryAisle();
}

final class EggAisle extends GroceryAisle {
  const EggAisle();
}

final class GroceryBatch extends KitchenData {
  const GroceryBatch(this.dish, this.servings, this.items, this.checked);
  final Dish dish;
  final int servings;
  final Set<int> items, checked;
  static const sample = GroceryBatch(Pasta(), 2, {0, 1, 2, 3, 4}, {0, 1});

  ({Type recipe, int? imported, int servings}) get identity => (
    recipe: dish.runtimeType,
    imported: switch (dish) {
      ImportedSample(:final key) => key,
      _ => null,
    },
    servings: servings,
  );

  GroceryBatch include(Set<int> additions) => GroceryBatch(
    dish,
    servings,
    Set.unmodifiable({...items, ...additions}),
    checked,
  );

  List<({GroceryAisle aisle, List<int> indices})> get sections {
    final assignments = GroceryAisle.forDish(dish);
    final groups = <({GroceryAisle aisle, List<int> indices})>[];
    for (final aisle in GroceryAisle.order) {
      final indices = [
        for (final (index, section) in assignments.indexed)
          if (aisle == section && items.contains(index)) index,
      ];
      if (indices.isNotEmpty) {
        groups.add((aisle: aisle, indices: List.unmodifiable(indices)));
      }
    }
    return List.unmodifiable(groups);
  }

  GroceryBatch toggle(int i) => GroceryBatch(
    dish,
    servings,
    items,
    Set.unmodifiable(
      checked.contains(i) ? ({...checked}..remove(i)) : {...checked, i},
    ),
  );
}

final class GroceryBasket extends KitchenData {
  const GroceryBasket._(this.batches);
  static const empty = GroceryBasket._([]);
  static const sample = GroceryBasket._([GroceryBatch.sample]);
  final List<GroceryBatch> batches;

  GroceryBatch? find(Dish dish, int servings) {
    final key = GroceryBatch(dish, servings, const {}, const {}).identity;
    return batches.where((batch) => batch.identity == key).firstOrNull;
  }

  GroceryBasket add(Dish dish, int servings, Set<int> selection) {
    final previous = find(dish, servings);
    final additions = selection.difference(previous?.items ?? const <int>{});
    if (additions.isEmpty) return this;
    return GroceryBasket._(
      List.unmodifiable([
        for (final batch in batches)
          if (batch != previous) batch,
        (previous ?? GroceryBatch(dish, servings, const {}, const {})).include(
          additions,
        ),
      ]),
    );
  }

  GroceryBasket toggle(GroceryBatch source, int ingredient) {
    if (!batches.contains(source) || !source.items.contains(ingredient)) {
      return this;
    }
    return GroceryBasket._(
      List.unmodifiable([
        for (final batch in batches)
          batch == source ? batch.toggle(ingredient) : batch,
      ]),
    );
  }
}

final class CookingClock extends KitchenData {
  const CookingClock(this.left, {this.running = false});
  final int left;
  final bool running;
  CookingClock toggle() => CookingClock(left, running: left > 0 && !running);
  CookingClock tick(int elapsed) => !running || elapsed <= 0
      ? this
      : CookingClock((left - elapsed).clamp(0, left), running: elapsed < left);
}

sealed class RecipeLinkInput {
  const RecipeLinkInput(this.value);
  final String value;

  factory RecipeLinkInput.parse(String value) {
    final text = value.trim();
    if (text.isEmpty) return EmptyRecipeLink(value);
    final address = RegExp(
      r'^https?://([a-z0-9.-]+)(?::([0-9]{1,5}))?(?:[/?#]|$)',
      caseSensitive: false,
    ).firstMatch(text);
    if (address == null ||
        text.contains(RegExp(r'[\s\\\x00-\x1f\x7f]|%(?![0-9a-fA-F]{2})'))) {
      return InvalidRecipeLink(value);
    }
    final host = address.group(1)!.toLowerCase();
    final label = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
    final port = int.tryParse(address.group(2) ?? '');
    if (host.length > 253 ||
        !host.contains('.') ||
        !host.split('.').every(label.hasMatch) ||
        (port != null && (port < 1 || port > 65535)) ||
        Uri.tryParse(text) == null) {
      return InvalidRecipeLink(value);
    }
    return AcceptedRecipeLink(value, host);
  }
}

final class EmptyRecipeLink extends RecipeLinkInput {
  const EmptyRecipeLink(super.value);
}

final class InvalidRecipeLink extends RecipeLinkInput {
  const InvalidRecipeLink(super.value);
}

final class AcceptedRecipeLink extends RecipeLinkInput {
  const AcceptedRecipeLink(super.value, this.host);
  final String host;
}

bool validRecipeLink(String value) =>
    RecipeLinkInput.parse(value) is AcceptedRecipeLink;

final class RecipeExampleDraft extends KitchenData {
  const RecipeExampleDraft._(this.generation, this.title, this.books);
  const RecipeExampleDraft(int generation)
    : this._(generation, null, const {0, 5});
  final int generation;
  final String? title;
  final Set<int> books;

  RecipeExampleDraft rename(String name) =>
      RecipeExampleDraft._(generation, name, books);
  RecipeExampleDraft toggle(int index) => RecipeExampleDraft._(
    generation,
    title,
    Set.unmodifiable({
      for (final book in books)
        if (book != index) book,
      if (!books.contains(index)) index,
    }),
  );
}

sealed class KitchenTrial {
  const KitchenTrial();
}

final class FreeWeek extends KitchenTrial {
  const FreeWeek();
}

final class PaidThirtyDays extends KitchenTrial {
  const PaidThirtyDays();
}

sealed class KitchenOffer {
  const KitchenOffer(this.trial, this.annualReminder);
  final KitchenTrial trial;
  final bool annualReminder;

  bool get monthly => this is MonthlyOffer;
  bool get reminder => !monthly && annualReminder;

  AnnualOffer choose(KitchenTrial value) => AnnualOffer(value, annualReminder);
  KitchenOffer switchPlan(bool useMonthly) =>
      useMonthly ? MonthlyOffer(trial, annualReminder) : choose(trial);
  KitchenOffer withReminder(bool enabled) =>
      monthly ? this : AnnualOffer(trial, enabled);
}

final class AnnualOffer extends KitchenOffer {
  const AnnualOffer([
    super.trial = const FreeWeek(),
    super.annualReminder = true,
  ]);
}

final class MonthlyOffer extends KitchenOffer {
  const MonthlyOffer(super.trial, super.annualReminder);
}
