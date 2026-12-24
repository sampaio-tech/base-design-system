import 'package:flutter/material.dart';
import '../theme/exports.dart';

@immutable
sealed class BaseTextTone {
  const BaseTextTone();
  static const primary = BasePrimaryTextTone();
  static const secondary = BaseSecondaryTextTone();
  static const disabled = BaseDisabledTextTone();
  static const inverse = BaseInverseTextTone();
  static const accent = BaseAccentTextTone();
  static const positive = BasePositiveTextTone();
  static const warning = BaseWarningTextTone();
  static const negative = BaseNegativeTextTone();
}

final class BasePrimaryTextTone extends BaseTextTone {
  const BasePrimaryTextTone();
}

final class BaseSecondaryTextTone extends BaseTextTone {
  const BaseSecondaryTextTone();
}

final class BaseDisabledTextTone extends BaseTextTone {
  const BaseDisabledTextTone();
}

final class BaseInverseTextTone extends BaseTextTone {
  const BaseInverseTextTone();
}

final class BaseAccentTextTone extends BaseTextTone {
  const BaseAccentTextTone();
}

final class BasePositiveTextTone extends BaseTextTone {
  const BasePositiveTextTone();
}

final class BaseWarningTextTone extends BaseTextTone {
  const BaseWarningTextTone();
}

final class BaseNegativeTextTone extends BaseTextTone {
  const BaseNegativeTextTone();
}

final class BaseTextWidget extends StatelessWidget {
  const BaseTextWidget(
    this.text, {
    super.key,
    this.role = BaseTextRole.paragraphMedium,
    this.tone = BaseTextTone.primary,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.animateTone = false,
  });

  final bool animateTone;
  final String text;
  final BaseTextRole role;
  final BaseTextTone tone;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    final color = switch (tone) {
      BasePrimaryTextTone() => colors.contentPrimary,
      BaseSecondaryTextTone() => colors.contentSecondary,
      BaseDisabledTextTone() => colors.contentDisabled,
      BaseInverseTextTone() => colors.contentInverse,
      BaseAccentTextTone() => colors.accent,
      BasePositiveTextTone() => colors.positive,
      BaseWarningTextTone() => colors.warning,
      BaseNegativeTextTone() => colors.negative,
    };
    if (animateTone) {
      return AnimatedDefaultTextStyle(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        style: theme.typography.style(role).copyWith(color: color),
        child: Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        ),
      );
    }
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: theme.typography.style(role).copyWith(color: color),
    );
  }
}
