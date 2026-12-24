import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseStepHeaderWidget extends StatelessWidget {
  const BaseStepHeaderWidget({
    super.key,
    required this.page,
    required this.count,
    required this.label,
    this.labelSpacing,
    required this.onPrevious,
  }) : assert(page >= 0 && page <= count && count > 0);
  final int page, count;
  final String label;
  final double? labelSpacing;
  final VoidCallback onPrevious;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Transform.translate(
      offset: const Offset(0, 4),
      child: Row(
        children: [
          Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.ltr ? -14 : 14,
              0,
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                actionIconTheme: ActionIconThemeData(
                  backButtonIconBuilder: (context) =>
                      const Icon(Icons.arrow_back),
                ),
              ),
              child: BackButton(
                color: colors.contentPrimary,
                onPressed: onPrevious,
              ),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.ltr ? -5 : 5,
                0,
              ),
              child: LinearProgressIndicator(
                value: page / count,
                minHeight: 5,
                borderRadius: BorderRadius.circular(4),
                color: colors.contentPrimary,
                backgroundColor: colors.backgroundTertiary,
                semanticsLabel: label,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .35,
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                style: BaseThemeWidget.of(context).typography
                    .style(BaseTextRole.labelSmall)
                    .copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: labelSpacing,
                      color: colors.contentSecondary,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
