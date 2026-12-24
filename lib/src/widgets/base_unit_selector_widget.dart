import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseUnitSelectorWidget<T extends Object> extends StatelessWidget {
  const BaseUnitSelectorWidget({
    super.key,
    required this.options,
    this.style,
    required this.selected,
    required this.onChange,
  });
  final List<({T value, String label})> options;
  final TextStyle? style;
  final T selected;
  final ValueChanged<T> onChange;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          for (final (:value, :label) in options)
            Expanded(
              child: Semantics(
                selected: value == selected,
                inMutuallyExclusiveGroup: true,
                child: TextButton(
                  style: TextButton.styleFrom(
                    animationDuration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : BaseMotion.short.duration,
                    backgroundColor: value == selected
                        ? colors.contentPrimary
                        : colors.backgroundSecondary,
                    foregroundColor: value == selected
                        ? colors.contentInverse
                        : colors.contentPrimary,
                  ),
                  onPressed: () => onChange(value),
                  child: Text(label, style: style),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
