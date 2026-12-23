import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_card_widget.dart';
import 'base_icon_widget.dart';
import 'base_text_widget.dart';

final class BaseOptionCardWidget extends StatelessWidget {
  const BaseOptionCardWidget({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.subtitle,
    this.leading,
    this.showSelectionIndicator = true,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool showSelectionIndicator;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return BaseCardWidget(
      style: const BaseOutlinedCardStyle(),
      isSelected: selected,
      onPressed: onPressed,
      padding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  BaseTextWidget(
                    label,
                    role: BaseTextRole.labelMedium,
                    tone: onPressed == null
                        ? BaseTextTone.disabled
                        : BaseTextTone.primary,
                  ),
                  if (subtitle != null)
                    BaseTextWidget(
                      subtitle!,
                      role: BaseTextRole.paragraphSmall,
                      tone: BaseTextTone.secondary,
                    ),
                ],
              ),
            ),
            if (showSelectionIndicator) ...[
              const SizedBox(width: 12),
              Semantics(
                selected: selected,
                child: BaseIconWidget(
                  selected
                      ? BaseIconData.circleCheckFilled
                      : BaseIconData.circle,
                  size: 24,
                  color: onPressed == null
                      ? colors.contentDisabled
                      : colors.contentPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
