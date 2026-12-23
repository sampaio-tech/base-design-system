import 'package:flutter/material.dart';
import '../theme/exports.dart';

@immutable
final class BaseProgressSegment {
  const BaseProgressSegment({required this.value, required this.color});
  final double value;
  final Color color;
}

final class BaseProgressWidget extends StatelessWidget {
  const BaseProgressWidget({
    super.key,
    required this.segments,
    required this.semanticLabel,
    this.height = 8,
  });

  final List<BaseProgressSegment> segments;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final valid = segments
        .where((segment) => segment.value.isFinite && segment.value > 0)
        .toList(growable: false);
    final total = valid.fold<double>(0, (sum, segment) => sum + segment.value);
    return Semantics(
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BaseRoundRadius.border,
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (total <= 0 || constraints.maxWidth <= 0) {
                return ColoredBox(color: colors.backgroundTertiary);
              }
              final gap = constraints.maxWidth >= 40 ? 3.0 : 0.0;
              final available =
                  (constraints.maxWidth - (valid.length - 1) * gap).clamp(
                    0.0,
                    constraints.maxWidth,
                  );
              return Row(
                children: [
                  for (var index = 0; index < valid.length; index++) ...[
                    if (index > 0) SizedBox(width: gap),
                    SizedBox(
                      width: available * valid[index].value / total,
                      height: height,
                      child: ColoredBox(color: valid[index].color),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
