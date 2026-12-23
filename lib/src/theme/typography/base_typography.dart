import 'package:flutter/material.dart';

@immutable
sealed class BaseTextRole {
  const BaseTextRole(this.textStyle);
  final TextStyle textStyle;
  static const onboardingHeading = BaseOnboardingHeadingTextRole();
  static const display = BaseDisplayTextRole();
  static const headingLarge = BaseLargeHeadingTextRole();
  static const headingMedium = BaseMediumHeadingTextRole();
  static const headingSmall = BaseSmallHeadingTextRole();
  static const labelLarge = BaseLargeLabelTextRole();
  static const labelMedium = BaseMediumLabelTextRole();
  static const labelSmall = BaseSmallLabelTextRole();
  static const paragraphLarge = BaseLargeParagraphTextRole();
  static const paragraphMedium = BaseMediumParagraphTextRole();
  static const paragraphSmall = BaseSmallParagraphTextRole();
  static const caption = BaseCaptionTextRole();
}

final class BaseOnboardingHeadingTextRole extends BaseTextRole {
  const BaseOnboardingHeadingTextRole()
    : super(
        const TextStyle(
          fontSize: 32,
          height: 36 / 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
      );
}

final class BaseDisplayTextRole extends BaseTextRole {
  const BaseDisplayTextRole()
    : super(
        const TextStyle(
          fontSize: 36,
          height: 44 / 36,
          fontWeight: FontWeight.w700,
        ),
      );
}

final class BaseLargeHeadingTextRole extends BaseTextRole {
  const BaseLargeHeadingTextRole()
    : super(
        const TextStyle(
          fontSize: 28,
          height: 36 / 28,
          fontWeight: FontWeight.w700,
        ),
      );
}

final class BaseMediumHeadingTextRole extends BaseTextRole {
  const BaseMediumHeadingTextRole()
    : super(
        const TextStyle(
          fontSize: 24,
          height: 32 / 24,
          fontWeight: FontWeight.w700,
        ),
      );
}

final class BaseSmallHeadingTextRole extends BaseTextRole {
  const BaseSmallHeadingTextRole()
    : super(
        const TextStyle(
          fontSize: 20,
          height: 28 / 20,
          fontWeight: FontWeight.w700,
        ),
      );
}

final class BaseLargeLabelTextRole extends BaseTextRole {
  const BaseLargeLabelTextRole()
    : super(
        const TextStyle(
          fontSize: 18,
          height: 24 / 18,
          fontWeight: FontWeight.w600,
        ),
      );
}

final class BaseMediumLabelTextRole extends BaseTextRole {
  const BaseMediumLabelTextRole()
    : super(
        const TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w600,
        ),
      );
}

final class BaseSmallLabelTextRole extends BaseTextRole {
  const BaseSmallLabelTextRole()
    : super(
        const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w600,
        ),
      );
}

final class BaseLargeParagraphTextRole extends BaseTextRole {
  const BaseLargeParagraphTextRole()
    : super(
        const TextStyle(
          fontSize: 18,
          height: 28 / 18,
          fontWeight: FontWeight.w400,
        ),
      );
}

final class BaseMediumParagraphTextRole extends BaseTextRole {
  const BaseMediumParagraphTextRole()
    : super(
        const TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
        ),
      );
}

final class BaseSmallParagraphTextRole extends BaseTextRole {
  const BaseSmallParagraphTextRole()
    : super(
        const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w400,
        ),
      );
}

final class BaseCaptionTextRole extends BaseTextRole {
  const BaseCaptionTextRole()
    : super(
        const TextStyle(
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w400,
        ),
      );
}

@immutable
final class BaseTypography {
  const BaseTypography({this.fontFamily});

  final String? fontFamily;

  TextStyle style(BaseTextRole role) => fontFamily == null
      ? role.textStyle
      : role.textStyle.copyWith(fontFamily: fontFamily);
}
