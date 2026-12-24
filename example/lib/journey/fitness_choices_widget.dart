import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'copy.dart';
import 'fitness_pictogram_widget.dart';
import 'macro_onboarding_widget.dart';

@immutable
sealed class FitnessAppearance {
  const FitnessAppearance();

  static BaseThemeData theme(BuildContext context) {
    final base = BaseThemeWidget.of(context);
    return base.brightness == Brightness.dark
        ? BaseDarkThemeData(
            typography: base.typography,
            colors: const BaseDarkColors(
              backgroundPrimary: Color(0xff0d1716),
              backgroundSecondary: Color(0xff1b2927),
              backgroundTertiary: Color(0xff12372c),
              contentPrimary: Color(0xfffafcfa),
              contentSecondary: Color(0xffb8ccc6),
              contentInverse: Color(0xff08291d),
              borderOpaque: Color(0xff344742),
              borderSelected: Color(0xffa7b9b3),
              accent: Color(0xff6aeab1),
              focus: Color(0xff98bcff),
            ),
          )
        : BaseLightThemeData(
            typography: base.typography,
            colors: const BaseLightColors(
              backgroundSecondary: Color(0xfff2f5f3),
              backgroundTertiary: Color(0xffe3f7ee),
              contentPrimary: Color(0xff101b18),
              contentSecondary: Color(0xff465751),
              borderOpaque: Color(0xffdde6e1),
              borderSelected: Color(0xff61736d),
              accent: Color(0xff006948),
              focus: Color(0xff254bc7),
            ),
          );
  }
}

final class FitnessChoicesWidget extends StatelessWidget {
  const FitnessChoicesWidget({
    super.key,
    required this.page,
    required this.section,
    required this.title,
    required this.description,
    required this.labels,
    required this.symbols,
    required this.selected,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
  }) : assert(page == 3 || page == 4 || page == 6);

  final int page;
  final String section, title, description;
  final List<String> labels;
  final List<IconData> symbols;
  final Set<int> selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = FitnessAppearance.theme(context);
    final colors = theme.colors;
    final priorities = page == 3;
    final full = priorities && selected.length >= 3;
    final progress = '$page ${copy.ofWord} 12';
    final compact = MediaQuery.sizeOf(context).width < 365;
    final enlarged = MediaQuery.textScalerOf(context).scale(16) > 19;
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
            const SizedBox(height: 13),
            Text(
              section,
              style: MacroAppearance.type(
                15,
                20,
                colors.accent,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: MacroAppearance.type(
                        compact ? 28 : 32,
                        compact ? 32 : 36,
                        colors.contentPrimary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (!enlarged)
                  FitnessPictogramWidget(
                    symbol: switch (page) {
                      3 => Icons.flag,
                      4 => Icons.stairs,
                      _ => Icons.calendar_month,
                    },
                    size: compact ? 52 : 72,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  description,
                  style: MacroAppearance.type(16, 24, colors.contentSecondary),
                ),
                if (priorities)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${selected.length} ${copy.ofWord} 3',
                      style: MacroAppearance.type(
                        15,
                        24,
                        colors.accent,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: page == 4 ? 21 : 25),
            for (final (index, label) in labels.indexed) ...[
              if (index > 0) const SizedBox(height: 10),
              FitnessChoiceWidget(
                label: label,
                symbol: symbols[index],
                selected: selected.contains(index),
                tall: page == 6,
                onPressed: full && !selected.contains(index)
                    ? null
                    : () => onSelect(index),
              ),
            ],
            if (full) ...[
              const SizedBox(height: 18),
              Text(
                copy.changePriority,
                textAlign: TextAlign.center,
                style: MacroAppearance.type(14, 20, colors.contentSecondary),
              ),
            ],
          ],
        ),
        footer: MacroActionWidget(copy.next, onPressed: onNext),
      ),
    );
  }
}

final class FitnessChoiceWidget extends StatefulWidget {
  const FitnessChoiceWidget({
    super.key,
    required this.label,
    required this.symbol,
    required this.selected,
    required this.tall,
    required this.onPressed,
  });

  final String label;
  final IconData symbol;
  final bool selected, tall;
  final VoidCallback? onPressed;

  @override
  State<FitnessChoiceWidget> createState() => _FitnessChoiceWidgetState();
}

final class _FitnessChoiceWidgetState extends State<FitnessChoiceWidget> {
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final selected = widget.selected;
    final enabled = widget.onPressed != null;
    final reduced = MediaQuery.disableAnimationsOf(context);
    const radius = BorderRadius.all(Radius.circular(15));
    return Semantics(
      container: true,
      checked: selected,
      enabled: enabled,
      hint: enabled ? null : JourneyCopy.of(context).changePriority,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            if (focused && enabled) ...[
              BoxShadow(color: colors.focus, spreadRadius: 4),
              BoxShadow(color: colors.backgroundPrimary, spreadRadius: 2),
            ],
          ],
        ),
        child: Material(
          color: selected
              ? colors.backgroundTertiary
              : colors.backgroundSecondary,
          animationDuration: reduced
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
            borderRadius: radius,
            onTap: widget.onPressed,
            onFocusChange: (value) => setState(() => focused = value),
            canRequestFocus: enabled,
            focusColor: Colors.transparent,
            highlightColor: colors.accent.withValues(alpha: .12),
            splashFactory: NoSplash.splashFactory,
            child: Container(
              constraints: BoxConstraints(minHeight: widget.tall ? 81 : 69),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 20, 10),
              child: Row(
                children: [
                  FitnessPictogramWidget(symbol: widget.symbol, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: MacroAppearance.type(
                        16,
                        21,
                        enabled
                            ? colors.contentPrimary
                            : colors.contentSecondary,
                        weight: selected ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: selected ? colors.accent : Colors.transparent,
                      border: Border.all(
                        color: selected ? colors.accent : colors.borderSelected,
                        width: 2,
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: 22,
                      child: BaseSelectionMotionWidget(
                        selected: selected,
                        child: OverflowBox(
                          minWidth: 30,
                          maxWidth: 30,
                          minHeight: 30,
                          maxHeight: 30,
                          child: BaseIconWidget(
                            BaseIconData.check,
                            size: 30,
                            color: colors.contentInverse,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
