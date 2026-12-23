import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseSliderWidget extends StatelessWidget {
  const BaseSliderWidget({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.valueLabel,
    this.semanticFormatter,
    this.onChangeEnd,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? valueLabel;
  final SemanticFormatterCallback? semanticFormatter;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: BaseTextWidget(label, role: BaseTextRole.labelMedium),
            ),
            if (valueLabel != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: BaseTextWidget(
                    valueLabel!,
                    role: BaseTextRole.labelMedium,
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            ],
          ],
        ),
        Semantics(
          label: label,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: colors.backgroundInverse,
              inactiveTrackColor: colors.backgroundTertiary,
              thumbColor: colors.backgroundInverse,
              overlayColor: colors.overlay,
              disabledActiveTrackColor: colors.contentDisabled,
              disabledInactiveTrackColor: colors.backgroundDisabled,
              disabledThumbColor: colors.contentDisabled,
              valueIndicatorColor: colors.backgroundInverse,
              valueIndicatorTextStyle: theme.typography
                  .style(BaseTextRole.labelSmall)
                  .copyWith(color: colors.contentInverse),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 10,
                disabledThumbRadius: 10,
              ),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: valueLabel,
              semanticFormatterCallback: semanticFormatter,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
      ],
    );
  }
}
