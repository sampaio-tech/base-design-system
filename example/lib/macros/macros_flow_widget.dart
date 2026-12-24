import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'dart:math';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../showcase/gallery_directory.dart' show normalizeGalleryQuery;
import 'illustration.dart';
import 'macros_data.dart';
import 'macros_copy.dart';
part 'controls_widget.dart';
part 'sheet_widget.dart';
part 'diary_widget.dart';
part 'food_widget.dart';
part 'targets_widget.dart';

final class MacrosGroupWidget extends StatelessWidget {
  const MacrosGroupWidget({super.key, required this.open});
  final ValueChanged<MacrosStage> open;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeaderWidget(title: 'Macros'),
        Wrap(
          spacing: 8,
          children: [
            for (final stage in const [Diary(), DailyGoals(), FoodSearch()])
              FilledButton.tonal(
                onPressed: () => open(stage),
                child: Text(copy(stage.english, stage.portuguese)),
              ),
          ],
        ),
        ExpansionTile(
          key: const PageStorageKey('macros/direct'),
          title: Text(copy('All screens', 'Todas as telas')),
          children: [
            for (final stage in MacrosStage.order)
              ListTile(
                title: Text(copy(stage.english, stage.portuguese)),
                onTap: () => open(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class MacrosFlowWidget extends StatefulWidget {
  const MacrosFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
  });
  final MacrosStage initial;
  final VoidCallback onExit;
  @override
  State<MacrosFlowWidget> createState() => _MacrosFlowWidgetState();
}

final class _MacrosFlowWidgetState extends State<MacrosFlowWidget> {
  static final today = DateTime(2026, 12, 24);
  DateTime day = today;
  Journal journal = const Journal.empty();
  Set<int> activeDays = const {0, 1, 2, 3, 4, 5, 6};
  Targets targets = const Targets.defaults();
  bool ready = false, showSnacks = true;
  List<Food> saved = const [];
  late MacrosStage tab = switch (widget.initial) {
    Profile() || DailyGoals() || MealGoals() => widget.initial,
    _ => const Diary(),
  };
  late bool searching =
      widget.initial is FoodSearch ||
      widget.initial is AddOptions ||
      widget.initial is Portion;
  Food? selected;
  Meal meal = const Breakfast();
  double weight = 100;
  int water = 3250, fiber = 25;
  int mealIndex = 0;
  Copy get copy => Copy.of(context);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    if (widget.initial is LoggedDay) journal = copy.example(today);
    if (widget.initial is Portion) selected = copy.rice;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initial is Calendar) calendar();
      if (widget.initial is DayMenu) menu();
    });
  }

  void back() {
    if (selected != null) {
      setState(() => selected = null);
    } else if (searching) {
      setState(() => searching = false);
    } else {
      widget.onExit();
    }
  }

  void navigate(MacrosStage? destination) {
    if (destination == null) {
      settings();
      return;
    }
    setState(() => tab = destination);
  }

  void register(Food food, double quantity, bool save) {
    setState(() {
      journal = journal.add(Entry(day, meal, food, quantity));
      if (save && !saved.contains(food)) {
        saved = List.unmodifiable([...saved, food]);
      }
      selected = null;
      searching = false;
    });
  }

  void browse(Meal destination) => setState(() {
    meal = destination;
    searching = true;
  });
  void change(Entry entry, Meal? destination) =>
      setState(() => journal = journal.move(entry, destination));
  Future<void> calendar() async {
    final result = await present<DateTime>(
      context,
      MonthWidget(day, today),
      510,
    );
    if (mounted && result != null) setState(() => day = result);
  }

  Future<void> settings() async {
    final result = await choose(context, copy.settings, [
      option(copy('Show snacks', 'Exibir lanches'), spot: Illustration.apple),
      option(
        copy('Hide empty snacks', 'Ocultar lanches vazios'),
        icon: BaseIconData.delete,
      ),
    ]);
    if (mounted && result != null) setState(() => showSnacks = result == 0);
  }

  void details() =>
      message(context, copy.analysis, copy.summary(journal.total(day)));
  Future<void> menu() async {
    final result = await choose(
      context,
      day == today
          ? copy('Today, December 24', 'Hoje, 24 de dezembro')
          : copy.date(day),
      [
        option(copy.analysis, icon: BaseIconData.chart),
        option(copy('Copy meals', 'Copiar refeições')),
        option(
          copy('Export', 'Exportar'),
          icon: BaseIconData.share,
          locked: true,
        ),
        option(
          copy('Notes', 'Anotações'),
          icon: BaseIconData.edit,
          locked: true,
        ),
        option(copy.settings, icon: BaseIconData.settings),
        option(copy('Templates', 'Modelos'), icon: BaseIconData.book),
      ],
    );
    if (!mounted || result == null) return;
    switch (result) {
      case 0:
        details();
      case 1:
        if (journal.items(day).isEmpty) {
          await message(
            context,
            copy('Copy meals', 'Copiar refeições'),
            copy('No meals recorded.', 'Não há refeições registradas.'),
          );
          return;
        }
        final target = await present<DateTime>(
          context,
          MonthWidget(day, today),
          510,
        );
        if (mounted && target != null) {
          setState(() {
            journal = journal.copy(day, target);
            day = target;
          });
        }
      case 2:
      case 3:
        await locked(context);
      case 4:
        await settings();
      case 5:
        await message(
          context,
          copy('Templates', 'Modelos'),
          copy('No saved templates.', 'Nenhum modelo salvo.'),
        );
    }
  }

  Future<void> edit(
    String title,
    String unit,
    num initial,
    ValueChanged<double> apply, {
    bool fractions = false,
  }) async {
    final result = await editValues(
      context,
      title,
      [unit],
      [initial],
      fractions: fractions,
    );
    if (mounted && result != null) setState(() => apply(result.values.first));
  }

  Future<void> split(bool meals) async {
    final result = await editValues(
      context,
      meals ? copy.changeMeals : copy.adjust,
      [
        for (final label in meals ? Meal.all.map(copy.meal) : copy.labels)
          '$label (%)',
      ],
      meals ? targets.meals : targets.macros,
      split: true,
    );
    if (!mounted || result == null) return;
    final values = result.values.map((v) => v.toInt()).toList();
    setState(
      () => targets = meals
          ? targets.update(distribution: values)
          : targets.update(split: values),
    );
  }

  Future<void> selectMeal() async {
    final value = await choose(context, copy.distribution, [
      for (final item in Meal.all) option(copy.meal(item), spot: item.icon),
    ]);
    if (mounted && value != null) setState(() => mealIndex = value);
  }

  @override
  Widget build(BuildContext context) => BaseFlowWidget<MacrosStage>(
    steps: [
      const Diary(),
      if (searching) const FoodSearch(),
      if (selected != null) const Portion(),
    ],
    onBack: back,
    builder: (context, stage) {
      if (stage is Portion && selected != null) {
        return PortionWidget(food: selected!, onBack: back, onAdd: register);
      }
      if (stage is FoodSearch || stage is Portion) {
        return SearchWidget(
          showOptions: widget.initial is AddOptions,
          initialQuery: widget.initial is FoodSearch ? copy.coffee : '',
          saved: saved,
          onBack: back,
          onChoose: (food) => setState(() => selected = food),
          onAdd: register,
        );
      }
      final footer = DockWidget(tab, navigate);
      if (tab is Profile) {
        return ProfileWidget(
          footer: footer,
          weight: weight,
          water: water,
          onWeight: () => edit(
            copy.weight,
            'kg',
            weight,
            (number) => weight = number,
            fractions: true,
          ),
          onWater: () =>
              edit(copy.water, 'ml', water, (number) => water = number.toInt()),
        );
      }
      if (tab is DailyGoals || tab is MealGoals) {
        return TargetsWidget(
          footer: footer,
          targets: targets,
          lower: tab is MealGoals,
          days: activeDays,
          onDays: (days) => setState(() => activeDays = days),
          onCalories: () => edit(
            copy.goal,
            'kcal',
            targets.calories,
            (number) => targets = targets.update(energy: number.toInt()),
          ),
          onSplit: split,
          onOther: () => edit(
            copy.other,
            copy('Fiber (g)', 'Fibras (g)'),
            fiber,
            (number) => fiber = number.toInt(),
          ),
          mealIndex: mealIndex,
          onMeal: selectMeal,
        );
      }
      return DiaryWidget(
        day: day,
        today: today,
        footer: footer,
        targets: activeDays.contains(day.weekday % 7)
            ? targets
            : const Targets.defaults(),
        journal: journal,
        showSnacks: showSnacks,
        onAdd: browse,
        onMove: change,
        onDay: (date) => setState(() => day = date),
        onMenu: menu,
        onCalendar: calendar,
        onDetails: details,
      );
    },
  );
}
