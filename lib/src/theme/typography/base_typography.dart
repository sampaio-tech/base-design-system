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
  static const emphasis = BaseEmphasisTextRole();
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
sealed class BaseTypography {
  const BaseTypography._({
    this.fontFamily,
    this.displayFamily,
    this.textFamily,
    this.labelFamily,
    this.emphasisFamily,
  });
  const factory BaseTypography({
    String? fontFamily,
    String? displayFamily,
    String? textFamily,
    String? labelFamily,
    String? emphasisFamily,
  }) = BaseRoleTypography;
  final String? fontFamily,
      displayFamily,
      textFamily,
      labelFamily,
      emphasisFamily;
  String? familyFor(BaseTextRole role) => switch (role) {
    BaseOnboardingHeadingTextRole() ||
    BaseDisplayTextRole() ||
    BaseLargeHeadingTextRole() ||
    BaseMediumHeadingTextRole() ||
    BaseSmallHeadingTextRole() => displayFamily ?? fontFamily,
    BaseLargeLabelTextRole() ||
    BaseMediumLabelTextRole() ||
    BaseSmallLabelTextRole() => labelFamily ?? textFamily ?? fontFamily,
    BaseEmphasisTextRole() => emphasisFamily ?? textFamily ?? fontFamily,
    BaseLargeParagraphTextRole() ||
    BaseMediumParagraphTextRole() ||
    BaseSmallParagraphTextRole() ||
    BaseCaptionTextRole() => textFamily ?? fontFamily,
  };
  TextStyle style(BaseTextRole role) {
    final family = familyFor(role);
    if (family == null) {
      return role.textStyle;
    }
    return role.textStyle.copyWith(
      fontFamily: family,
      fontFamilyFallback: fontFamily != null && fontFamily != family
          ? [fontFamily!]
          : null,
    );
  }
}

final class BaseRoleTypography extends BaseTypography {
  const BaseRoleTypography({
    super.fontFamily,
    super.displayFamily,
    super.textFamily,
    super.labelFamily,
    super.emphasisFamily,
  }) : super._();
}

final class BaseEmphasisTextRole extends BaseTextRole {
  const BaseEmphasisTextRole()
    : super(
        const TextStyle(
          fontSize: 15,
          height: 20 / 15,
          fontWeight: FontWeight.bold,
        ),
      );
}
