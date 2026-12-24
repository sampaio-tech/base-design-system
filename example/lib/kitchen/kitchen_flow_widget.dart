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
import 'kitchen_data.dart';
import 'kitchen_parts_widget.dart';
import 'kitchen_intro_widget.dart';
import 'kitchen_library_widget.dart';
import 'kitchen_plus_widget.dart';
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

final class _KitchenFlowWidgetState extends State<KitchenFlowWidget> {
  late KitchenStage stage = widget.initial;
  List<KitchenStage> stack = const [];
  Set<int> goals = const {1, 3},
      sources = const {1, 3},
      destinations = const {0, 5},
      checked = const {},
      included = const {0, 1, 2, 3, 4};
  Set<Dish> added = const {};
  int frequency = 1,
      firstBook = 0,
      book = 0,
      section = 0,
      step = 0,
      day = 0,
      group = 0,
      trial = 0;
  late int portions = stage is ServingSize ? 4 : 2;
  bool reminder = true;
  Subscription plan = const Annual();
  Dish dish = const Pasta();
  String? link;
  late RecipeShelf shelf;
  late List<String> names;
  bool initialized = false;
  MealPlan meals = MealPlan.sample;
  GroceryBatch batch = const GroceryBatch(Pasta(), 2, {0, 1, 2, 3, 4}, {0, 1});
  CookingClock clock = const CookingClock(600);
  Timer? ticker;
  KitchenCopy get copy => KitchenCopy.of(context);
  int nextKey = 0;
  List<({ImportedSample dish, String title})> imports = const [];
  String? draftTitle;
  String title(Dish value) => value is ImportedSample
      ? imports.firstWhere((entry) => entry.dish == value).title
      : names[value.index];
  void renameDish(String value) {
    if (stage is ImportPreview || stage is SaveDish) {
      draftTitle = value;
      return;
    }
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
    ticker?.cancel();
    super.dispose();
  }

