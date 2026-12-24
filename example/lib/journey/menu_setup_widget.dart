import 'dart:ui' as ui;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'copy.dart';
import 'macro_onboarding_widget.dart';
import 'menu_pictogram_widget.dart';

@immutable
sealed class MenuAppearance {
  const MenuAppearance();

  static BaseThemeData theme(BuildContext context) {
    final base = BaseThemeWidget.of(context);
    return base.brightness == Brightness.dark
        ? BaseDarkThemeData(
            typography: base.typography,
            colors: const BaseDarkColors(
              backgroundPrimary: Color(0xff181116),
              backgroundSecondary: Color(0xff2d222a),
              backgroundTertiary: Color(0xff442133),
              contentPrimary: Color(0xfffff8fa),
              contentSecondary: Color(0xffd3c1ca),
              contentInverse: Color(0xff3f0922),
              borderOpaque: Color(0xff483541),
              borderSelected: Color(0xffd3c1ca),
              accent: Color(0xffff95b7),
              focus: Color(0xff98bcff),
            ),
          )
        : BaseLightThemeData(
            typography: base.typography,
            colors: const BaseLightColors(
              backgroundSecondary: Color(0xfff6f3f4),
              backgroundTertiary: Color(0xffffeaf1),
              contentPrimary: Color(0xff26151f),
              contentSecondary: Color(0xff62525c),
              borderOpaque: Color(0xffe7dfe4),
              borderSelected: Color(0xff62525c),
              accent: Color(0xffad174f),
              focus: Color(0xff254bc7),
            ),
          );
  }
}

final class MenuSetupWidget extends StatelessWidget {
  const MenuSetupWidget({
    super.key,
    required this.page,
    required this.section,
    required this.title,
    required this.description,
    required this.labels,
    required this.times,
    required this.onCount,
    required this.onTime,
    required this.selected,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
  }) : assert(page == 1 || page == 8 || page == 9);

  final int page;
  final String section, title, description;
  final List<String> labels;
  final List<String> times;
  final ValueChanged<int> onCount;
  final void Function(int, String) onTime;
  final Set<int> selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = MenuAppearance.theme(context);
    final colors = theme.colors;
    final goal = page == 1;
    final progress = '$page ${copy.ofWord} 12';
    final compact = MediaQuery.sizeOf(context).width < 365;
    final singleColumn = MediaQuery.textScalerOf(context).scale(16) > 21;
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: const EdgeInsets.fromLTRB(20, 46, 20, 38),
        header: Row(
          children: [
            Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.ltr ? -10 : 10,
                0,
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  actionIconTheme: ActionIconThemeData(
                    backButtonIconBuilder: (context) =>
                        const BaseIconWidget(BaseIconData.back, size: 36),
                  ),
                ),
                child: BackButton(onPressed: onPrevious),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: LinearProgressIndicator(
                semanticsLabel: progress,
                value: page / 12,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: colors.accent,
                backgroundColor: colors.borderOpaque,
              ),
            ),
            const SizedBox(width: 14),
            ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 72, maxWidth: 125),
                child: Text(
                  progress,
                  textAlign: TextAlign.end,
                  style: MacroAppearance.type(
                    15,
                    20,
                    colors.contentSecondary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(
              section,
              style: MacroAppearance.type(
                15,
                20,
                colors.accent,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: goal ? 19 : 17),
            Semantics(
              header: true,
              child: Text(
                switch (page) {
                  8 => copy.menuFoodsTitle,
                  9 => copy.menuScheduleTitle,
                  _ => title,
                },
                style: MacroAppearance.type(
                  compact ? 27 : 32,
                  compact ? 32 : 36,
                  colors.contentPrimary,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(height: goal ? 19 : 16),
            Text(
              description,
              style: MacroAppearance.type(16, 23, colors.contentSecondary),
            ),
            SizedBox(height: goal ? 24 : 23),
            if (goal) ...[
              for (final (index, label) in labels.indexed) ...[
                if (index != 0) const SizedBox(height: 12),
                MenuChoiceWidget(
                  label: label,
                  symbol: const [
                    FlameSymbol(),
                    TargetSymbol(),
                    LightningSymbol(),
                  ][index],
                  selected: selected.contains(index),
                  multiple: false,
                  onPressed: () => onSelect(index),
                ),
              ],
              const SizedBox(height: 42),
              Row(
                children: [
                  const SizedBox(width: 4),
                  BaseIconWidget(
                    BaseIconData.circleCheckFilled,
                    size: 35,
                    color: colors.accent,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      copy.goalEditingHint,
                      style: MacroAppearance.type(
                        16,
                        23,
                        colors.contentSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (page == 8)
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (index, label) in labels.indexed)
                        SizedBox(
                          width: singleColumn || width < 272
                              ? width
                              : (width - 12) / 2,
                          child: MenuChoiceWidget(
                            label: label,
                            symbol: const [
                              EggSymbol(),
                              ChickenSymbol(),
                              RiceSymbol(),
                              FruitSymbol(),
                              BreadSymbol(),
                              YogurtSymbol(),
                            ][index],
                            selected: selected.contains(index),
                            multiple: true,
                            onPressed: () => onSelect(index),
                          ),
                        ),
                    ],
                  );
                },
              )
            else
              MenuScheduleWidget(
                names: labels,
                times: times,
                onCount: onCount,
                onTime: onTime,
              ),
          ],
        ),
        footer: MacroActionWidget(copy.next, onPressed: onNext),
      ),
    );
  }
}

