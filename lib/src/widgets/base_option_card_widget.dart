import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_card_widget.dart';
import 'base_icon_widget.dart';
import 'base_text_widget.dart';

@immutable
sealed class BaseOptionCardStyle {
  const BaseOptionCardStyle();
}

final class BaseOutlinedOptionCardStyle extends BaseOptionCardStyle {
  const BaseOutlinedOptionCardStyle();
}

final class BaseSoftRadioOptionCardStyle extends BaseOptionCardStyle {
  const BaseSoftRadioOptionCardStyle();
}

final class BaseOptionCardWidget extends StatelessWidget {
  const BaseOptionCardWidget({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.subtitle,
    this.leading,
    this.showSelectionIndicator = true,
    this.style = const BaseOutlinedOptionCardStyle(),
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool showSelectionIndicator;
  final BaseOptionCardStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final softRadio = style is BaseSoftRadioOptionCardStyle;
    return BaseCardWidget(
      style: softRadio && !selected
          ? const BaseSoftCardStyle()
          : const BaseOutlinedCardStyle(),
      isSelected: selected,
      onPressed: onPressed,
      padding: EdgeInsets.all(softRadio ? 16 : 12),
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
                    role: softRadio
                        ? BaseTextRole.paragraphMedium
                        : BaseTextRole.labelMedium,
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
                child: softRadio
                    ? Container(
                        width: 21,
                        height: 21,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? colors.contentPrimary
                                : colors.contentSecondary,
                            width: selected ? 6 : 2,
                          ),
                        ),
                      )
                    : BaseIconWidget(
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
