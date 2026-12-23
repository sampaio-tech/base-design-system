import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
sealed class BaseTimelineEntry {
  const BaseTimelineEntry({
    required this.marker,
    required this.title,
    required this.description,
    this.markerColor,
  });
  final Widget marker, title, description;
  final Color? markerColor;
}

final class BaseTimelineStep extends BaseTimelineEntry {
  const BaseTimelineStep({
    required super.marker,
    required super.title,
    required super.description,
    super.markerColor,
  });
}

final class BaseTimelineWidget extends StatelessWidget {
  const BaseTimelineWidget({
    super.key,
    required this.steps,
    this.introduction,
    this.summary,
  });
  final List<BaseTimelineEntry> steps;
  final Widget? introduction, summary;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (introduction != null) ...[introduction!, const SizedBox(height: 25)],
      for (final (index, step) in steps.indexed)
        BaseTimelineStepWidget(
          step: step,
          connectedAbove: index > 0,
          connect: index < steps.length - 1,
        ),
      ?summary,
    ],
  );
}

final class BaseTimelineStepWidget extends StatelessWidget {
  const BaseTimelineStepWidget({
    super.key,
    required this.step,
    required this.connect,
    required this.connectedAbove,
  });
  final BaseTimelineEntry step;
  final bool connect, connectedAbove;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return MergeSemantics(
      child: Stack(
        children: [
          if (connectedAbove)
            PositionedDirectional(
              start: 21,
              top: 0,
              height: 22,
              width: 3,
              child: ColoredBox(color: colors.borderOpaque),
            ),
          if (connect)
            PositionedDirectional(
              start: 21,
              top: 22,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: colors.borderOpaque),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    backgroundColor:
                        step.markerColor ?? colors.backgroundSecondary,
                    radius: 22.5,
                    child: step.marker,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      step.title,
                      const SizedBox(height: BaseExtraSmallSpacing.points),
                      step.description,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
