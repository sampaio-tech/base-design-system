import 'package:flutter/widgets.dart';

@immutable
sealed class BaseSpacing {
  const BaseSpacing(this.value, this.insets);
  final double value;
  final EdgeInsets insets;
  static const extraSmall = BaseExtraSmallSpacing();
  static const small = BaseSmallSpacing();
  static const medium = BaseMediumSpacing();
  static const large = BaseLargeSpacing();
  static const extraLarge = BaseExtraLargeSpacing();
  static const spacious = BaseSpaciousSpacing();
  static const page = BasePageSpacing();
  static const minimumTouchTarget = BaseMinimumTouchTargetSpacing();
}

final class BaseExtraSmallSpacing extends BaseSpacing {
  static const double points = 4;
  static const all = EdgeInsets.all(points);
  const BaseExtraSmallSpacing() : super(points, all);
}

final class BaseSmallSpacing extends BaseSpacing {
  static const double points = 8;
  static const all = EdgeInsets.all(points);
  const BaseSmallSpacing() : super(points, all);
}

final class BaseMediumSpacing extends BaseSpacing {
  static const double points = 12;
  static const all = EdgeInsets.all(points);
  const BaseMediumSpacing() : super(points, all);
}

final class BaseLargeSpacing extends BaseSpacing {
  static const double points = 16;
  static const all = EdgeInsets.all(points);
  const BaseLargeSpacing() : super(points, all);
}

final class BaseExtraLargeSpacing extends BaseSpacing {
  static const double points = 24;
  static const all = EdgeInsets.all(points);
  const BaseExtraLargeSpacing() : super(points, all);
}

final class BaseSpaciousSpacing extends BaseSpacing {
  static const double points = 32;
  static const all = EdgeInsets.all(points);
  const BaseSpaciousSpacing() : super(points, all);
}

final class BasePageSpacing extends BaseSpacing {
  static const double points = 16;
  static const all = EdgeInsets.all(points);
  const BasePageSpacing() : super(points, all);
}

final class BaseMinimumTouchTargetSpacing extends BaseSpacing {
  static const double points = 48;
  static const all = EdgeInsets.all(points);
  const BaseMinimumTouchTargetSpacing() : super(points, all);
}

@immutable
sealed class BaseRadius {
  const BaseRadius(this.value, this.borderRadius);
  final double value;
  final BorderRadius borderRadius;
  static const small = BaseSmallRadius();
  static const medium = BaseMediumRadius();
  static const large = BaseLargeRadius();
  static const extraLarge = BaseExtraLargeRadius();
  static const sheet = BaseSheetRadius();
  static const round = BaseRoundRadius();
  static const card = BaseExtraLargeRadius();
  static const control = BaseLargeRadius();
  static const pill = BaseRoundRadius();
}

final class BaseSmallRadius extends BaseRadius {
  static const double points = 4;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseSmallRadius() : super(points, border);
}

final class BaseMediumRadius extends BaseRadius {
  static const double points = 8;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseMediumRadius() : super(points, border);
}

final class BaseLargeRadius extends BaseRadius {
  static const double points = 12;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseLargeRadius() : super(points, border);
}

final class BaseExtraLargeRadius extends BaseRadius {
  static const double points = 16;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseExtraLargeRadius() : super(points, border);
}

final class BaseSheetRadius extends BaseRadius {
  static const double points = 24;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseSheetRadius() : super(points, border);
}

final class BaseRoundRadius extends BaseRadius {
  static const double points = 999;
  static const border = BorderRadius.all(Radius.circular(points));
  const BaseRoundRadius() : super(points, border);
}

@immutable
sealed class BaseMotion {
  const BaseMotion(this.duration);
  final Duration duration;
  static const short = BaseShortMotion();
  static const standard = BaseStandardMotion();
}

final class BaseShortMotion extends BaseMotion {
  static const timing = Duration(milliseconds: 120);
  const BaseShortMotion() : super(timing);
}

final class BaseStandardMotion extends BaseMotion {
  static const timing = Duration(milliseconds: 200);
  const BaseStandardMotion() : super(timing);
}
