import 'package:flutter/material.dart';
import '../theme/exports.dart';

final class BaseRingProgressWidget extends StatelessWidget {
  const BaseRingProgressWidget({
    super.key,
    required this.value,
    required this.semanticLabel,
    this.child,
    this.color,
    this.size = 112,
    this.strokeWidth = 8,
  });
  final double value;
  final String semanticLabel;
  final Widget? child;
  final Color? color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final normalized = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return Semantics(
      label: semanticLabel,
      value: '${(normalized * 100).round()}%',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: normalized,
              strokeWidth: strokeWidth,
              color: color ?? colors.accent,
              backgroundColor: colors.backgroundTertiary,
              strokeCap: StrokeCap.round,
            ),
            if (child != null)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(strokeWidth + 4),
                  child: child!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
