import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/gestures.dart' as gestures;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' as scheduler;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_svg/flutter_svg.dart';
import '../health/health_flow_widget.dart'
    show HealthTextWidget, HealthSpotWidget;
import '../macros/illustration.dart';
import '../macros/macros_copy.dart';
import '../macros/macros_data.dart';
import '../macros/macros_flow_widget.dart'
    show
        LabelWidget,
        TapWidget,
        SpotWidget,
        ControlWidget,
        Palette,
        motion,
        narrow,
        present,
        choose,
        option,
        message,
        MonthWidget,
        amount,
        SheetTitleWidget;
import '../showcase/gallery_directory.dart' show normalizeGalleryQuery;
import 'coral_data.dart';

part 'coral_setup_widget.dart';
part 'coral_controls_widget.dart';
part 'coral_diary_widget.dart';
part 'coral_drag.dart';
part 'coral_registration_widget.dart';

final class CoralGroupWidget extends StatelessWidget {
  const CoralGroupWidget({super.key, required this.open});
  final ValueChanged<CoralStage> open;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Column(
      children: [
        const BaseSectionHeaderWidget(title: CoralStage.family),
        for (final (index, stage) in CoralStage.order.indexed)
          BaseListItemWidget(
            key: ValueKey('coral/screen/$index'),
            title: copy(stage.english, stage.portuguese),
            trailing: const BaseIconWidget(BaseIconData.following),
            onPressed: () => open(stage),
          ),
      ],
    );
  }
}

final class CoralFlowWidget extends StatefulWidget {
  const CoralFlowWidget({
    super.key,
    required this.initial,
    required this.session,
    required this.onChanged,
    required this.onExit,
  });
  final CoralStage initial;
  final CoralSession session;
  final ValueChanged<CoralSession> onChanged;
  final VoidCallback onExit;
  @override
  State<CoralFlowWidget> createState() => _CoralFlowWidgetState();
}

final class _CoralFlowWidgetState extends State<CoralFlowWidget> {
  late List<CoralStage> steps = [
    if (widget.initial is! CoralWelcome && widget.initial is! CoralDiary)
      const CoralDiary(),
    widget.initial,
  ];
  Meal meal = const Snacks();
  Food food = CoralSession.yogurt;
  Entry? editing;
  CoralFilter filter = CoralFilter.recent;
  CoralSession get session => widget.session;
  Copy get copy => Copy.of(context);
  bool presenting = false;
  final mealAnchors = List<GlobalKey>.generate(
    CoralSession.meals.length,
    (index) => GlobalKey(),
  );

