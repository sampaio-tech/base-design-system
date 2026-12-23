import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_icon_widget.dart';
import 'base_button_widget.dart';
import 'base_text_widget.dart';

final class BaseStepperWidget extends StatelessWidget {
  const BaseStepperWidget({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.step = 1,
    this.unit = '',
  }) : assert(step > 0),
       assert(min <= max),
       assert(value >= min && value <= max);

  final int value;
  final int min;
  final int max;
  final int step;
  final String unit;
  final String decreaseLabel;
  final String increaseLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BaseButtonWidget.assetIcon(
        icon: BaseIconData.minus,
        semanticLabel: decreaseLabel,
        onPressed: value > min
            ? () => onChanged((value - step).clamp(min, max))
            : null,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: BaseTextWidget('$value$unit', role: BaseTextRole.headingSmall),
      ),
      BaseButtonWidget.assetIcon(
        icon: BaseIconData.plus,
        semanticLabel: increaseLabel,
        onPressed: value < max
            ? () => onChanged((value + step).clamp(min, max))
            : null,
      ),
    ],
  );
}
