import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import 'training_copy.dart';
import 'gym_plan_controls_widget.dart';

final class WorkoutPictureWidget extends StatelessWidget {
  const WorkoutPictureWidget({
    super.key,
    required this.image,
    required this.height,
    this.title,
    this.detail,
    this.onTap,
    this.thumbnail = false,
    this.radius,
  });
  final ImageProvider<Object>? image;
  final double height;
  final String? title, detail;
  final VoidCallback? onTap;
  final bool thumbnail;
  final double? radius;
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? (thumbnail ? 14 : 20)),
      child: SizedBox(
        height:
            height +
            (thumbnail || title == null
                ? 0
                : ((scale - 1) * 100).clamp(0, 220)),
        width: thumbnail ? 66 : double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: const Color(0xff253249),
              child: Center(
                child: Icon(
                  Icons.fitness_center,
                  color: Colors.white70,
                  size: thumbnail ? 26 : 44,
                ),
              ),
            ),
            if (image case final photo?)
              Image(
                image: photo,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, trace) =>
                    const SizedBox.shrink(),
              ),
            if (title case final heading?) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: height > 200 ? const [.5, 1] : const [.32, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: detail == null ? 20 : 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      style: const TextStyle(
                        fontFamily: 'UberMove-Bold',
                        fontFamilyFallback: ['Inter'],
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -.92,
                        height: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    if (detail case final subtitle?)
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xffbbbbbb)
                              : Colors.white,
                          fontFamily: 'UberMoveText-Regular',
                          fontFamilyFallback: ['Inter'],
                          fontSize: 14,
                          height: 1.6,
                          letterSpacing: -.32,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (onTap != null)
              Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap),
              ),
          ],
        ),
      ),
    );
  }
}

final class WorkoutRowWidget extends StatelessWidget {
  final bool selected;
  const WorkoutRowWidget({
    this.selected = false,
    super.key,
    required this.image,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final ImageProvider<Object>? image;
  final String title, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 69),
      child: Row(
        children: [
          WorkoutPictureWidget(image: image, height: 56, thumbnail: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyTextWidget(title, 16, 21, strong: true, tracking: -.3),
                JourneyTextWidget(detail, 14, 19, muted: true, tracking: -.3),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : BaseMotion.short.duration,
            child: Icon(
              selected ? Icons.check : Icons.chevron_right,
              key: ValueKey(selected),
              size: 20,
            ),
          ),
        ],
      ),
    ),
  );
}

final class TrainingSegmentsWidget extends StatelessWidget {
  const TrainingSegmentsWidget({
    super.key,
    required this.labels,
    required this.index,
    required this.onSelect,
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) => BaseUnitSelectorWidget<int>(
    selected: index,
    onChange: onSelect,
    style: const TextStyle(
      fontFamily: 'UberMoveText-Medium',
      fontFamilyFallback: ['Inter'],
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    options: [
      for (final (value, label) in labels.indexed) (value: value, label: label),
    ],
  );
}

final class TrainingTabsWidget extends StatelessWidget {
  final bool horizontalWeights, plan, balanceLabels;
  final List<String>? titles;
  final List<IconData>? symbols;
  const TrainingTabsWidget({
    this.horizontalWeights = false,
    this.balanceLabels = false,
    this.plan = false,
    this.titles,
    this.symbols,
    super.key,
    required this.index,
    required this.onSelect,
  });
  final int index;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    if (plan) return GymPlanTabsWidget(index: index, onSelect: onSelect);
    final colors = BaseThemeWidget.of(context).colors;
    final labels = titles ?? TrainingCopy.of(context).tabs;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderOpaque)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 10,
          bottom: MediaQuery.paddingOf(
            context,
          ).bottom.clamp(32, double.infinity),
        ),
        child: balanceLabels
            ? LayoutBuilder(
                builder: (context, constraints) => _TrainingRowWidget(
                  tabs: this,
                  labels: labels,
                  widths: _measureLabels(context, labels, constraints.maxWidth),
                ),
              )
            : _TrainingRowWidget(tabs: this, labels: labels),
      ),
    );
  }

  List<double>? _measureLabels(
    BuildContext context,
    List<String> labels,
    double available,
  ) {
    final typography = BaseThemeWidget.of(context).typography;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    final widths = List<double>.filled(labels.length, kMinInteractiveDimension);
    try {
      for (final selected in [false, true]) {
        final style = DefaultTextStyle.of(context).style.merge(
          TextStyle(
            fontFamily: typography.familyFor(
              selected ? BaseTextRole.emphasis : BaseTextRole.paragraphMedium,
            ),
            fontFamilyFallback: const ['Inter'],
            fontWeight: selected || MediaQuery.boldTextOf(context)
                ? FontWeight.bold
                : FontWeight.normal,
            fontSize: 11,
            letterSpacing: -.23,
          ),
        );
        for (final (position, label) in labels.indexed) {
          painter.text = TextSpan(text: label, style: style);
          painter.layout();
          if (painter.width > widths[position]) {
            widths[position] = painter.width.ceilToDouble();
          }
        }
      }
    } finally {
      painter.dispose();
    }
    if (widths.every((width) => width <= available / labels.length)) {
      return null;
    }
    final spare = available - widths.reduce((a, b) => a + b);
    final extra = spare > 0 ? spare / labels.length : 0.0;
    return List.unmodifiable([
      for (final width in widths)
        (width + extra).clamp(0.0, available).toDouble(),
    ]);
  }
}

