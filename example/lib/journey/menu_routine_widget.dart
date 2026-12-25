import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'copy.dart';
import 'journey_widget.dart';
import 'macro_onboarding_widget.dart';
import 'menu_pictogram_widget.dart';
import 'menu_routine.dart';
import 'menu_setup_widget.dart';
import 'nutrition_icon_widget.dart';
import 'profile_widget.dart';

final class MenuRoutineWidget extends StatefulWidget {
  const MenuRoutineWidget({
    super.key,
    required this.page,
    required this.routine,
    required this.draft,
    required this.onPrevious,
    required this.onToggle,
    required this.onDecision,
    required this.onSave,
    required this.onPremium,
    required this.onFinish,
  });

  final int page;
  final MealRoutine routine;
  final ReminderSelection draft;
  final VoidCallback onPrevious, onPremium, onFinish;
  final ValueChanged<int> onToggle;
  final ValueChanged<ReminderDecision> onDecision;
  final ValueChanged<RoutineMeal> onSave;

  @override
  State<MenuRoutineWidget> createState() => _MenuRoutineWidgetState();
}

final class _MenuRoutineWidgetState extends State<MenuRoutineWidget> {
  bool presenting = false;
  final mealFocus = List.generate(6, (_) => FocusNode());
  final planFocus = FocusNode();

  @override
  void dispose() {
    for (final focus in mealFocus) {
      focus.dispose();
    }
    planFocus.dispose();
    super.dispose();
  }

  void restoreFocus(FocusNode focus, ValueNotifier<bool> gesture) {
    void restore() {
      if (gesture.value) return;
      gesture.removeListener(restore);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.page != 12 || presenting) return;
        if (ModalRoute.of(context)?.isCurrent != true ||
            focus.context == null) {
          return;
        }
        focus.requestFocus();
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }

