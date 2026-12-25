import 'dart:async';
import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/copy.dart';
import '../journey/fonts.dart';
import '../journey/profile_widget.dart';
import '../gym/gym_subscription_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../server_life/server_parts_widget.dart';
import 'kitchen_copy.dart';
import 'kitchen_artwork_widget.dart';
import 'recipe_overview_widget.dart';
import 'serving_controls_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_parts_widget.dart';
import 'kitchen_intro_widget.dart';
import 'kitchen_library_widget.dart';
import 'kitchen_plus_widget.dart';
import 'plus_preview_widget.dart';
import 'meal_plan_widget.dart';
import 'recipe_method_widget.dart';
import 'recipe_sheet_widget.dart';

final class KitchenGroupWidget extends StatelessWidget {
  const KitchenGroupWidget({
    super.key,
    required this.edition,
    required this.onOpen,
  });
  final KitchenEdition edition;
  final ValueChanged<KitchenStage> onOpen;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseSectionHeaderWidget(title: edition.label),
        Text(c.demo, style: Theme.of(context).textTheme.bodySmall),
        for (final stage in const <KitchenStage>[
          KitchenWelcome(),
          TrialExplainer(),
          Cookbooks(),
          SocialPost(),
          AddDish(),
          DiscoverDish(),
          DishDetail(),
          MealWeek(),
          GroceryList(),
        ])
          FilledButton.tonal(
            key: ValueKey((edition, stage)),
            onPressed: () => onOpen(stage),
            child: Text(c.entries[stage.index]),
          ),
        ExpansionTile(
          key: PageStorageKey(edition.key),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (i, stage) in KitchenStage.order.indexed)
              ListTile(
                key: ValueKey('${edition.key}/screen/$i'),
                leading: Text('${i + 1}'),
                title: Text(c.entries[i]),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class KitchenFlowWidget extends StatefulWidget {
  const KitchenFlowWidget({
    super.key,
    required this.initial,
    this.edition = const KitchenRevision(),
    required this.onExit,
    this.photos,
  });
  final KitchenStage initial;
  final KitchenEdition edition;
  final VoidCallback onExit;
  final KitchenPhotos? photos;
  @override
  State<KitchenFlowWidget> createState() => _KitchenFlowWidgetState();
}

final class _KitchenFlowWidgetState extends State<KitchenFlowWidget>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && clock.running) {
      ticker?.cancel();
      setState(() => clock = clock.toggle());
    }
  }

  late KitchenStage stage = widget.initial;
  List<KitchenStage> stack = const [];
  Set<int> goals = const {1, 3},
      sources = const {1, 3},
      destinations = const {0, 5},
      checked = const {},
      included = const {0, 1, 2, 3, 4};
  FirstBookSelection firstBook = const FirstBookSelection(0);
  int frequency = 1,
      book = 0,
      section = 0,
      step = 0,
      day = 0,
      group = 0,
      trial = 0;
  late int portions = stage is ServingSize ? 4 : 2;
  KitchenOffer offer = const AnnualOffer();
  bool reminder = true;
  Subscription plan = const Annual();
  Dish dish = const Pasta();
  String pastedRecipe = '';
  String writtenRecipe = '';
  RecipeLinkInput link = const EmptyRecipeLink('');
  RecipeExampleDraft? exampleDraft;
  int exampleGeneration = 0;
  bool reviewingLink = false;
  final linkReviewFocus = FocusNode();
  FocusNode? lessonFocus;
  ValueNotifier<bool>? lessonGesture;
  late RecipeShelf shelf;
  late List<String> names;
  bool initialized = false;
  MealPlan meals = MealPlan.sample;
  late GroceryBasket basket = widget.initial is GroceryList
      ? GroceryBasket.sample
      : GroceryBasket.empty;
  int groceryRevision = 0;
  final groceryFocus = FocusNode();
  final plannerFocus = FocusNode();
  bool choosingRecipe = false;
  ValueNotifier<bool>? groceryGesture;
  ({Dish dish, int portions, Set<int> checked})? beforeShopping;

  CookingClock clock = const CookingClock(600);
  Timer? ticker;
  KitchenCopy get copy => KitchenCopy.of(context);
  int nextKey = 0;
  List<({ImportedSample dish, String title})> imports = const [];
  String? draftTitle;
  bool editingTitle = false;
  String title(Dish value) => value is ImportedSample
      ? imports.firstWhere((entry) => entry.dish == value).title
      : names[value.index];
  void renameDish(String value) {
    if (dish is ImportedSample) {
      imports = List.unmodifiable([
        for (final entry in imports)
          if (entry.dish == dish) (dish: entry.dish, title: value) else entry,
      ]);
      return;
    }
    names = List.unmodifiable([
      for (final (i, name) in names.indexed)
        if (i == dish.index) value else name,
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      shelf = RecipeShelf.sample(copy.books);
      names = copy.dishes;
      initialized = true;
    }
  }

  @override
  void dispose() {
    linkReviewFocus.dispose();
    groceryFocus.dispose();
    plannerFocus.dispose();
    ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void go(KitchenStage next) {
    if (next == stage) return;
    final lesson =
        stage is ImportLesson && (next is SocialPost || next is ImportPreview);
    if (!lesson) FocusManager.instance.primaryFocus?.unfocus();
    ticker?.cancel();
    setState(() {
      if (next is CookingStep) {
        step = 0;
        clock = const CookingClock(600);
      }
      if (next is ImportLink) link = const EmptyRecipeLink('');
      if (lesson) exampleDraft = RecipeExampleDraft(++exampleGeneration);
      if (exampleDraft == null &&
          (next is ImportPreview || next is SocialPost)) {
        if (next is ImportPreview) draftTitle = null;
        dish = const Pasta();
        portions = 2;
        checked = const {};
      }
      groceryRevision++;
      if (next is GroceryList) {
        if (basket.batches.isEmpty) basket = GroceryBasket.sample;
        restoreRecipe();
      }
      if (next is GrocerySelection) {
        if (stage is GroceryList) {
          beforeShopping = (dish: dish, portions: portions, checked: checked);
          final latest = basket.batches.last;
          if (dish != latest.dish) checked = const {};
          dish = latest.dish;
          portions = latest.servings;
        }
        final saved = basket.find(dish, portions)?.items;
        included = stage is ServingSize && stack.lastOrNull is GrocerySelection
            ? Set.unmodifiable({...?saved, ...included})
            : saved ?? const {0, 1, 2, 3, 4};
      }
      if (next is Cookbooks) {
        lessonFocus = null;
        lessonGesture = null;
        stack = const [];
      } else {
        final nested =
            (stage is GroceryList && next is GrocerySelection) ||
            (beforeShopping != null && next is ServingSize);
        final prior = nested ? -1 : stack.lastIndexOf(next);
        if (prior >= 0) {
          stack = List.unmodifiable(stack.take(prior));
        } else if (stage is! AddDish && stage is! SocialPost) {
          stack = List.unmodifiable([...stack, stage]);
        }
      }
      if (stage is BookCreated || stage is FirstBook) {
        firstBook = firstBook.reopen();
      }
      stage = next;
    });
  }

  void back() {
    ticker?.cancel();
    if (stage is CookingStep && step > 0) {
      changeStep(-1);
      return;
    }
    if (stack.isEmpty && stage is RecipeTextEntry) {
      setState(() {
        groceryRevision++;
        stage = const AddDish();
      });
      return;
    }
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      if (stage is ImportPreview || stage is SocialPost) exampleDraft = null;
      if (stage is ImportLink) link = const EmptyRecipeLink('');
      if (stage is BookCreated || stage is FirstBook) {
        firstBook = FirstBookSelection(firstBook.index);
      }
      groceryRevision++;
      if (stack.last is GroceryList) restoreRecipe();
      if (stage is GrocerySelection && stack.last is MealWeek) {
        restoreRecipe(planner: true);
      }
      if (stack.last is GrocerySelection) {
        final existing = basket.find(dish, portions);
        if (existing != null) {
          included = Set.unmodifiable({...existing.items, ...included});
        }
      }
      stage = stack.last;
      stack = List.unmodifiable(stack.take(stack.length - 1));
    });
    if (stage is ImportLesson) restoreLessonFocus();
  }

  void restoreLessonFocus() {
    final focus = lessonFocus;
    final gesture = lessonGesture;
    lessonFocus = null;
    lessonGesture = null;
    if (focus == null) return;
    final revision = groceryRevision;
    void restore() {
      if (gesture?.value == true) return;
      gesture?.removeListener(restore);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            stage is ImportLesson &&
            groceryRevision == revision &&
            focus.context?.mounted == true &&
            ModalRoute.of(focus.context!)?.isCurrent == true &&
            focus.canRequestFocus) {
          focus.requestFocus();
        }
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }

    if (gesture?.value == true) {
      gesture!.addListener(restore);
    } else {
      restore();
    }
  }

  void closeCooking() {
    ticker?.cancel();
    if (stack.lastOrNull is DishDetail) {
      step = 0;
      back();
    } else {
      setState(() {
        step = 0;
        stage = const DishDetail();
      });
    }
  }

  void changeStep(int offset) {
    ticker?.cancel();
    if (step + offset >= 4) {
      closeCooking();
      return;
    }
    setState(() {
      step += offset;
      clock = CookingClock(const [600, 120, 60, 30][step]);
    });
  }

  void start() {
    ticker?.cancel();
    setState(
      () => clock = clock.left == 0
          ? CookingClock(const [600, 120, 60, 30][step], running: true)
          : clock.toggle(),
    );
    if (clock.running) {
      var ticks = 0;
      ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => clock = clock.tick(timer.tick - ticks));
        ticks = timer.tick;
        if (!clock.running) timer.cancel();
      });
    }
  }

  Set<T> toggle<T>(Set<T> items, T value) => Set.unmodifiable(
    items.contains(value) ? ({...items}..remove(value)) : {...items, value},
  );
  void choice(int i) => setState(() {
    if (stage is CookingGoals) {
      goals = toggle(goals, i);
    }
    if (stage is CookingDays) {
      frequency = i;
    }
    if (stage is RecipeSources) {
      sources = i == 4 ? {4} : toggle({...sources}..remove(4), i);
    }
    if (stage is FirstBook) {
      firstBook = FirstBookSelection([0, 4, 5][i]);
    }
  });
  void pick(Dish item) {
    dish = item;
    portions = 2;
    section = 0;
    checked = const {};
    if (stage is DiscoverDish && stack.lastOrNull is FirstDish) {
      back();
      return;
    }
    go(const DishDetail());
  }

  void saveFirst(FirstBookSelection draft) {
    if (!mounted || stage is! FirstBook || draft != firstBook) return;
    shelf = shelf.save(dish, {draft.index});
    go(const BookCreated());
  }

  void changeSuggestion(FirstBookSelection selection, Dish item) {
    if (!mounted || stage is! BookCreated || selection != firstBook) return;
    final result = selection.change(shelf, item);
    if (result == null) return;
    setState(() {
      firstBook = result.selection;
      shelf = result.shelf;
    });
  }

  Future<void> reviewLink() async {
    final input = link;
    if (stage is! ImportLink || input is InvalidRecipeLink || reviewingLink) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (input is AcceptedRecipeLink) {
      reviewingLink = true;
      final origin = context;
      final gesture = Navigator.of(
        origin,
        rootNavigator: true,
      ).userGestureInProgressNotifier;
      bool? accepted;
      try {
        accepted = await BaseAdaptiveSheetWidget.show<bool>(
          origin,
          preferredHeight: 370,
          child: RecipeLinkReviewWidget(input),
        );
        if (!mounted ||
            accepted != true ||
            stage is! ImportLink ||
            !identical(input, link)) {
          return;
        }
      } finally {
        reviewingLink = false;
        if (accepted != true) {
          void restore() {
            if (gesture.value) return;
            gesture.removeListener(restore);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted ||
                  !origin.mounted ||
                  stage is! ImportLink ||
                  !identical(input, link) ||
                  reviewingLink ||
                  ModalRoute.of(origin)?.isCurrent != true) {
                return;
              }
              linkReviewFocus.requestFocus();
            });
            WidgetsBinding.instance.ensureVisualUpdate();
          }

          if (gesture.value) {
            gesture.addListener(restore);
          } else {
            restore();
          }
        }
      }
    }
    exampleDraft = RecipeExampleDraft(++exampleGeneration);
    go(const ImportPreview());
  }

  void save(RecipeExampleDraft? example) {
    if (stage is! SaveDish || !identical(example, exampleDraft)) return;
    final books = example?.books ?? destinations;
    if (books.isEmpty) return;
    final name = example == null ? draftTitle : example.title;
    if (example != null) {
      dish = const Pasta();
      link = const EmptyRecipeLink('');
      exampleDraft = null;
    }
    if (name != null && name != title(dish)) {
      if (example == null) {
        renameDish(name);
      } else {
        final value = ImportedSample(nextKey++);
        imports = List.unmodifiable([(dish: value, title: name), ...imports]);
        dish = value;
      }
    }
    draftTitle = null;
    shelf = shelf.save(dish, books);
    book = books.first;
    go(const Cookbooks());
    go(const OpenBook());
  }

  Future<String?> input(String label, String value) =>
      BaseAdaptiveSheetWidget.show<String>(
        context,
        preferredHeight: 296,
        child: InputDialogWidget(sheet: true, label: label, initial: value),
      );
  bool renamingBook = false;

  Future<void> rename(RecipeBook value) async {
    final index = book;
    final revision = groceryRevision;
    bool currentBook() =>
        mounted &&
        stage is OpenBook &&
        revision == groceryRevision &&
        index == book &&
        identical(shelf.books[index], value);

    if (renamingBook || !currentBook()) return;
    final focus = FocusManager.instance.primaryFocus;
    final gesture = Navigator.of(
      context,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    var restoredBook = value;
    renamingBook = true;
    try {
      final name = (await input(copy.entries[14], value.title))?.trim();
      if (currentBook() &&
          name != null &&
          name.isNotEmpty &&
          name != value.title) {
        restoredBook = value.rename(name);
        setState(() => shelf = shelf.replace(index, restoredBook));
      }
    } finally {
      renamingBook = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              !renamingBook &&
              stage is OpenBook &&
              revision == groceryRevision &&
              index == book &&
              identical(shelf.books[index], restoredBook) &&
              focus?.context?.mounted == true &&
              ModalRoute.of(focus!.context!)?.isCurrent == true &&
              focus.canRequestFocus) {
            focus.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (focus != null) {
        if (gesture.value) {
          gesture.addListener(restore);
        } else {
          restore();
        }
      }
    }
  }

  Future<void> edit() async {
    final example = exampleDraft;
    if (example != null) {
      final name = await input(
        copy.entries[21],
        example.title ?? title(const Pasta()),
      );
      if (mounted && name != null && identical(example, exampleDraft)) {
        setState(() => exampleDraft = example.rename(name));
      }
      return;
    }
    final result = await input(copy.entries[21], title(dish));
    if (result != null && mounted) {
      setState(() => renameDish(result));
    }
  }

  Future<void> explain(String text, {bool proceed = false}) async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(text),
        content: Text(copy.demo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted && proceed && ok == true) {
      go(stage is KitchenAccount ? const TrialExplainer() : const Cookbooks());
    }
  }

  void option(int i) {
    if (i == 0) {
      go(const ImportLink());
      return;
    }
    if (i < 3) {
      explain(copy.options[i]);
      return;
    }
    go(i == 3 ? const RecipeTextEntry.paste() : const RecipeTextEntry.write());
  }

  Future<void> meal(int index) async {
    if (stage is! MealWeek || choosingRecipe) return;
    final revision = groceryRevision;
    final choices = [...Dish.all, for (final item in imports) item.dish];

    final selected = meals.at(day, index);
    final result = await BaseOptionSheetWidget.show<int>(
      context,
      title: copy.meals[index],
      selected: selected == null ? null : choices.indexOf(selected),
      options: [
        for (final (i, item) in choices.indexed) (value: i, label: title(item)),
        if (selected != null) (value: -1, label: copy.remove),
      ],
    );
    if (mounted && result != null && revision == groceryRevision) {
      setState(() {
        meals = meals.set(day, index, result < 0 ? null : choices[result]);
        groceryRevision++;
      });
    }
  }

  Future<void> generate(BuildContext origin, int revision) async {
    bool current() =>
        mounted &&
        origin.mounted &&
        stage is MealWeek &&
        revision == groceryRevision;
    if (!current() || choosingRecipe) return;
    final choices = meals.choicesFor(day);
    if (choices.isEmpty) return;
    final rootGesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    final gesture = Navigator.of(origin).userGestureInProgressNotifier;
    choosingRecipe = true;
    final MealSlot? selected;
    try {
      selected = await BaseAdaptiveSheetWidget.show<MealSlot>(
        origin,
        preferredHeight: 228.0 + 76 * choices.length,
        usePrimarySurface: true,
        child: PlannedRecipeSheetWidget(choices: choices, title: title),
      );
    } finally {
      choosingRecipe = false;
    }
    if (!current()) return;
    if (selected == null || !choices.contains(selected)) {
      setState(() => groceryRevision++);
      restoreShoppingFocus(rootGesture, planner: true);
      return;
    }
    beforeShopping = (dish: dish, portions: portions, checked: checked);
    groceryGesture = gesture;
    dish = selected.dish;
    portions = 2;
    checked = const {};
    go(const GrocerySelection());
  }

  void restoreRecipe({bool planner = false}) {
    final previous = beforeShopping;
    if (previous == null) return;
    dish = previous.dish;
    portions = previous.portions;
    checked = previous.checked;
    beforeShopping = null;
    final gesture = groceryGesture;
    groceryGesture = null;
    restoreShoppingFocus(gesture, planner: planner);
  }

  void restoreShoppingFocus(
    ValueNotifier<bool>? gesture, {
    required bool planner,
  }) {
    final focus = planner ? plannerFocus : groceryFocus;
    final revision = groceryRevision;
    void restore() {
      if (gesture?.value == true) return;
      gesture?.removeListener(restore);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            (planner ? stage is MealWeek : stage is GroceryList) &&
            !choosingRecipe &&
            groceryRevision == revision &&
            focus.canRequestFocus) {
          focus.requestFocus();
        }
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }

    if (gesture?.value == true) {
      gesture!.addListener(restore);
    } else {
      restore();
    }
  }

  void shop(int revision) {
    if (!mounted || stage is! GrocerySelection || groceryRevision != revision) {
      return;
    }
    basket = basket.add(dish, portions, included);
    go(const GroceryList());
  }

  @override
  Widget build(BuildContext context) {
    return BaseFlowWidget<({KitchenStage screen, int instruction})>(
      steps: List.unmodifiable([
        for (final screen in stack) (screen: screen, instruction: 0),
        for (int i = 0; i <= (stage is CookingStep ? step : 0); i++)
          (screen: stage, instruction: i),
      ]),
      onBack: back,
      builder: (context, page) {
        final s = page.screen,
            instruction = page.instruction,
            c = copy,
            j = JourneyCopy.of(context),
            theme = BaseThemeWidget.of(context),
            photos = widget.photos;

        final style = primaryActionStyle(
          context,
          TextStyle(
            fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
            fontFamilyFallback: const ['Inter'],
            fontSize: 18,
            fontWeight: FontWeight.w500,
            letterSpacing: -.15,
          ),
        );
        final original = widget.edition is KitchenOriginal;
        if (widget.edition is KitchenRevision && s is KitchenPlus) {
          return PlusPreviewWidget(
            stage: s,
            photos: photos,
            offer: offer,
            select: (value) => setState(() => offer = value),
            open: go,
            back: back,
            close: () => go(const Cookbooks()),
          );
        }
        if (!original && s is DishDetail) {
          return BaseScaffoldWidget(
            minimum: const EdgeInsets.fromLTRB(20, 47, 20, 32),
            header: ServingHeaderWidget(
              back: back,
              title: c.entries[21],
              action: RecipeFavoriteWidget(
                label: shelf.books.last.title,
                selected: shelf.books.last.items.contains(dish),
                toggle: () => setState(() => shelf = shelf.favorite(dish)),
              ),
            ),
            content: RecipeOverviewWidget(
              dish: dish,
              title: title(dish),
              photos: photos,
              portions: portions,
              checked: checked,
              toggle: (index) =>
                  setState(() => checked = toggle(checked, index)),
              edit: edit,
              onPortions: () => go(const ServingSize()),
              section: section,
              select: (value) => setState(() => section = value),
            ),
            footer: ServingFooterWidget(
              label: c.cook,
              artwork: RecipeArtwork.pot,
              open: () => go(const CookingStep()),
            ),
          );
        }
        if (!original && s is CookingStep) {
          final active = instruction == step
              ? clock
              : CookingClock(const [600, 120, 60, 30][instruction]);
          return BaseScaffoldWidget(
            minimum: const EdgeInsets.fromLTRB(20, 47, 20, 32),
            header: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ServingHeaderWidget(
                  back: back,
                  title: c.step(instruction + 1),
                  action: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: closeCooking,
                    icon: KitchenArtworkWidget(
                      RecipeArtwork.close,
                      size: 25,
                      tint: theme.colors.contentPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    for (int index = 0; index < 4; index++) ...[
                      if (index > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: index <= instruction
                                ? ServingPalette.of(context).action
                                : ServingPalette.of(context).rule,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            content: CookingGuideWidget(
              dish: dish,
              photos: photos,
              portions: portions,
              step: instruction,
              clock: active,
              start: start,
            ),
            footer: ServingFooterWidget(
              label: instruction == 3 ? c.finish : c.next,
              artwork: instruction == 3
                  ? RecipeArtwork.pot
                  : RecipeArtwork.book,
              open: () => changeStep(1),
            ),
          );
        }
        if (!original && s is ServingSize) {
          return BaseScaffoldWidget(
            minimum: const EdgeInsets.fromLTRB(20, 47, 20, 32),
            header: ServingHeaderWidget(
              back: back,
              title: c.ingredients,
              action: RecipeEditWidget(edit: edit),
            ),
            content: ServingRecipeWidget(
              dish: dish,
              photos: photos,
              name: title(dish),
              portions: portions,
              setPortions: (value) => setState(() => portions = value),
              checked: checked,
              toggle: (index) =>
                  setState(() => checked = toggle(checked, index)),
            ),
            footer: ServingFooterWidget(
              label: c.list,
              artwork: RecipeArtwork.groceries,
              open: () => go(const GrocerySelection()),
            ),
          );
        }
        final selection = firstBook;
        final labels = switch (s) {
          CookingGoals() => goals,
          CookingDays() => {frequency},
          RecipeSources() => sources,
          FirstBook() => {
            [0, 4, 5].indexOf(selection.index),
          },
          _ => const <int>{},
        };
        final tab = switch (s) {
          Cookbooks() || DishLibrary() || OpenBook() || DiscoverDish() => 0,
          MealWeek() => 1,
          GroceryList() => 3,
          _ => null,
        };
        final large =
            s is KitchenWelcome ||
            s is BookCreated ||
            s is Cookbooks ||
            s is DishLibrary ||
            s is ImportPreview;
        final heading = switch (s) {
          KitchenPlus() => 'ReciMe Plus',
          OpenBook() => shelf.books[book].title,
          SaveDish() => c.save,
          ImportLink() => c.entries[19],
          DiscoverDish() => c.discover,
          DishDetail() => c.entries[21],
          ServingSize() => c.ingredients,
          CookingStep() => c.step(instruction + 1),
          MealWeek() => c.entries[24],
          GrocerySelection() => c.shop,
          GroceryList() => c.groceries,
          _ => 'ReciMe',
        };
        final monthly = s is KitchenPlans && plan is Monthly;
        final example = s is ImportPreview || s is SaveDish
            ? exampleDraft
            : null;
        final textExample =
            example != null && stack.any((page) => page is RecipeTextEntry);
        final books = example?.books ?? destinations;
        final revision = groceryRevision;
        bool currentPage() =>
            mounted && stage == s && revision == groceryRevision;

        final pendingTitle = draftTitle;
        bool currentReview() =>
            currentPage() &&
            !editingTitle &&
            pendingTitle == draftTitle &&
            identical(example, exampleDraft) &&
            identical(books, exampleDraft?.books ?? destinations);

        Future<void> editTitle() async {
          if (!currentReview()) return;
          final focus = FocusManager.instance.primaryFocus;
          final gesture = Navigator.of(
            context,
            rootNavigator: true,
          ).userGestureInProgressNotifier;
          editingTitle = true;
          try {
            if (example != null) {
              await edit();
              return;
            }
            final original = title(dish);
            final initial = pendingTitle ?? original;
            final name = (await input(c.entries[21], initial))?.trim();
            if (currentPage() &&
                name != null &&
                name.isNotEmpty &&
                name != initial) {
              setState(() => draftTitle = name == original ? null : name);
            }
          } finally {
            editingTitle = false;
            void restore() {
              if (gesture.value) return;
              gesture.removeListener(restore);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (currentPage() &&
                    !editingTitle &&
                    focus?.context?.mounted == true &&
                    ModalRoute.of(focus!.context!)?.isCurrent == true &&
                    focus.canRequestFocus) {
                  focus.requestFocus();
                }
              });
              WidgetsBinding.instance.ensureVisualUpdate();
            }

            if (focus != null) {
              if (gesture.value) {
                gesture.addListener(restore);
              } else {
                restore();
              }
            }
          }
        }

        void openLesson(KitchenStage destination) {
          if (!currentPage()) return;
          if (destination is SocialPost || destination is ImportPreview) {
            lessonFocus = null;
            lessonGesture = null;
            final focus = FocusManager.instance.primaryFocus;
            if (focus?.context != null &&
                ModalRoute.of(focus!.context!) == ModalRoute.of(context)) {
              lessonFocus = focus;
              lessonGesture = Navigator.of(
                context,
              ).userGestureInProgressNotifier;
            }
          }
          go(destination);
        }

        void leaveReview() {
          if (mounted &&
              stage is GrocerySelection &&
              revision == groceryRevision) {
            back();
          }
        }

        final listed = s is GrocerySelection
            ? basket.find(dish, portions)?.items ?? const <int>{}
            : const <int>{};
        final additions = s is GrocerySelection
            ? included.difference(listed).length
            : 0;
        final primary = switch (s) {
          KitchenAccount() when original => c.enter,
          KitchenWelcome() => j.start,
          ImportLesson() => c.experiment,
          FirstDish() => c.save,
          FirstBook() => c.create,
          KitchenQuestion() || BookCreated() => j.next,
          ImportPreview() => example == null ? c.bring : c.chooseBooks,
          SaveDish() => c.saveIn(books.length),
          ImportLink() =>
            link is EmptyRecipeLink ? c.reviewExample : c.reviewLink,
          DishDetail() => c.cook,
          ServingSize() => c.list,
          CookingStep() => instruction == 3 ? c.finish : c.next,
          GrocerySelection() =>
            additions == 0 && listed.isNotEmpty
                ? c.viewList
                : c.addItems(additions),
          _ => null,
        };
        final VoidCallback? submit = switch (s) {
          CookingGoals() || RecipeSources() when labels.isEmpty => null,
          ImportLesson() => () => openLesson(const SocialPost()),
          KitchenWelcome() || KitchenQuestion() when s is! FirstBook =>
            () => go(KitchenStage.order[s.index + 1]),
          KitchenAccount() when original => () => explain(
            c.enter,
            proceed: true,
          ),
          FirstBook() => () => saveFirst(selection),
          BookCreated() => () {
            if (mounted && stage is BookCreated && selection == firstBook) {
              go(const KitchenAccount());
            }
          },
          ImportPreview() => () {
            if (currentReview()) go(const SaveDish());
          },
          SaveDish() when books.isEmpty => null,
          SaveDish() => () {
            if (currentReview()) save(example);
          },
          ImportLink() => link is InvalidRecipeLink ? null : reviewLink,
          DishDetail() => () => go(const CookingStep()),
          ServingSize() => () => go(const GrocerySelection()),
          CookingStep() => () => changeStep(1),
          GrocerySelection() => included.isEmpty ? null : () => shop(revision),
          _ => null,
        };
        final secondary = switch (s) {
          KitchenAccount() when original => c.guest,
          KitchenWelcome() => c.login,
          ImportLesson() => c.skip,
          FirstDish() => c.find,
          _ => null,
        };
        final gap = switch (s) {
          KitchenQuestion() => 14.0,
          OpenBook() => 3.0,
          Cookbooks() => 7.0,
          DiscoverDish() => 17.0,

          KitchenWelcome() ||
          BookCreated() ||
          KitchenPlans() ||
          DishDetail() ||
          SaveDish() ||
          CookingStep() ||
          ImportPreview() ||
          ServingSize() ||
          GrocerySelection() => 3.0,
          KitchenAccount() || TrialPicker() => 21.0,
          DishLibrary() || MealWeek() => 6.0,
          _ => 16.0,
        };
        if (s is RecipeTextEntry) {
          return RecipeTextEntryWidget(
            source: s,
            initial: s.paste ? pastedRecipe : writtenRecipe,
            changed: (value) {
              if (!currentPage()) return;
              if (s.paste) {
                pastedRecipe = value;
              } else {
                writtenRecipe = value;
              }
            },
            close: () {
              if (currentPage()) back();
            },
            reviewExample: () {
              if (!currentPage()) return;
              exampleDraft = RecipeExampleDraft(++exampleGeneration);
              go(const ImportPreview());
            },
          );
        }
        if (s is SocialPost || s is AddDish) {
          return RecipeSheetWidget(
            original: original,
            post: s is SocialPost,
            lesson: s is SocialPost && exampleDraft != null,
            photos: photos,
            back: () {
              if (currentPage()) back();
            },
            open: () {
              if (currentPage()) go(const ImportPreview());
            },
            option: (index) {
              if (currentPage()) option(index);
            },
            explain: explain,
            style: style,
          );
        }
        return BaseScaffoldWidget(
          minimum: EdgeInsets.fromLTRB(
            20,
            47,
            20,
            tab != null
                ? 0
                : secondary != null || s is KitchenPlus
                ? 15
                : 32,
          ),
          bottomNavigationBar: tab == null
              ? null
              : KitchenTabsWidget(tab, go, original: original),
          header: s is KitchenQuestion
              ? Transform.translate(
                  offset: const Offset(0, -4),
                  child: BaseStepHeaderWidget(
                    page: s.index,
                    count: 6,
                    label: '${s.index} ${j.ofWord} 6',
                    onPrevious: back,
                  ),
                )
              : BaseActionBarWidget(
                  children: [
                    if (s is KitchenPlus)
                      IconButton(
                        tooltip: c.allPlans,
                        onPressed: () => go(
                          s is KitchenPlans
                              ? const TrialExplainer()
                              : const KitchenPlans(),
                        ),
                        icon: const ProfileIconWidget(Icons.star, size: 30),
                      )
                    else if (!large)
                      BackButton(
                        onPressed: s is GrocerySelection ? leaveReview : back,
                      ),
                    Expanded(
                      child: JourneyTextWidget(
                        heading,
                        large ? 26 : 20,
                        large ? 32 : 25,
                        bold: true,
                        center: !large,
                        tracking: large ? -1 : -.65,
                      ),
                    ),
                    switch (s) {
                      KitchenAccount() => TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                          alignment: AlignmentDirectional.centerEnd,
                        ),
                        onPressed: () => go(const TrialExplainer()),
                        child: JourneyTextWidget(c.skip, 15, 20, muted: true),
                      ),
                      ImportPreview() => TextButton(
                        onPressed: () {
                          if (currentPage()) back();
                        },
                        child: Text(c.cancel),
                      ),
                      KitchenPlus() => CloseButton(
                        onPressed: () => go(const Cookbooks()),
                      ),
                      Cookbooks() ||
                      DishLibrary() ||
                      OpenBook() ||
                      GroceryList() => IconButton(
                        focusNode: s is GroceryList ? groceryFocus : null,
                        tooltip: s is GroceryList ? c.list : c.add,
                        onPressed: () {
                          if (s is GroceryList &&
                              (stage != s || revision != groceryRevision)) {
                            return;
                          }
                          if (s is GroceryList) {
                            groceryGesture = Navigator.of(
                              context,
                            ).userGestureInProgressNotifier;
                          }
                          go(
                            s is GroceryList
                                ? const GrocerySelection()
                                : const AddDish(),
                          );
                        },
                        alignment: AlignmentDirectional.centerEnd,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        color: theme.colors.contentPrimary,
                        icon: const Icon(Icons.add, size: 22),
                      ),
                      MealWeek() => IconButton(
                        tooltip: c.add,
                        onPressed: () => meal(
                          [0, 1, 2].firstWhere(
                            (i) => meals.at(day, i) == null,
                            orElse: () => 2,
                          ),
                        ),
                        alignment: AlignmentDirectional.centerEnd,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        color: theme.colors.contentPrimary,
                        icon: const Icon(Icons.add, size: 22),
                      ),
                      DishDetail() => IconButton(
                        isSelected: shelf.books.last.items.contains(dish),
                        alignment: AlignmentDirectional.centerEnd,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        color: theme.colors.contentPrimary,
                        tooltip: shelf.books.last.title,
                        onPressed: () =>
                            setState(() => shelf = shelf.favorite(dish)),
                        icon: Icon(
                          shelf.books.last.items.contains(dish)
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                      ),
                      ServingSize() => IconButton(
                        tooltip: c.shop,
                        onPressed: () => go(const GrocerySelection()),
                        icon: const Icon(Icons.shopping_cart_outlined),
                      ),
                      SaveDish() ||
                      ImportLink() ||
                      DiscoverDish() => CloseButton(onPressed: back),
                      GrocerySelection() => CloseButton(onPressed: leaveReview),
                      CookingStep() => CloseButton(onPressed: closeCooking),
                      _ => const SizedBox.square(dimension: 48),
                    },
                  ],
                ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: gap),
              if (s is KitchenWelcome ||
                  s is KitchenQuestion ||
                  s is BookCreated ||
                  s is KitchenAccount)
                KitchenIntroWidget(
                  original: original,
                  stage: s,
                  photos: photos,
                  dish: dish,
                  selected: labels,
                  onChoice: s is FirstBook
                      ? (index) {
                          if (mounted && stage == s && selection == firstBook) {
                            choice(index);
                          }
                        }
                      : choice,
                  pick: (value) => setState(() => dish = value),
                  open: s is ImportLesson ? openLesson : go,
                  book: shelf.books[selection.index],
                  additions: selection.additions,
                  changeSuggestion: (item) => changeSuggestion(selection, item),
                  explain: (label) => explain(label, proceed: true),
                )
              else if (s is KitchenPlus)
                KitchenPlusWidget(
                  stage: s,
                  photos: photos,
                  trial: trial,
                  setTrial: (value) => setState(() => trial = value),
                  plan: plan,
                  setPlan: (value) => setState(() => plan = value),
                  reminder: reminder,
                  toggle: () => setState(() => reminder = !reminder),
                  open: go,
                )
              else if (s is Cookbooks ||
                  s is DishLibrary ||
                  s is OpenBook ||
                  s is DiscoverDish)
                KitchenLibraryWidget(
                  stage: s,
                  photos: photos,
                  shelf: shelf,
                  imports: [for (final entry in imports) entry.dish],
                  book: book,
                  open: go,
                  pick: pick,
                  openBook: (value) {
                    if (!currentPage()) return;
                    final index = shelf.books.indexOf(value);
                    if (index < 0) return;
                    book = index;
                    go(const OpenBook());
                  },
                  favorite: (value) =>
                      setState(() => shelf = shelf.favorite(value)),
                  rename: (value) {
                    if (currentPage()) rename(value);
                  },
                  title: title,
                )
              else if (s is MealWeek)
                MealPlanWidget(
                  plan: meals,
                  day: day,
                  setDay: (value) {
                    if (stage is! MealWeek ||
                        choosingRecipe ||
                        revision != groceryRevision) {
                      return;
                    }
                    setState(() {
                      day = value;
                      groceryRevision++;
                    });
                  },
                  edit: meal,
                  select: pick,
                  photos: photos,
                  title: title,
                )
              else if (s is GroceryList)
                GroceryWidget(
                  basket: basket,
                  group: group,
                  onGroup: (value) => setState(() => group = value),
                  toggle: (source, ingredient) {
                    if (!mounted ||
                        stage is! GroceryList ||
                        revision != groceryRevision) {
                      return;
                    }
                    setState(() => basket = basket.toggle(source, ingredient));
                  },
                  title: title,
                )
              else
                RecipeMethodWidget(
                  stage: s,
                  localExample: example != null,
                  listed: listed,
                  dish: example != null || s is ImportLink
                      ? const Pasta()
                      : dish,
                  photos: photos,
                  name: textExample
                      ? c.dishes.first
                      : example != null || s is ImportLink
                      ? example?.title ?? title(const Pasta())
                      : s is ImportPreview || s is SaveDish
                      ? draftTitle ?? title(dish)
                      : title(dish),
                  edit: textExample
                      ? null
                      : s is ImportPreview || s is SaveDish
                      ? editTitle
                      : edit,
                  portions: example == null ? portions : 2,
                  setPortions: (value) => setState(() => portions = value),
                  checked: example != null
                      ? const <int>{}
                      : s is GrocerySelection
                      ? included
                      : checked,
                  toggle: (value) {
                    if (!mounted ||
                        (s is SaveDish && !currentReview()) ||
                        (s is GrocerySelection &&
                            (stage is! GrocerySelection ||
                                revision != groceryRevision))) {
                      return;
                    }
                    setState(() {
                      if (example != null) {
                        exampleDraft = exampleDraft?.toggle(value);
                      } else if (s is SaveDish) {
                        destinations = toggle(destinations, value);
                      } else if (s is GrocerySelection) {
                        included = toggle(included, value);
                        groceryRevision++;
                      } else {
                        checked = toggle(checked, value);
                      }
                    });
                  },
                  section: section,
                  setSection: (value) => setState(() => section = value),
                  open: go,
                  step: instruction,
                  clock: instruction == step
                      ? clock
                      : CookingClock(const [600, 120, 60, 30][instruction]),
                  start: start,
                  books: books,
                  shelf: shelf,
                  link: link,
                  updateLink: (value) =>
                      setState(() => link = RecipeLinkInput.parse(value)),
                ),
            ],
          ),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s is MealWeek)
                GenerateListWidget(
                  generate: () => generate(context, revision),
                  focusNode: plannerFocus,
                  style: style,
                  meals: meals,
                  day: day,
                ),
              if (primary != null && (s is ImportLink || example != null))
                ServingFooterWidget(
                  label: primary,
                  open: submit,
                  artwork: RecipeArtwork.book,
                  focusNode: s is ImportLink ? linkReviewFocus : null,
                )
              else if (primary != null)
                BaseStepActionsWidget(
                  fixed: true,
                  primary: primary,
                  style: style,
                  onPressed: submit,
                  secondary: secondary,
                  onSecondary: s is ImportLesson
                      ? () => openLesson(const FirstDish())
                      : () => go(
                          s is KitchenAccount
                              ? const TrialExplainer()
                              : s is KitchenWelcome
                              ? const KitchenAccount()
                              : const DiscoverDish(),
                        ),
                ),
              if (s is KitchenPlus)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    JourneyTextWidget(
                      monthly
                          ? '${j.monthlyPrice} · ${c.noTrial}'
                          : trial == 1
                          ? '${c.offers.last}. ${c.renew}.'
                          : j.disclaimer,
                      14,
                      19,
                      muted: true,
                      center: true,
                      tracking: -.4,
                    ),
                    const SizedBox(height: 14),
                    if (original && s is KitchenPlans)
                      OriginalPlanActionWidget(
                        label: monthly
                            ? c.monthly
                            : trial == 1
                            ? c.offers.last
                            : c.startTrial,
                        onPressed: () => explain('ReciMe Plus', proceed: true),
                      )
                    else
                      MemberActionWidget(
                        trial == 1 ? c.offers.last : c.startTrial,
                        style: style,
                        onPressed: () => s is TrialExplainer
                            ? go(const TrialPicker())
                            : explain('ReciMe Plus', proceed: true),
                      ),
                    GymLegalWidget(short: false, onExplain: explain),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
