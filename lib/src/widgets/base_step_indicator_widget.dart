import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_progress_widget.dart';
import 'base_text_widget.dart';

final class BaseStepIndicatorWidget extends StatelessWidget {
  const BaseStepIndicatorWidget({
    super.key,
    required this.current,
    required this.total,
    required this.label,
    this.inline = false,
  }) : assert(total > 0),
       assert(current >= 0 && current <= total);

  final int current;
  final int total;
  final String label;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    if (inline) {
      return Row(
        children: [
          Expanded(
            child: Semantics(
              label: label,
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(3)),
                  child: LinearProgressIndicator(
                    value: current / total,
                    minHeight: 5,
                    color: colors.backgroundInverse,
                    backgroundColor: colors.backgroundTertiary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          BaseTextWidget(
            label,
            role: BaseTextRole.paragraphSmall,
            tone: BaseTextTone.secondary,
          ),
        ],
      );
    }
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
