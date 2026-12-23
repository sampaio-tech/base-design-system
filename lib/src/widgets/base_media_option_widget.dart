import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_icon_widget.dart';
import 'base_text_widget.dart';

final class BaseMediaOptionWidget extends StatelessWidget {
  const BaseMediaOptionWidget({
    super.key,
    required this.title,
    required this.media,
    required this.selected,
    required this.onPressed,
    required this.selectedLabel,
    this.subtitle,
    this.aspectRatio = 1.27,
  }) : assert(aspectRatio > 0);
  final String title;
  final String? subtitle;
  final Widget media;
  final bool selected;
  final VoidCallback? onPressed;
  final String selectedLabel;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      selected: selected,
      button: true,
      enabled: onPressed != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BaseExtraLargeRadius.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: aspectRatio,
                child: ClipRRect(
                  borderRadius: BaseExtraLargeRadius.border,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: colors.backgroundSecondary),
                      media,
                      if (selected)
                        PositionedDirectional(
                          bottom: 10,
                          start: 8,
                          end: 8,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.backgroundPrimary,
                                borderRadius: BaseRoundRadius.border,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    BaseIconWidget(
                                      BaseIconData.circleCheckFilled,
                                      size: 18,
                                      color: colors.positive,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: BaseTextWidget(
                                        selectedLabel,
                                        role: BaseTextRole.labelSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              BaseTextWidget(
                title,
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
      ),
    );
  }
}
