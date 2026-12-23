import 'package:flutter/material.dart';

import '../colors/base_colors.dart';
import '../typography/base_typography.dart';

@immutable
sealed class BaseThemeData {
  const BaseThemeData({
    required this.brightness,
    required this.colors,
    required this.typography,
  });

  final Brightness brightness;
  final BaseColors colors;
  final BaseTypography typography;

  ThemeData toMaterialTheme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.backgroundInverse,
          onPrimary: colors.contentInverse,
          secondary: colors.accent,
          surface: colors.backgroundPrimary,
          onSurface: colors.contentPrimary,
          error: colors.negative,
          outline: colors.borderOpaque,
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.backgroundPrimary,
      fontFamily: typography.fontFamily,
      splashFactory: NoSplash.splashFactory,
      useMaterial3: true,
    );
  }
}

final class BaseLightThemeData extends BaseThemeData {
  const BaseLightThemeData({
    super.colors = BaseColors.light,
    super.typography = const BaseTypography(),
  }) : super(brightness: Brightness.light);
}

final class BaseDarkThemeData extends BaseThemeData {
  const BaseDarkThemeData({
    super.colors = BaseColors.dark,
    super.typography = const BaseTypography(),
  }) : super(brightness: Brightness.dark);
}

final class BaseThemeWidget extends InheritedTheme {
  const BaseThemeWidget({super.key, required this.data, required super.child});

  final BaseThemeData data;

  static BaseThemeData of(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<BaseThemeWidget>();
    return inherited?.data ??
        (Theme.of(context).brightness == Brightness.dark
            ? const BaseDarkThemeData()
            : const BaseLightThemeData());
  }

  @override
  bool updateShouldNotify(BaseThemeWidget oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BaseThemeWidget(data: data, child: child);
}
