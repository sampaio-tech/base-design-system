import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_press_button_widget.dart';

final class BaseStepActionsWidget extends StatelessWidget {
  const BaseStepActionsWidget({
    super.key,
    required this.primary,
    required this.onPressed,
    this.fixed = false,
    this.secondary,
    this.onSecondary,
    this.style,
    this.secondaryStyle,
  });
  final bool fixed;
  final String primary;
  final String? secondary;
  final VoidCallback? onPressed, onSecondary;
  final TextStyle? style, secondaryStyle;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        BasePressButtonWidget(
          style: FilledButton.styleFrom(
            backgroundColor: colors.contentPrimary,
            foregroundColor: colors.contentInverse,
            minimumSize: const Size(0, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle:
                style ??
                BaseThemeWidget.of(context).typography
                    .style(BaseTextRole.labelLarge)
                    .copyWith(fontSize: 18),
          ),
          onPressed: onPressed,
          child: Text(primary),
        ),
        if (secondary != null)
          TextButton(
            onPressed: onSecondary,
            child: Text(
              secondary!,
              style:
                  secondaryStyle ??
                  TextStyle(
                    fontSize: 15,
                    decoration: TextDecoration.underline,
                    color: colors.contentPrimary,
                  ),
            ),
          ),
      ],
    );
    return fixed
        ? actions
        : SliverFillRemaining(hasScrollBody: false, child: actions);
  }
}
