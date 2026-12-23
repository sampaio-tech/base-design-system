import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
sealed class BaseComparisonEntry {
  const BaseComparisonEntry({
    required this.label,
    required this.first,
    required this.second,
    this.leading,
    this.semanticLabel,
  });
  final Widget label, first, second;
  final Widget? leading;
  final String? semanticLabel;
}

final class BaseComparisonHeading extends BaseComparisonEntry {
  const BaseComparisonHeading({
    required super.label,
    required super.first,
    required super.second,
    super.semanticLabel,
  });
}

final class BaseComparisonFeature extends BaseComparisonEntry {
  const BaseComparisonFeature({
    required super.label,
    required super.first,
    required super.second,
    super.leading,
    required String super.semanticLabel,
  });
}

final class BaseComparisonWidget extends StatelessWidget {
  const BaseComparisonWidget({
    super.key,
    required this.heading,
    required this.features,
  });
  final BaseComparisonHeading heading;
  final List<BaseComparisonFeature> features;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(15) > 19;
        return Stack(
          children: [
            if (!stacked)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: 84,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BaseComparisonRowWidget(
                  entry: heading,
                  stacked: stacked,
                  divider: features.isNotEmpty,
                ),
                for (final (index, entry) in features.indexed)
                  BaseComparisonRowWidget(
                    entry: entry,
                    stacked: stacked,
                    divider: index < features.length - 1,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

final class BaseComparisonRowWidget extends StatelessWidget {
  const BaseComparisonRowWidget({
    super.key,
    required this.entry,
    required this.divider,
    required this.stacked,
  });
  final BaseComparisonEntry entry;
  final bool divider, stacked;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final label = Row(
      children: [
        if (entry.leading != null) ...[
          entry.leading!,
          const SizedBox(width: BaseSmallSpacing.points),
        ],
        Expanded(child: entry.label),
      ],
    );
    final values = Row(
      children: [
        if (stacked) ...[
          Expanded(child: Center(child: entry.first)),
          Expanded(
            child: ColoredBox(
              color: colors.backgroundSecondary,
              child: Center(child: entry.second),
            ),
          ),
        ] else ...[
          SizedBox(width: 62, child: Center(child: entry.first)),
          SizedBox(width: 84, child: Center(child: entry.second)),
        ],
      ],
    );
    return Semantics(
      container: true,
      header: entry is BaseComparisonHeading,
      label: entry.semanticLabel,
      excludeSemantics: entry.semanticLabel != null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 49),
        decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: colors.borderOpaque))
              : null,
        ),
        child: stacked
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: BaseSmallSpacing.points,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: BaseSmallSpacing.points,
                  children: [label, values],
                ),
              )
            : Row(
                children: [
                  Expanded(child: label),
                  values,
                ],
              ),
      ),
    );
  }
}
