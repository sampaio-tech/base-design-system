import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseBadgeWidget extends StatelessWidget {
  const BaseBadgeWidget({
    super.key,
    required this.label,
    this.tone = BaseTextTone.primary,
    this.icon,
  });
  final String label;
  final BaseTextTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BaseRoundRadius.border,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: colors.contentSecondary),
              const SizedBox(width: 4),
            ],
            BaseTextWidget(label, role: BaseTextRole.labelSmall, tone: tone),
          ],
        ),
      ),
    );
  }
}
