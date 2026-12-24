import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'gym_media_widget.dart';
import 'training_copy.dart';

@immutable
sealed class GymAppearance {
  const GymAppearance();
  static GymAppearance of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const NightGymAppearance()
      : const DayGymAppearance();

  Color get lime => const Color(0xffc0fa39);
  Color get charcoal => const Color(0xff121a0e);
  Color get accent;
  Color get tint;
  Color get muted;
  Color get surface;
  List<Color> get levels;
}

final class DayGymAppearance extends GymAppearance {
  const DayGymAppearance();
  @override
  Color get accent => const Color(0xff27530a);
  @override
  Color get tint => const Color(0xffeff9dd);
  @override
  Color get muted => const Color(0xff50585b);
  @override
  Color get surface => const Color(0xfff0f2f2);
  @override
  List<Color> get levels => const [
    Color(0xffad2730),
    Color(0xff994300),
    Color(0xff08704d),
  ];
}

final class NightGymAppearance extends GymAppearance {
  const NightGymAppearance();
  @override
  Color get accent => lime;
  @override
  Color get tint => const Color(0xff202c15);
  @override
  Color get muted => const Color(0xffb9bfbd);
  @override
  Color get surface => const Color(0xff222526);
  @override
  List<Color> get levels => const [
    Color(0xfffe8388),
    Color(0xffffac64),
    Color(0xff6fe1aa),
  ];
}

final class GymLabelWidget extends StatelessWidget {
  const GymLabelWidget(
    this.label,
    this.size, {
    super.key,
    this.color,
    this.weight = FontWeight.w700,
    this.align = TextAlign.start,
  });
  final String label;
  final double size;
  final Color? color;
  final FontWeight weight;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Text(
    label,
    textAlign: align,
    style: TextStyle(
      fontFamily: weight == FontWeight.w800 ? 'RecipeAction' : 'Inter',
      fontWeight: weight,
      fontSize: size,
      height: 1.25,
      color: color ?? BaseThemeWidget.of(context).colors.contentPrimary,
    ),
  );
}

final class GymStartWidget extends StatelessWidget {
  const GymStartWidget({super.key, required this.label, required this.onStart});
  final String label;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final appearance = GymAppearance.of(context);
    return BasePressButtonWidget(
      style: FilledButton.styleFrom(
        backgroundColor: appearance.lime,
        foregroundColor: appearance.charcoal,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
      ),
      onPressed: onStart,
      child: Row(
        children: [
          const SizedBox(width: 28),
          Expanded(
            child: GymLabelWidget(
              label,
              18,
              color: appearance.charcoal,
              weight: FontWeight.w800,
              align: TextAlign.center,
            ),
          ),
          Transform.scale(
            scaleX: 1.8,
            child: BaseIconWidget(
              BaseIconData.triangleRight,
              size: 28,
              color: appearance.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

final class GymPlanHeaderWidget extends StatelessWidget {
  const GymPlanHeaderWidget({
    super.key,
    required this.title,
    required this.action,
    required this.onPressed,
    this.onBack,
  });
  final String title, action;
  final VoidCallback onPressed;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => BaseActionBarWidget(
    children: [
      if (onBack != null)
        IconButton(
          onPressed: onBack,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BaseIconWidget(BaseIconData.back, size: 38),
          ),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
        ),
      Expanded(
        child: GymLabelWidget(
          title,
          onBack == null ? 28 : 20,
          weight: FontWeight.w800,
          align: onBack == null ? TextAlign.start : TextAlign.center,
        ),
      ),
      IconButton(
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        tooltip: action,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: CircleAvatar(
          radius: 22,
          backgroundColor: GymAppearance.of(context).surface,
          foregroundColor: BaseThemeWidget.of(context).colors.contentPrimary,
          child: onBack == null
              ? const GymAdjustmentsWidget()
              : const BaseIconWidget(BaseIconData.edit, size: 22),
        ),
      ),
    ],
  );
}

final class GymPlanTabsWidget extends StatelessWidget {
  const GymPlanTabsWidget({
    super.key,
    required this.index,
    required this.onSelect,
  });
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final appearance = GymAppearance.of(context);
    final labels = TrainingCopy.of(context).tabs;
    final colors = BaseThemeWidget.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderOpaque)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(top: 7, bottom: 32),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (position, icon) in const [
              BaseIconData.calendar,
              BaseIconData.fitness,
              BaseIconData.search,
              BaseIconData.chart,
              BaseIconData.person,
            ].indexed)
              Expanded(
                child: Semantics(
                  selected: position == index,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelect(position),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : BaseMotion.short.duration,
                          width: 42,
                          height: 31,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: position == index
                                ? appearance.lime
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: BaseIconWidget(
                            icon,
                            size: icon == BaseIconData.search ? 30 : 22,
                            color: position == index
                                ? appearance.charcoal
                                : appearance.muted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        GymLabelWidget(
                          labels[position],
                          11,
                          align: TextAlign.center,
                          weight: index == position
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: position == index
                              ? colors.contentPrimary
                              : appearance.muted,
                        ),
                        const SizedBox(height: 5),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class GymPlanRowWidget extends StatelessWidget {
  const GymPlanRowWidget({
    super.key,
    required this.leading,
    required this.title,
    required this.onTap,
    this.detail,
    this.value,
    this.height = 62,
    this.schedule = false,
  });
  final Widget leading;
  final String title;
  final String? detail, value;
  final VoidCallback onTap;
  final double height;
  final bool schedule;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.textScalerOf(context).scale(16) > 20 ||
        MediaQuery.sizeOf(context).width < 360;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GymLabelWidget(title, schedule ? 15 : 16),
                      if (detail case final subtitle?)
                        GymLabelWidget(
                          subtitle,
                          schedule ? 13 : 14,
                          weight: FontWeight.w400,
                          color: GymAppearance.of(context).muted,
                        ),
                      if (compact && value != null) GymLabelWidget(value!, 14),
                    ],
                  ),
                ),
              ),
              if (!compact && value != null)
                GymLabelWidget(
                  value!,
                  schedule ? 14 : 16,
                  weight: FontWeight.w800,
                ),
              const SizedBox(width: 8),
              const BaseIconWidget(BaseIconData.following, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

final class GymFatigueLinkWidget extends StatelessWidget {
  const GymFatigueLinkWidget({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final appearance = GymAppearance.of(context);
    return BasePressButtonWidget(
      style: FilledButton.styleFrom(
        backgroundColor: appearance.tint,
        foregroundColor: appearance.accent,
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        minimumSize: const Size.fromHeight(62),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          BaseIconWidget(BaseIconData.chart, color: appearance.accent),
          const SizedBox(width: 12),
          Expanded(
            child: GymLabelWidget(
              TrainingCopy.of(context).fatigue,
              16,
              weight: FontWeight.w800,
              color: appearance.accent,
            ),
          ),
          BaseIconWidget(BaseIconData.next, size: 34, color: appearance.accent),
        ],
      ),
    );
  }
}
