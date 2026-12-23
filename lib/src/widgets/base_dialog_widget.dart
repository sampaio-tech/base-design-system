import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseDialogWidget extends StatelessWidget {
  const BaseDialogWidget({
    super.key,
    required this.title,
    required this.description,
    required this.actions,
    this.content,
  });

  final String title;
  final String description;
  final List<Widget> actions;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Dialog(
      backgroundColor: colors.backgroundPrimary,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BaseExtraLargeRadius.border),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: BaseTextWidget(title, role: BaseTextRole.headingMedium),
              ),
              const SizedBox(height: 12),
              BaseTextWidget(description, tone: BaseTextTone.secondary),
              if (content != null) ...[const SizedBox(height: 16), content!],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 24),
                for (var index = 0; index < actions.length; index++) ...[
                  if (index != 0) const SizedBox(height: 8),
                  actions[index],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
