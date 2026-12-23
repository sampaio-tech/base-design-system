import 'package:flutter/material.dart';
import '../theme/exports.dart';

enum BaseTextTone {
  primary,
  secondary,
  disabled,
  inverse,
  accent,
  positive,
  warning,
  negative,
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
  });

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
      BaseTextTone.primary => colors.contentPrimary,
      BaseTextTone.secondary => colors.contentSecondary,
      BaseTextTone.disabled => colors.contentDisabled,
      BaseTextTone.inverse => colors.contentInverse,
      BaseTextTone.accent => colors.accent,
      BaseTextTone.positive => colors.positive,
      BaseTextTone.warning => colors.warning,
      BaseTextTone.negative => colors.negative,
    };
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: theme.typography.style(role).copyWith(color: color),
    );
  }
}
