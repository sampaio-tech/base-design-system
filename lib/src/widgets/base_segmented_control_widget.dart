import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

@immutable
final class BaseSegment<Value> {
  const BaseSegment({required this.value, required this.label});
  final Value value;
  final String label;
}

final class BaseSegmentedControlWidget<Value> extends StatelessWidget {
  const BaseSegmentedControlWidget({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<BaseSegment<Value>> segments;
  final Value value;
  final ValueChanged<Value>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BaseLargeRadius.border,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final segment in segments)
              Expanded(
                child: Semantics(
                  selected: value == segment.value,
                  button: true,
                  child: Material(
                    animateColor: true,
                    animationDuration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : BaseMotion.short.duration,
                    borderRadius: BaseLargeRadius.border,
                    color: value == segment.value
                        ? colors.backgroundInverse
                        : Colors.transparent,
                    child: InkWell(
                      borderRadius: BaseLargeRadius.border,
                      onTap: onChanged == null
                          ? null
                          : () => onChanged!(segment.value),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          child: Center(
                            child: BaseTextWidget(
                              segment.label,
                              animateTone: true,
                              role: BaseTextRole.labelSmall,
                              tone: value == segment.value
                                  ? BaseTextTone.inverse
                                  : BaseTextTone.primary,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