  void go(KitchenStage next) {
    if (next == stage) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ticker?.cancel();
    setState(() {
      if (next is CookingStep) {
        step = 0;
        clock = const CookingClock(600);
      }
      if (next is ImportLink) {
        link = null;
        dish = const Pasta();
      }
      if (next is ImportPreview) draftTitle = null;
      if (next is ImportPreview || next is SocialPost) {
        dish = const Pasta();
        portions = 2;
        checked = const {};
      }
      if (next is GrocerySelection) {
        included = const {0, 1, 2, 3, 4};
      }
      if (next is Cookbooks) {
        stack = const [];
      } else {
        stack = [...stack, stage];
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
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      stage = stack.last;
      stack = stack.sublist(0, stack.length - 1);
    });
  }

  void closeCooking() {
    ticker?.cancel();
    if (stack.lastOrNull is DishDetail) {
      step = 0;
      back();
    } else {
      go(const DishDetail());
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
      firstBook = [0, 4, 5][i];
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

  void saveFirst() {
    shelf = shelf.save(dish, {firstBook});
    go(const BookCreated());
  }

  void save() {
    if (draftTitle != null || link != null) {
      final value = ImportedSample(nextKey++);
      imports = List.unmodifiable([
        (dish: value, title: draftTitle ?? title(dish)),
        ...imports,
      ]);
      dish = value;
      draftTitle = null;
    }
    shelf = shelf.save(dish, destinations);
    book = destinations.first;
    go(const Cookbooks());
    go(const OpenBook());
  }

  Future<String?> input(String label, String value) => showDialog<String>(
    context: context,
    builder: (_) => InputDialogWidget(label: label, initial: value),
  );
  Future<void> rename(RecipeBook value) async {
    final result = await input(copy.entries[14], value.title);
    if (result != null && mounted) {
      setState(
        () => shelf = shelf.replace(
          shelf.books.indexOf(value),
          value.rename(result),
        ),
      );
    }
  }

  Future<void> edit() async {
    final result = await input(
      copy.entries[21],
      stage is ImportPreview || stage is SaveDish
          ? draftTitle ?? title(dish)
          : title(dish),
    );
    if (result != null && mounted) {
      setState(() => renameDish(result));
    }
  }

  Future<void> explain(String text, {bool proceed = false}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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

  void option(int i) async {
    if (i == 0) {
      go(const ImportLink());
      return;
    }
    if (i < 3) {
      explain(copy.options[i]);
      return;
    }
    final value = await input(copy.options[i], '');
    if (value == null || !mounted) return;
    go(const ImportPreview());
    draftTitle = value;
  }

  Future<void> meal(int index) async {
    final choices = [...Dish.all, for (final item in imports) item.dish];
    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (i, item) in choices.indexed)
              ListTile(
                title: Text(title(item)),
                onTap: () => Navigator.pop(context, i),
              ),
            if (meals.at(day, index) != null)
              ListTile(
                title: Text(copy.remove),
                onTap: () => Navigator.pop(context, -1),
              ),
          ],
        ),
      ),
    );
    if (mounted && result != null) {
      setState(
        () =>
            meals = meals.set(day, index, result < 0 ? null : choices[result]),
      );
    }
  }

  void generate() {
    dish = [
      for (final i in [2, 1, 0]) meals.at(day, i),
    ].nonNulls.first;
    portions = 2;
    go(const GrocerySelection());
  }

  void shop() {
    batch = GroceryBatch(dish, portions, Set.unmodifiable(included), const {});
    group = 0;
    go(const GroceryList());
  }

  @override
  Widget build(BuildContext context) {
    final s = stage,
        c = copy,
        j = JourneyCopy.of(context),
        theme = BaseThemeWidget.of(context),
        photos = widget.photos;
    final colors = theme.colors;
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
    final labels = switch (s) {
      CookingGoals() => goals,
      CookingDays() => {frequency},
      RecipeSources() => sources,
      FirstBook() => {
        [0, 4, 5].indexOf(firstBook),
      },
      BookCreated() => {firstBook},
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
      CookingStep() => c.step(step + 1),
      MealWeek() => c.entries[24],
      GrocerySelection() => c.shop,
      GroceryList() => c.groceries,
      _ => 'ReciMe',
    };
    final monthly = s is KitchenPlans && plan is Monthly;
    final primary = switch (s) {
      KitchenAccount() when original => c.enter,
      KitchenWelcome() => j.start,
      ImportLesson() => c.experiment,
      FirstDish() => c.save,
      FirstBook() => c.create,
      KitchenQuestion() || BookCreated() => j.next,
      ImportPreview() => c.bring,
      SaveDish() => c.saveIn(destinations.length),
      ImportLink() => c.review,
      DishDetail() => c.cook,
      ServingSize() => c.list,
      CookingStep() => step == 3 ? c.finish : c.next,
      GrocerySelection() => c.addItems(included.length),
      _ => null,
    };
    final VoidCallback? submit = switch (s) {
      CookingGoals() || RecipeSources() when labels.isEmpty => null,
      KitchenWelcome() || KitchenQuestion() when s is! FirstBook => () => go(
        KitchenStage.order[s.index + 1],
      ),
      KitchenAccount() when original => () => explain(c.enter, proceed: true),
      FirstBook() => saveFirst,
      BookCreated() => () => go(const KitchenAccount()),
      ImportPreview() => () => go(const SaveDish()),
      SaveDish() => destinations.isEmpty ? null : save,
      ImportLink() =>
        link == null || validRecipeLink(link!)
            ? () => go(const ImportPreview())
            : null,
      DishDetail() => () => go(const CookingStep()),
      ServingSize() => () => go(const GrocerySelection()),
      CookingStep() => () => changeStep(1),
      GrocerySelection() => included.isEmpty ? null : shop,
      _ => null,
    };
    final secondary = switch (s) {
      KitchenAccount() when original => c.guest,
      KitchenWelcome() => c.login,
      ImportLesson() => c.skip,
      FirstDish() => c.find,
      _ => null,
    };
    final padding = MediaQuery.paddingOf(context);
    final gap = switch (s) {
      KitchenQuestion() => 14.0,
      KitchenWelcome() ||
      BookCreated() ||
      OpenBook() ||
      KitchenPlans() ||
      DishDetail() ||
      SaveDish() ||
      CookingStep() ||
      ImportPreview() ||
      ServingSize() ||
      GrocerySelection() => 3.0,
      KitchenAccount() || TrialPicker() => 21.0,
      Cookbooks() || DishLibrary() || MealWeek() => 6.0,
      _ => 16.0,
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: s is SocialPost || s is AddDish
          ? RecipeSheetWidget(
              original: original,
              post: s is SocialPost,
              photos: photos,
              back: back,
              open: () => go(const ImportPreview()),
              option: option,
              explain: explain,
              style: style,
            )
          : Scaffold(
              backgroundColor: colors.backgroundPrimary,
              bottomNavigationBar: tab == null
                  ? null
                  : KitchenTabsWidget(tab, go, original: original),
              body: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  padding.top.clamp(47, double.infinity),
                  20,
                  tab != null
                      ? 0
                      : padding.bottom.clamp(
                          secondary != null || s is KitchenPlus ? 15 : 32,
                          double.infinity,
                        ),
                ),
                child: CustomScrollView(
                  key: ValueKey(s),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (s is KitchenQuestion)
                            Transform.translate(
                              offset: const Offset(0, -4),
                              child: BaseStepHeaderWidget(
                                page: s.index,
                                count: 6,
                                label: '${s.index} ${j.ofWord} 6',
                                onPrevious: back,
                              ),
                            )
                          else
                            Row(
                              children: [
                                if (s is KitchenPlus)
                                  IconButton(
                                    tooltip: c.allPlans,
                                    onPressed: () => go(
                                      s is KitchenPlans
                                          ? const TrialExplainer()
                                          : const KitchenPlans(),
                                    ),
                                    icon: const ProfileIconWidget(
                                      Icons.star,
                                      size: 30,
                                    ),
                                  )
                                else if (!large)
                                  BackButton(onPressed: back),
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
                                    onPressed: () => go(const TrialExplainer()),
                                    child: Text(c.skip),
                                  ),
                                  ImportPreview() => TextButton(
                                    onPressed: back,
                                    child: Text(c.cancel),
                                  ),
                                  KitchenPlus() => CloseButton(
                                    onPressed: () => go(const Cookbooks()),
                                  ),
                                  Cookbooks() ||
                                  DishLibrary() ||
                                  OpenBook() ||
                                  GroceryList() => IconButton(
                                    tooltip: c.add,
                                    onPressed: () => go(
                                      s is GroceryList
                                          ? const GrocerySelection()
                                          : const AddDish(),
                                    ),
                                    icon: const Icon(Icons.add),
                                  ),
                                  MealWeek() => IconButton(
                                    tooltip: c.add,
                                    onPressed: () => meal(
                                      [0, 1, 2].firstWhere(
                                        (i) => meals.at(day, i) == null,
                                        orElse: () => 2,
                                      ),
                                    ),
                                    icon: const Icon(Icons.add),
                                  ),
                                  DishDetail() => IconButton(
                                    tooltip: c.books.last,
                                    onPressed: () => setState(
                                      () => shelf = shelf.favorite(dish),
                                    ),
                                    icon: Icon(
                                      shelf.books.last.items.contains(dish)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                    ),
                                  ),
                                  ServingSize() => IconButton(
                                    tooltip: c.shop,
                                    onPressed: () =>
                                        go(const GrocerySelection()),
                                    icon: const Icon(
                                      Icons.shopping_cart_outlined,
                                    ),
                                  ),
                                  SaveDish() ||
                                  ImportLink() ||
                                  DiscoverDish() ||
                                  GrocerySelection() => CloseButton(
                                    onPressed: back,
                                  ),
                                  CookingStep() => CloseButton(
                                    onPressed: closeCooking,
                                  ),
                                  _ => const SizedBox.square(dimension: 48),
                                },
                              ],
                            ),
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
                              onChoice: choice,
                              pick: (value) => setState(() => dish = value),
                              open: go,
                              added: added,
                              add: (item) => setState(() {
                                added = toggle(added, item);
                                shelf = shelf.replace(
                                  firstBook,
                                  added.contains(item)
                                      ? shelf.books[firstBook].include(item)
                                      : shelf.books[firstBook].remove(item),
                                );
                              }),
                              explain: (label) => explain(label, proceed: true),
                            )
                          else if (s is KitchenPlus)
                            KitchenPlusWidget(
                              stage: s,
                              photos: photos,
                              trial: trial,
                              setTrial: (value) =>
                                  setState(() => trial = value),
                              plan: plan,
                              setPlan: (value) => setState(() => plan = value),
                              reminder: reminder,
                              toggle: () =>
                                  setState(() => reminder = !reminder),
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
                              imports: [
                                for (final entry in imports) entry.dish,
                              ],
                              book: book,
                              open: go,
                              pick: pick,
                              openBook: (value) {
                                book = shelf.books.indexOf(value);
                                go(const OpenBook());
                              },
                              favorite: (value) =>
                                  setState(() => shelf = shelf.favorite(value)),
                              rename: rename,
                              title: title,
                            )
                          else if (s is MealWeek)
                            MealPlanWidget(
                              plan: meals,
                              day: day,
                              setDay: (value) => setState(() => day = value),
                              edit: meal,
                              select: pick,
                              photos: photos,
                              title: title,
                              generate: generate,
                              style: style,
                            )
                          else if (s is GroceryList)
                            GroceryWidget(
                              batch: batch,
                              group: group,
                              onGroup: (value) => setState(() => group = value),
                              toggle: (value) =>
                                  setState(() => batch = batch.toggle(value)),
                              title: title(batch.dish),
                            )
                          else
                            RecipeMethodWidget(
                              stage: s,
                              dish: dish,
                              photos: photos,
                              name: s is ImportPreview || s is SaveDish
                                  ? draftTitle ?? title(dish)
                                  : title(dish),
                              edit: edit,
                              portions: portions,
                              setPortions: (value) =>
                                  setState(() => portions = value),
                              checked: s is GrocerySelection
                                  ? included
                                  : checked,
                              toggle: (value) => setState(() {
                                if (s is SaveDish) {
                                  destinations = toggle(destinations, value);
                                } else if (s is GrocerySelection) {
                                  included = toggle(included, value);
                                } else {
                                  checked = toggle(checked, value);
                                }
                              }),
                              section: section,
                              setSection: (value) =>
                                  setState(() => section = value),
                              open: go,
                              step: step,
                              clock: clock,
                              start: start,
                              books: destinations,
                              link: link,
                              updateLink: (value) =>
                                  setState(() => link = value),
                            ),
                        ],
                      ),
                    ),
                    if (primary != null)
                      BaseStepActionsWidget(
                        primary: primary,
                        style: style,
                        onPressed: submit,
                        secondary: secondary,
                        onSecondary: () => go(
                          s is KitchenAccount
                              ? const TrialExplainer()
                              : s is KitchenWelcome
                              ? const KitchenAccount()
                              : s is FirstDish
                              ? const DiscoverDish()
                              : const FirstDish(),
                        ),
                      ),
                    if (s is KitchenPlus)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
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
                            MemberActionWidget(
                              monthly
                                  ? c.monthly
                                  : trial == 1
                                  ? c.offers.last
                                  : c.startTrial,
                              style: style,
                              onPressed: () => s is TrialExplainer
                                  ? go(const TrialPicker())
                                  : explain('ReciMe Plus', proceed: true),
                            ),
                            GymLegalWidget(short: false, onExplain: explain),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
