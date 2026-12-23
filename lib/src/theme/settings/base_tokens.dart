import 'package:flutter/widgets.dart';

abstract final class BaseSpacing {
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 24;
  static const double spacious = 32;
  static const double page = 16;
  static const double minimumTouchTarget = 48;
}

abstract final class BaseRadius {
  static const double small = 4;
  static const double medium = 8;
  static const double large = 12;
  static const double extraLarge = 16;
  static const double sheet = 24;
  static const double round = 999;

  static const card = BorderRadius.all(Radius.circular(extraLarge));
  static const control = BorderRadius.all(Radius.circular(large));
  static const pill = BorderRadius.all(Radius.circular(round));
}

abstract final class BaseMotion {
  static const short = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 200);
}
