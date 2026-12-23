import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseEmptyStateWidget extends StatelessWidget {
  const BaseEmptyStateWidget({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.action,
  });

  final String title;
  final String description;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 48, color: colors.contentSecondary),
            const SizedBox(height: 16),
          ],
          BaseTextWidget(
            title,
            role: BaseTextRole.headingMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          BaseTextWidget(
            description,
            tone: BaseTextTone.secondary,
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
