import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseStepActionsWidget extends StatelessWidget {
  const BaseStepActionsWidget({
    super.key,
    required this.primary,
    required this.onPressed,
    this.secondary,
    this.onSecondary,
    this.style,
    this.secondaryStyle,
  });
  final String primary;
  final String? secondary;
  final VoidCallback? onPressed, onSecondary;
  final TextStyle? style, secondaryStyle;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          FilledButton(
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
      ),
    );
  }
}
