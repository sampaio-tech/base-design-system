import 'package:flutter/material.dart';

enum BaseTextRole {
  display,
  headingLarge,
  headingMedium,
  headingSmall,
  labelLarge,
  labelMedium,
  labelSmall,
  paragraphLarge,
  paragraphMedium,
  paragraphSmall,
  caption,
}

@immutable
final class BaseTypography {
  const BaseTypography({this.fontFamily});

  final String? fontFamily;

  TextStyle style(BaseTextRole role) {
    final (size, lineHeight, weight) = switch (role) {
      BaseTextRole.display => (36.0, 44.0, FontWeight.w700),
      BaseTextRole.headingLarge => (28.0, 36.0, FontWeight.w700),
      BaseTextRole.headingMedium => (24.0, 32.0, FontWeight.w700),
      BaseTextRole.headingSmall => (20.0, 28.0, FontWeight.w700),
      BaseTextRole.labelLarge => (18.0, 24.0, FontWeight.w600),
      BaseTextRole.labelMedium => (16.0, 24.0, FontWeight.w600),
      BaseTextRole.labelSmall => (14.0, 20.0, FontWeight.w600),
      BaseTextRole.paragraphLarge => (18.0, 28.0, FontWeight.w400),
      BaseTextRole.paragraphMedium => (16.0, 24.0, FontWeight.w400),
      BaseTextRole.paragraphSmall => (14.0, 20.0, FontWeight.w400),
      BaseTextRole.caption => (12.0, 16.0, FontWeight.w400),
    };
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
    );
  }
}