final class _TrainingRowWidget extends StatelessWidget {
  const _TrainingRowWidget({
    required this.tabs,
    required this.labels,
    this.widths,
  });

  final TrainingTabsWidget tabs;
  final List<String> labels;
  final List<double>? widths;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final symbols = tabs.symbols;
    final index = tabs.index;
    final horizontalWeights = tabs.horizontalWeights;
    final iconSize = symbols == null ? 23.0 : 26.0;
    const calendarSize = 20.0;
    final children = [
      for (final (position, icon)
          in (symbols ??
                  const [
                    Icons.calendar_today,
                    Icons.fitness_center,
                    Icons.search,
                    Icons.bar_chart,
                    Icons.person_outline,
                  ])
              .indexed)
        Semantics(
          selected: index == position,
          button: true,
          child: InkWell(
            onTap: () => tabs.onSelect(position),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BaseSelectionMotionWidget(
                    selected: !horizontalWeights || index == position,
                    alwaysVisible: true,
                    child: Transform.translate(
                      offset: Offset(0, horizontalWeights ? 5 : 0),
                      child: Transform.rotate(
                        angle:
                            (horizontalWeights || symbols != null) &&
                                icon == Icons.fitness_center
                            ? -.785398
                            : 0,
                        child: horizontalWeights && icon == Icons.calendar_today
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: widths == null
                                      ? 0
                                      : (iconSize - calendarSize) / 2,
                                ),
                                child: BaseIconWidget(
                                  BaseIconData.calendar,
                                  size: calendarSize,
                                  color: index == position
                                      ? colors.contentPrimary
                                      : colors.contentSecondary,
                                ),
                              )
                            : Icon(
                                icon,
                                size: iconSize,
                                color: index == position
                                    ? colors.contentPrimary
                                    : colors.contentSecondary,
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: symbols == null ? 8 : 5),
                  JourneyTextWidget(
                    labels[position],
                    11,
                    15,
                    strong: index == position,
                    muted: index != position,
                    center: true,
                    tracking: -.23,
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
    if (widths case final sizes?) {
      return Wrap(
        alignment: WrapAlignment.spaceEvenly,
        children: [
          for (final (position, child) in children.indexed)
            SizedBox(width: sizes[position], child: child),
        ],
      );
    }
    return Row(
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}

final class GymPlanPhotoWidget extends StatelessWidget {
  const GymPlanPhotoWidget({
    super.key,
    required this.image,
    required this.title,
    required this.detail,
    this.onTap,
  });
  final ImageProvider<Object>? image;
  final String title, detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final today = onTap != null;
    final appearance = GymAppearance.of(context);
    return Semantics(
      button: today,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: WorkoutPictureWidget(
                image: image,
                height: 190,
                radius: 16,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: .58),
                      Colors.black.withValues(alpha: .92),
                    ],
                    stops: const [.15, .65, 1],
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: today ? 165 : 190),
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 13),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (today) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: appearance.lime,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: GymLabelWidget(
                        TrainingCopy.of(context).today.toUpperCase(),
                        12,
                        color: appearance.charcoal,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  GymLabelWidget(
                    title,
                    28,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  SizedBox(height: today ? 1 : 7),
                  GymLabelWidget(detail, today ? 14 : 15, color: Colors.white),
                ],
              ),
            ),
            if (today)
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(excludeFromSemantics: true, onTap: onTap),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