final class MenuChoiceWidget extends StatefulWidget {
  const MenuChoiceWidget({
    super.key,
    required this.label,
    required this.symbol,
    required this.selected,
    required this.multiple,
    required this.onPressed,
  });

  final String label;
  final MenuSymbol symbol;
  final bool selected, multiple;
  final VoidCallback onPressed;

  @override
  State<MenuChoiceWidget> createState() => _MenuChoiceWidgetState();
}

final class _MenuChoiceWidgetState extends State<MenuChoiceWidget> {
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final selected = widget.selected;
    final multiple = widget.multiple;
    const radius = BorderRadius.all(Radius.circular(17));
    final label = Text(
      widget.label,
      style: MacroAppearance.type(
        18,
        24,
        colors.contentPrimary,
        weight: selected && !multiple ? FontWeight.w800 : FontWeight.w700,
      ),
    );
    final mark = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(multiple ? 7 : 12),
        color: selected ? colors.accent : Colors.transparent,
        border: Border.all(
          width: 2,
          color: selected ? colors.accent : colors.borderSelected,
        ),
      ),
      child: SizedBox.square(
        dimension: 24,
        child: BaseSelectionMotionWidget(
          selected: selected,
          child: multiple
              ? BaseIconWidget(
                  BaseIconData.check,
                  size: 24,
                  color: colors.contentInverse,
                )
              : Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.contentInverse,
                    ),
                    child: const SizedBox.square(dimension: 10),
                  ),
                ),
        ),
      ),
    );
    final symbol = MenuPictogramWidget(widget.symbol);
    return Semantics(
      container: true,
      checked: selected,
      selected: multiple ? null : selected,
      inMutuallyExclusiveGroup: !multiple,
      enabled: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            if (focused) ...[
              BoxShadow(color: colors.focus, spreadRadius: 4),
              BoxShadow(color: colors.backgroundPrimary, spreadRadius: 2),
            ],
          ],
        ),
        child: Material(
          color: selected
              ? colors.backgroundTertiary
              : colors.backgroundSecondary,
          animationDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              width: 2,
              color: selected ? colors.accent : Colors.transparent,
            ),
          ),
          child: InkWell(
            onTap: widget.onPressed,
            onFocusChange: (value) => setState(() => focused = value),
            borderRadius: radius,
            focusColor: Colors.transparent,
            highlightColor: colors.accent.withValues(alpha: .12),
            splashFactory: NoSplash.splashFactory,
            child: Container(
              constraints: BoxConstraints(minHeight: multiple ? 123 : 80),
              padding: multiple
                  ? const EdgeInsetsDirectional.fromSTEB(18, 15, 15, 16)
                  : const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
              child: multiple
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: symbol,
                            ),
                            mark,
                          ],
                        ),
                        const SizedBox(height: 19),
                        label,
                      ],
                    )
                  : Row(
                      children: [
                        symbol,
                        const SizedBox(width: 15),
                        Expanded(child: label),
                        const SizedBox(width: 8),
                        mark,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

final class MenuScheduleWidget extends StatelessWidget {
  const MenuScheduleWidget({
    super.key,
    required this.names,
    required this.times,
    required this.onCount,
    required this.onTime,
  });

  final List<String> names, times;
  final ValueChanged<int> onCount;
  final void Function(int, String) onTime;

  Future<void> edit(BuildContext context, int index) async {
    final result = await BaseAdaptiveSheetWidget.show<String>(
      context,
      preferredHeight: 320,
      child: BaseThemeWidget(
        data: BaseThemeWidget.of(context),
        child: MealTimeEditorWidget(name: names[index], initial: times[index]),
      ),
    );
    if (context.mounted && result != null) onTime(index, result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              for (var count = 3; count <= 6; count++)
                Expanded(
                  child: Semantics(
                    selected: count == names.length,
                    inMutuallyExclusiveGroup: true,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        animationDuration:
                            MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : BaseMotion.short.duration,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        backgroundColor: count == names.length
                            ? colors.accent
                            : colors.backgroundSecondary,
                        foregroundColor: count == names.length
                            ? colors.contentInverse
                            : colors.contentPrimary,
                        textStyle: MacroAppearance.type(
                          18,
                          24,
                          colors.contentPrimary,
                          weight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () => onCount(count),
                      child: Text('$count'),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final (index, name) in names.indexed) ...[
          if (index > 0)
            Divider(height: 1, indent: 67, color: colors.borderOpaque),
          MealTimeRowWidget(
            name: name,
            time: times[index],
            symbol: const [
              CoffeeSymbol(),
              RiceSymbol(),
              BananaSymbol(),
              EggSymbol(),
              FruitSymbol(),
              YogurtSymbol(),
            ][index],
            onPressed: () => edit(context, index),
          ),
        ],
      ],
    );
  }
}

final class MealTimeRowWidget extends StatelessWidget {
  const MealTimeRowWidget({
    super.key,
    required this.name,
    required this.time,
    required this.symbol,
    required this.onPressed,
  });

  final String name, time;
  final MenuSymbol symbol;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      label: JourneyCopy.of(context).editMealTime(name),
      value: time,
      button: true,
      container: true,
      child: InkWell(
        onTap: onPressed,
        focusColor: colors.focus.withValues(alpha: .22),
        borderRadius: BorderRadius.circular(12),
        child: ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: 87),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                MenuPictogramWidget(symbol),
                const SizedBox(width: 19),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        name,
                        style: MacroAppearance.type(
                          17,
                          23,
                          colors.contentPrimary,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        time,
                        style:
                            MacroAppearance.type(
                              16,
                              22,
                              colors.contentSecondary,
                              weight: FontWeight.w700,
                            ).copyWith(
                              fontFeatures: const [
                                ui.FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 22),
                CircleAvatar(
                  radius: 19,
                  backgroundColor: colors.backgroundTertiary,
                  child: BaseIconWidget(
                    BaseIconData.edit,
                    size: 21,
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class MealTimeEditorWidget extends StatefulWidget {
  const MealTimeEditorWidget({
    super.key,
    required this.name,
    required this.initial,
  });
  final String name, initial;

  @override
  State<MealTimeEditorWidget> createState() => _MealTimeEditorWidgetState();
}

final class _MealTimeEditorWidgetState extends State<MealTimeEditorWidget> {
  late final String initial = widget.initial.replaceFirst('h', ':');
  late String input = initial;
  bool submitted = false;

  String? get time {
    final match = RegExp(
      r'^([01]?\d|2[0-3])[hH:]?([0-5]\d)$',
    ).firstMatch(input.trim());
    if (match == null) return null;
    return '${match[1]!.padLeft(2, '0')}h${match[2]}';
  }

  void save() {
    final result = time;
    if (submitted || result == null) return;
    submitted = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final local = MaterialLocalizations.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.name,
            style: MacroAppearance.type(
              24,
              30,
              colors.contentPrimary,
              weight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          autofocus: true,
          initialValue: initial,
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => save(),
          onChanged: (text) => setState(() => input = text),
          decoration: InputDecoration(
            labelText: copy.mealTimeHint,
            errorText: time == null ? copy.invalidMealTime : null,
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: 18),
        BasePressButtonWidget(
          onPressed: time == null ? null : save,
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 52),
            backgroundColor: colors.accent,
            foregroundColor: colors.contentInverse,
            textStyle: MacroAppearance.type(
              18,
              24,
              colors.contentInverse,
              weight: FontWeight.w800,
            ),
          ),
          child: Text(local.okButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(local.cancelButtonLabel),
        ),
      ],
    );
  }
}
