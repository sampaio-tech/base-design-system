import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseSkeletonWidget extends StatelessWidget {
  const BaseSkeletonWidget({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = BaseLargeRadius.border,
  }) : assert(width >= 0),
       assert(height >= 0);

  final double width;
  final double height;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundTertiary,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}