  void revealMeal(Meal target) {
    go(const CoralDiary());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor =
          mealAnchors[CoralSession.meals.indexOf(target)].currentContext;
      if (anchor != null) {
        Scrollable.ensureVisible(anchor, duration: motion(context));
      }
    });
  }

  void go(CoralStage stage) {
    if (steps.last == stage) return;
    FocusScope.of(context).unfocus();
    setState(() => steps = stage is CoralDiary ? [stage] : [...steps, stage]);
  }

  void back() {
    if (steps.length == 1) {
      widget.onExit();
    } else {
      FocusScope.of(context).unfocus();
      setState(() => steps = steps.sublist(0, steps.length - 1));
    }
  }

  void search(Meal target, {CoralFilter shelf = CoralFilter.recent}) {
    meal = target;
    filter = shelf;
    go(const CoralSearch());
  }

  void portion(Food value, {Entry? original}) {
    if (steps.last is CoralPortion) return;
    food = value;
    editing = original;
    if (original != null) meal = original.meal;
    go(const CoralPortion());
  }

  void confirm(double value) {
    if (steps.last is! CoralPortion) return;
    final next = session.save(
      Entry(session.day, meal, food, value),
      replacing: editing,
    );
    if (identical(session, next)) return;
    widget.onChanged(next);
    go(const CoralDiary());
  }

  Future<void> calendar() async {
    if (presenting) return;
    presenting = true;
    final selected = await present<DateTime>(
      context,
      MonthWidget(session.day, CoralSession.today),
      535,
    );
    presenting = false;
    if (mounted && selected != null) {
      widget.onChanged(session.update(date: selected));
    }
  }

  Future<Meal?> pickMeal() async {
    final index = await choose(context, copy('Meal', 'Refeição'), [
      for (final item in CoralSession.meals)
        option(mealName(copy, item), spot: item.icon),
    ]);
    return index == null ? null : CoralSession.meals[index];
  }

  Future<void> add() async {
    if (presenting) return;
    presenting = true;
    final target = await pickMeal();
    presenting = false;
    if (mounted && target != null) search(target);
  }

  Future<bool> actions(Entry entry) async {
    if (presenting) return false;
    presenting = true;
    try {
      final result = await choose(context, foodName(copy, entry.food), [
        option(copy.edit, icon: BaseIconData.edit),
        option(copy.move, icon: BaseIconData.arrowRight),
        option(
          session.saved.contains(entry.food)
              ? copy('Unsave', 'Retirar dos salvos')
              : copy.save,
          icon: BaseIconData.bookmark,
        ),
        option(copy.remove, icon: BaseIconData.trashCanFilled),
      ]);
      if (!mounted) return false;
      if (result == null) return true;
      if (result == 0) portion(entry.food, original: entry);
      if (result == 1) {
        final target = await pickMeal();
        if (target == null) return true;
        if (mounted) widget.onChanged(session.move(entry, target));
      }
      if (result == 2) widget.onChanged(session.bookmark(entry.food));
      if (result == 3) widget.onChanged(session.move(entry, null));
      return false;
    } finally {
      presenting = false;
    }
  }

  Future<void> create(bool reusable) async {
    if (presenting) return;
    presenting = true;
    final result = await present<Food>(
      context,
      CoralManualWidget(reusable: reusable),
      640,
    );
    presenting = false;
    if (!mounted || result == null) return;
    if (reusable) {
      widget.onChanged(session.update(created: [...session.personal, result]));
    }
    portion(result);
  }

  @override
  Widget build(BuildContext context) {
    final current = session;
    return BaseFlowWidget<CoralStage>(
      steps: steps,
      onBack: back,
      builder: (context, stage) => switch (stage) {
        CoralWelcome() => CoralWelcomeWidget(
          start: () => go(const CoralGoal()),
        ),
        CoralGoal() => CoralGoalWidget(
          session: current,
          onChanged: widget.onChanged,
          back: back,
          next: () => go(const CoralPreferences()),
        ),
        CoralPreferences() => CoralPreferencesWidget(
          session: current,
          onChanged: widget.onChanged,
          back: back,
          next: () => go(const CoralDiary()),
        ),
        CoralSearch() => CoralSearchWidget(
          session: current,
          meal: meal,
          initial: filter,
          back: back,
          close: () => go(const CoralDiary()),
          select: portion,
          create: create,
        ),
        CoralPortion() => CoralPortionWidget(
          food: food,
          initial: editing?.amount ?? food.quantity,
          editing: editing != null,
          meal: meal,
          back: back,
          close: () => go(const CoralDiary()),
          confirm: confirm,
          saved: current.saved.contains(food),
          bookmark: () => widget.onChanged(current.bookmark(food)),
        ),
        CoralDiary() || CoralSummary() => CoralDiaryWidget(
          session: current,
          summary: stage is CoralSummary,
          back: back,
          onChanged: widget.onChanged,
          calendar: calendar,
          actions: actions,
          search: search,
          anchors: mealAnchors,
          reveal: revealMeal,
          dock: CoralDockWidget(
            analysis: stage is CoralSummary,
            go: go,
            add: add,
            saved: () => search(const Snacks(), shelf: CoralFilter.saved),
          ),
        ),
      },
    );
  }
}
