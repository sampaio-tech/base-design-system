import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_icon_widget.dart';
import 'base_text_widget.dart';

@immutable
sealed class BaseMessageKind {
  const BaseMessageKind();
  static const information = BaseInformationMessageKind();
  static const positive = BasePositiveMessageKind();
  static const warning = BaseWarningMessageKind();
  static const negative = BaseNegativeMessageKind();
}

final class BaseInformationMessageKind extends BaseMessageKind {
  const BaseInformationMessageKind();
}

final class BasePositiveMessageKind extends BaseMessageKind {
  const BasePositiveMessageKind();
}

final class BaseWarningMessageKind extends BaseMessageKind {
  const BaseWarningMessageKind();
}

final class BaseNegativeMessageKind extends BaseMessageKind {
  const BaseNegativeMessageKind();
}

final class BaseBannerWidget extends StatelessWidget {
  const BaseBannerWidget({
    super.key,
    required this.title,
    this.description,
    this.kind = BaseMessageKind.information,
    this.action,
  });

  final String title;
  final String? description;
  final BaseMessageKind kind;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final (color, icon) = switch (kind) {
      BaseInformationMessageKind() => (colors.accent, BaseIconData.info),
      BasePositiveMessageKind() => (colors.positive, BaseIconData.success),
      BaseWarningMessageKind() => (colors.warning, BaseIconData.warning),
      BaseNegativeMessageKind() => (colors.negative, BaseIconData.error),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgroundSecondary,
          borderRadius: BaseLargeRadius.border,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseIconWidget(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseTextWidget(title, role: BaseTextRole.labelMedium),
                    if (description != null)
                      BaseTextWidget(
                        description!,
                        role: BaseTextRole.paragraphSmall,
                        tone: BaseTextTone.secondary,
                      ),
                  ],
                ),
              ),
              if (action != null) ...[const SizedBox(width: 8), action!],
            ],
          ),
        ),
      ),
    );
  }
}
