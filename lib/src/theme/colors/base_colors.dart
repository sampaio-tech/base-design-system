import 'package:flutter/material.dart';

@immutable
sealed class BaseColors {
  const BaseColors._({
    required this.backgroundPrimary,
    required this.backgroundSecondary,
    required this.backgroundTertiary,
    required this.contentPrimary,
    required this.contentSecondary,
    required this.contentDisabled,
    required this.borderOpaque,
    required this.borderSelected,
    required this.backgroundInverse,
    required this.contentInverse,
    required this.backgroundDisabled,
    required this.accent,
    required this.positive,
    required this.warning,
    required this.negative,
    required this.focus,
    required this.overlay,
  });

  const factory BaseColors({
    required Color backgroundPrimary,
    required Color backgroundSecondary,
    required Color backgroundTertiary,
    required Color contentPrimary,
    required Color contentSecondary,
    required Color contentDisabled,
    required Color borderOpaque,
    required Color borderSelected,
    required Color backgroundInverse,
    required Color contentInverse,
    required Color backgroundDisabled,
    required Color accent,
    required Color positive,
    required Color warning,
    required Color negative,
    required Color focus,
    required Color overlay,
  }) = BaseCustomColors;

  static const light = BaseLightColors();
  static const dark = BaseDarkColors();

  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color backgroundTertiary;
  final Color contentPrimary;
  final Color contentSecondary;
  final Color contentDisabled;
  final Color borderOpaque;
  final Color borderSelected;
  final Color backgroundInverse;
  final Color contentInverse;
  final Color backgroundDisabled;
  final Color accent;
  final Color positive;
  final Color warning;
  final Color negative;
  final Color focus;
  final Color overlay;

  BaseColors withAccent(Color value) => switch (this) {
    BaseLightColors() => BaseLightColors(
      backgroundPrimary: backgroundPrimary,
      backgroundSecondary: backgroundSecondary,
      backgroundTertiary: backgroundTertiary,
      contentPrimary: contentPrimary,
      contentSecondary: contentSecondary,
      contentDisabled: contentDisabled,
      borderOpaque: borderOpaque,
      borderSelected: borderSelected,
      backgroundInverse: backgroundInverse,
      contentInverse: contentInverse,
      backgroundDisabled: backgroundDisabled,
      accent: value,
      positive: positive,
      warning: warning,
      negative: negative,
      focus: focus,
      overlay: overlay,
    ),
    BaseDarkColors() => BaseDarkColors(
      backgroundPrimary: backgroundPrimary,
      backgroundSecondary: backgroundSecondary,
      backgroundTertiary: backgroundTertiary,
      contentPrimary: contentPrimary,
      contentSecondary: contentSecondary,
      contentDisabled: contentDisabled,
      borderOpaque: borderOpaque,
      borderSelected: borderSelected,
      backgroundInverse: backgroundInverse,
      contentInverse: contentInverse,
      backgroundDisabled: backgroundDisabled,
      accent: value,
      positive: positive,
      warning: warning,
      negative: negative,
      focus: focus,
      overlay: overlay,
    ),
    BaseCustomColors() => BaseCustomColors(
      backgroundPrimary: backgroundPrimary,
      backgroundSecondary: backgroundSecondary,
      backgroundTertiary: backgroundTertiary,
      contentPrimary: contentPrimary,
      contentSecondary: contentSecondary,
      contentDisabled: contentDisabled,
      borderOpaque: borderOpaque,
      borderSelected: borderSelected,
      backgroundInverse: backgroundInverse,
      contentInverse: contentInverse,
      backgroundDisabled: backgroundDisabled,
      accent: value,
      positive: positive,
      warning: warning,
      negative: negative,
      focus: focus,
      overlay: overlay,
    ),
  };