    if (gesture.value) {
      gesture.addListener(restore);
    } else {
      restore();
    }
  }

  Future<void> edit(RoutineMeal meal) async {
    if (presenting) return;
    presenting = true;
    final gesture = Navigator.of(
      context,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      final result = await BaseAdaptiveSheetWidget.show<RoutineMeal>(
        context,
        preferredHeight: 410,
        child: RoutineEditorWidget(meal: meal),
      );
      if (mounted && result != null) widget.onSave(result);
    } finally {
      presenting = false;
      restoreFocus(mealFocus[meal.id], gesture);
    }
  }

  Future<void> openPlan() async {
    if (presenting) return;
    presenting = true;
    final gesture = Navigator.of(
      context,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    RoutineAction? action;
    try {
      action = await BaseAdaptiveSheetWidget.show<RoutineAction>(
        context,
        preferredHeight: 600,
        child: RoutinePreviewWidget(routine: widget.routine),
      );
      if (!mounted || action == null) return;
      switch (action) {
        case ViewBenefits():
          widget.onPremium();
        case FinishRoutine():
          widget.onFinish();
      }
    } finally {
      presenting = false;
      if (action == null) restoreFocus(planFocus, gesture);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final routine = widget.routine;
    final reminders = widget.page == 11;
    final labels = copy.reminderChoices.split(';');
    final hints = copy.routineHints(routine.count, routine.weeks);
    final flags = widget.draft.flags;
    final theme = MenuAppearance.theme(context);
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: EdgeInsets.fromLTRB(20, 44, 20, reminders ? 26 : 38),
        header: SetupProgressWidget(
          page: widget.page,
          onPrevious: widget.onPrevious,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            JourneyTextWidget(copy.myPlan, 14, 20, muted: true),
            const SizedBox(height: 19),
            JourneyTextWidget(
              reminders ? copy.wantReminders : copy.aDayYourWay,
              32,
              36,
              bold: true,
            ),
            const SizedBox(height: 12),
            JourneyTextWidget(
              reminders
                  ? copy.reminderExample
                  : copy.routineSummary(routine.count, routine.weeks),
              16,
              23,
              muted: true,
            ),
            const SizedBox(height: 25),
            if (reminders)
              for (final (index, label) in labels.indexed)
                RoutineRowWidget(
                  title: label,
                  detail: hints[index],
                  active: flags[index],
                  symbol: const [null, CoffeeSymbol(), TargetSymbol()][index],
                  onPressed: () => widget.onToggle(index),
                )
            else
              for (final meal in routine.ordered)
                RoutineMealWidget(
                  key: ValueKey(meal.id),
                  meal: meal,
                  focusNode: mealFocus[meal.id],
                  onEdit: () => edit(meal),
                ),
            if (reminders)
              Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: theme.colors.accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: JourneyTextWidget(
                        copy.remindersLocal,
                        14,
                        20,
                        muted: true,
                      ),
                    ),
                  ],
                ),
              )
            else
              ProfileNoteWidget(
                text: copy.mealEditingHint,
                icon: Icons.description,
              ),
          ],
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            if (!reminders) ...[
              JourneyTextWidget(
                routine.reminders is DeferredReminders
                    ? copy.deferredReminders
                    : copy.noReminders,
                15,
                21,
                center: true,
                muted: true,
              ),
              const SizedBox(height: 14),
            ],
            RoutineActionWidget(
              label: reminders ? copy.next : copy.openMyPlan,
              focusNode: reminders ? null : planFocus,
              onPressed: reminders
                  ? () => widget.onDecision(widget.draft)
                  : openPlan,
            ),
            if (reminders)
              TextButton(
                onPressed: () => widget.onDecision(const DeferredReminders()),
                child: Text(
                  copy.notNow,
                  style: TextStyle(
                    color: theme.colors.contentPrimary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class RoutineActionWidget extends StatelessWidget {
  const RoutineActionWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.focusNode,
  });
  final FocusNode? focusNode;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = MenuAppearance.theme(context).colors;
    return BasePressButtonWidget(
      focusNode: focusNode,
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 56),
        backgroundColor: colors.accent,
        foregroundColor: colors.contentInverse,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: MacroAppearance.type(
          18,
          24,
          colors.contentInverse,
          weight: FontWeight.w800,
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

final class RoutineMealWidget extends StatelessWidget {
  const RoutineMealWidget({
    super.key,
    required this.meal,
    this.onEdit,
    this.focusNode,
  });
  final FocusNode? focusNode;
  final RoutineMeal meal;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final name = copy.mealNames.split(';')[meal.id];
    return RoutineRowWidget(
      title: '${meal.time} · $name',
      detail: meal.food ?? copy.mealExamples.split(';')[meal.id],
      symbol: const [
        CoffeeSymbol(),
        RiceSymbol(),
        BananaSymbol(),
        EggSymbol(),
        FruitSymbol(),
        YogurtSymbol(),
      ][meal.id],
      focusNode: focusNode,
      onPressed: onEdit,
      semanticLabel: onEdit == null ? null : copy.editRoutineMeal(name),
    );
  }
}

final class RoutineRowWidget extends StatelessWidget {
  const RoutineRowWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.symbol,
    required this.onPressed,
    this.semanticLabel,
    this.active,
    this.focusNode,
  });
  final String title, detail;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final MenuSymbol? symbol;
  final bool? active;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: active == null && onPressed != null,
      toggled: active,
      label: semanticLabel ?? title,
      value: semanticLabel == null ? detail : '$title, $detail',
      onTap: onPressed,
      child: InkWell(
        focusNode: focusNode,
        onTap: onPressed,
        focusColor: colors.focus.withValues(alpha: .2),
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.borderOpaque, width: .5),
            ),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 30,
                child: symbol == null
                    ? const NutritionIconWidget(Icons.water_drop, size: 30)
                    : FittedBox(child: MenuPictogramWidget(symbol!)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JourneyTextWidget(title, 16, 21, bold: true),
                    JourneyTextWidget(detail, 14, 20, muted: true),
                  ],
                ),
              ),
              if (active != null)
                ExcludeFocus(
                  child: IgnorePointer(
                    child: CupertinoSwitch(
                      key: MediaQuery.disableAnimationsOf(context)
                          ? ValueKey(active)
                          : null,
                      value: active!,
                      activeTrackColor: colors.accent,
                      thumbColor: colors.contentInverse,
                      onChanged: (_) => onPressed?.call(),
                    ),
                  ),
                )
              else if (onPressed != null)
                BaseIconWidget(
                  BaseIconData.edit,
                  size: 20,
                  color: colors.contentPrimary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class RoutineEditorWidget extends StatefulWidget {
  const RoutineEditorWidget({super.key, required this.meal});
  final RoutineMeal meal;
  @override
  State<RoutineEditorWidget> createState() => _RoutineEditorWidgetState();
}

final class _RoutineEditorWidgetState extends State<RoutineEditorWidget> {
  late String time = widget.meal.time.replaceFirst('h', ':');
  String? food;
  bool closed = false;

  void close(RoutineMeal? result) {
    if (closed) return;
    closed = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final meal = widget.meal;
    final minutes = RoutineMeal.parse(time);
    final initial = meal.food ?? copy.mealExamples.split(';')[meal.id];
    final text = food?.trim() ?? initial;
    final result = minutes == null || text.isEmpty
        ? null
        : ScheduledMeal(meal.id, minutes, text == initial ? meal.food : text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: JourneyTextWidget(
            copy.editRoutineMeal(copy.mealNames.split(';')[meal.id]),
            24,
            30,
            bold: true,
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: widget.meal.time.replaceFirst('h', ':'),
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.next,
          onChanged: (value) => setState(() => time = value),
          decoration: InputDecoration(
            labelText: copy.mealTimeHint,
            errorText: minutes == null ? copy.invalidMealTime : null,
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: initial,
          onChanged: (value) => setState(() => food = value),
          decoration: InputDecoration(
            labelText: copy.entryFood,
            errorText: text.isEmpty ? copy.missingFood : null,
          ),
        ),
        const SizedBox(height: 20),
        RoutineActionWidget(
          label: copy.saveMeal,
          onPressed: result == null ? null : () => close(result),
        ),
        TextButton(
          onPressed: () => close(null),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }
}

sealed class RoutineAction {
  const RoutineAction();
}

final class ViewBenefits extends RoutineAction {
  const ViewBenefits();
}

final class FinishRoutine extends RoutineAction {
  const FinishRoutine();
}

final class RoutinePreviewWidget extends StatefulWidget {
  const RoutinePreviewWidget({super.key, required this.routine});
  final MealRoutine routine;
  @override
  State<RoutinePreviewWidget> createState() => _RoutinePreviewWidgetState();
}

final class _RoutinePreviewWidgetState extends State<RoutinePreviewWidget> {
  bool closed = false;
  void close(RoutineAction action) {
    if (closed) return;
    closed = true;
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final routine = widget.routine;
    final labels = copy.reminderChoices.split(';');
    final selected = [
      for (final (index, enabled) in routine.reminders.selection.flags.indexed)
        if (enabled) labels[index],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(copy.myPlan, 24, 30, bold: true),
        JourneyTextWidget(
          copy.routineSummary(routine.count, routine.weeks),
          16,
          22,
          muted: true,
        ),
        for (final meal in routine.ordered) RoutineMealWidget(meal: meal),
        const SizedBox(height: 16),
        if (routine.reminders is ReminderSelection && selected.isNotEmpty)
          JourneyTextWidget(selected.join(' · '), 15, 21),
        JourneyTextWidget(
          routine.reminders is DeferredReminders
              ? copy.deferredReminders
              : copy.noReminders,
          15,
          21,
          muted: true,
        ),
        const SizedBox(height: 18),
        RoutineActionWidget(
          label: copy.routineBenefits,
          onPressed: () => close(const ViewBenefits()),
        ),
        TextButton(
          onPressed: () => close(const FinishRoutine()),
          child: Text(copy.finishEntry),
        ),
      ],
    );
  }
}
