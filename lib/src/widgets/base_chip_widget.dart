import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseChipWidget extends StatelessWidget {
  const BaseChipWidget({
    super.key,
    required this.label,
    this.selected = false,
    this.icon,
    this.onPressed,
  });
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        animateColor: true,
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        color: selected ? colors.backgroundInverse : colors.backgroundSecondary,
        borderRadius: BaseRoundRadius.border,
        child: InkWell(
          borderRadius: BaseRoundRadius.border,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? colors.contentInverse
                          : colors.contentPrimary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  BaseTextWidget(
                    label,
                    animateTone: true,
                    role: BaseTextRole.labelSmall,
                    tone: selected
                        ? BaseTextTone.inverse
                        : BaseTextTone.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