  BaseColors interpolate(BaseColors other, double progress) {
    if (identical(this, other) || progress <= 0) return this;
    if (progress >= 1) return other;
    return BaseCustomColors(
      backgroundPrimary: Color.lerp(
        backgroundPrimary,
        other.backgroundPrimary,
        progress,
      )!,
      backgroundSecondary: Color.lerp(
        backgroundSecondary,
        other.backgroundSecondary,
        progress,
      )!,
      backgroundTertiary: Color.lerp(
        backgroundTertiary,
        other.backgroundTertiary,
        progress,
      )!,
      contentPrimary: Color.lerp(
        contentPrimary,
        other.contentPrimary,
        progress,
      )!,
      contentSecondary: Color.lerp(
        contentSecondary,
        other.contentSecondary,
        progress,
      )!,
      contentDisabled: Color.lerp(
        contentDisabled,
        other.contentDisabled,
        progress,
      )!,
      borderOpaque: Color.lerp(borderOpaque, other.borderOpaque, progress)!,
      borderSelected: Color.lerp(
        borderSelected,
        other.borderSelected,
        progress,
      )!,
      backgroundInverse: Color.lerp(
        backgroundInverse,
        other.backgroundInverse,
        progress,
      )!,
      contentInverse: Color.lerp(
        contentInverse,
        other.contentInverse,
        progress,
      )!,
      backgroundDisabled: Color.lerp(
        backgroundDisabled,
        other.backgroundDisabled,
        progress,
      )!,
      accent: Color.lerp(accent, other.accent, progress)!,
      positive: Color.lerp(positive, other.positive, progress)!,
      warning: Color.lerp(warning, other.warning, progress)!,
      negative: Color.lerp(negative, other.negative, progress)!,
      focus: Color.lerp(focus, other.focus, progress)!,
      overlay: Color.lerp(overlay, other.overlay, progress)!,
    );
  }
}

final class BaseLightColors extends BaseColors {
  const BaseLightColors({
    super.backgroundPrimary = const Color(0xFFFFFFFF),
    super.backgroundSecondary = const Color(0xFFF0F0F0),
    super.backgroundTertiary = const Color(0xFFE2E2E2),
    super.contentPrimary = const Color(0xFF000000),
    super.contentSecondary = const Color(0xFF545454),
    super.contentDisabled = const Color(0xFF757575),
    super.borderOpaque = const Color(0xFFDADADA),
    super.borderSelected = const Color(0xFF000000),
    super.backgroundInverse = const Color(0xFF000000),
    super.contentInverse = const Color(0xFFFFFFFF),
    super.backgroundDisabled = const Color(0xFFE8E8E8),
    super.accent = const Color(0xFF276EF1),
    super.positive = const Color(0xFF008744),
    super.warning = const Color(0xFFA45500),
    super.negative = const Color(0xFFC92727),
    super.focus = const Color(0xFF276EF1),
    super.overlay = const Color(0x14000000),
  }) : super._();
}

final class BaseDarkColors extends BaseColors {
  const BaseDarkColors({
    super.backgroundPrimary = const Color(0xFF000000),
    super.backgroundSecondary = const Color(0xFF1F1F1F),
    super.backgroundTertiary = const Color(0xFF333333),
    super.contentPrimary = const Color(0xFFFFFFFF),
    super.contentSecondary = const Color(0xFFB5B5B5),
    super.contentDisabled = const Color(0xFF9A9A9A),
    super.borderOpaque = const Color(0xFF333333),
    super.borderSelected = const Color(0xFFFFFFFF),
    super.backgroundInverse = const Color(0xFFFFFFFF),
    super.contentInverse = const Color(0xFF000000),
    super.backgroundDisabled = const Color(0xFF303030),
    super.accent = const Color(0xFF6CA7FF),
    super.positive = const Color(0xFF53C48B),
    super.warning = const Color(0xFFFFBA50),
    super.negative = const Color(0xFFFF7777),
    super.focus = const Color(0xFF6CA7FF),
    super.overlay = const Color(0x28FFFFFF),
  }) : super._();
}

final class BaseCustomColors extends BaseColors {
  const BaseCustomColors({
    required super.backgroundPrimary,
    required super.backgroundSecondary,
    required super.backgroundTertiary,
    required super.contentPrimary,
    required super.contentSecondary,
    required super.contentDisabled,
    required super.borderOpaque,
    required super.borderSelected,
    required super.backgroundInverse,
    required super.contentInverse,
    required super.backgroundDisabled,
    required super.accent,
    required super.positive,
    required super.warning,
    required super.negative,
    required super.focus,
    required super.overlay,
  }) : super._();
}
