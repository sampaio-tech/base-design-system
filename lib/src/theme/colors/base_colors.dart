import 'package:flutter/material.dart';

@immutable
final class BaseColors {
  const BaseColors({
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

  static const light = BaseColors(
    backgroundPrimary: Color(0xFFFFFFFF),
    backgroundSecondary: Color(0xFFF0F0F0),
    backgroundTertiary: Color(0xFFE2E2E2),
    contentPrimary: Color(0xFF000000),
    contentSecondary: Color(0xFF545454),
    contentDisabled: Color(0xFF757575),
    borderOpaque: Color(0xFFDADADA),
    borderSelected: Color(0xFF000000),
    backgroundInverse: Color(0xFF000000),
    contentInverse: Color(0xFFFFFFFF),
    backgroundDisabled: Color(0xFFE8E8E8),
    accent: Color(0xFF276EF1),
    positive: Color(0xFF008744),
    warning: Color(0xFFA45500),
    negative: Color(0xFFC92727),
    focus: Color(0xFF276EF1),
    overlay: Color(0x14000000),
  );

  static const dark = BaseColors(
    backgroundPrimary: Color(0xFF000000),
    backgroundSecondary: Color(0xFF1F1F1F),
    backgroundTertiary: Color(0xFF333333),
    contentPrimary: Color(0xFFFFFFFF),
    contentSecondary: Color(0xFFB5B5B5),
    contentDisabled: Color(0xFF9A9A9A),
    borderOpaque: Color(0xFF333333),
    borderSelected: Color(0xFFFFFFFF),
    backgroundInverse: Color(0xFFFFFFFF),
    contentInverse: Color(0xFF000000),
    backgroundDisabled: Color(0xFF303030),
    accent: Color(0xFF6CA7FF),
    positive: Color(0xFF53C48B),
    warning: Color(0xFFFFBA50),
    negative: Color(0xFFFF7777),
    focus: Color(0xFF6CA7FF),
    overlay: Color(0x28FFFFFF),
  );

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

  BaseColors withAccent(Color value) => BaseColors(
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
  );
}
