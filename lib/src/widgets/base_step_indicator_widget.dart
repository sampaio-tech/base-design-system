import 'package:flutter/widgets.dart';

import '../theme/exports.dart';
import 'base_progress_widget.dart';
import 'base_text_widget.dart';

final class BaseStepIndicatorWidget extends StatelessWidget {
  const BaseStepIndicatorWidget({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  }) : assert(total > 0),
       assert(current >= 0 && current <= total);

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseTextWidget(
          label,
          role: BaseTextRole.labelSmall,
          tone: BaseTextTone.secondary,
        ),
        const SizedBox(height: 8),
        BaseProgressWidget(
          semanticLabel: label,
          height: 4,
          segments: [
            BaseProgressSegment(
              value: current.toDouble(),
              color: colors.backgroundInverse,
            ),
            BaseProgressSegment(
              value: (total - current).toDouble(),
              color: colors.backgroundTertiary,
            ),
          ],
        ),
      ],
    );
  }
}
