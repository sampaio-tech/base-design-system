import 'package:flutter/material.dart';

import 'base_tokens.dart';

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

  static BaseThemeData fallback(BuildContext? context) {
    final brightness = context == null
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness
        : Theme.of(context).brightness;
    return brightness == Brightness.dark
        ? const BaseDarkThemeData()
        : const BaseLightThemeData();
  }

  static BaseThemeData interpolate(
    BaseThemeData first,
    BaseThemeData second,
    double progress,
  ) {
    if (identical(first, second) || progress <= 0) return first;
    if (progress >= 1) return second;
    if (first.brightness != second.brightness) {
      return progress < 0.5 ? first : second;
    }
    final colors = first.colors.interpolate(second.colors, progress);
    final typography = progress < 0.5 ? first.typography : second.typography;
    return switch (second) {
      BaseLightThemeData() => BaseLightThemeData(
        colors: colors,
        typography: typography,
      ),
      BaseDarkThemeData() => BaseDarkThemeData(
        colors: colors,
        typography: typography,
      ),
    };
  }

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
      textTheme: TextTheme(
        displayLarge: typography.style(BaseTextRole.display),
        headlineLarge: typography.style(BaseTextRole.headingLarge),
        headlineMedium: typography.style(BaseTextRole.headingMedium),
        headlineSmall: typography.style(BaseTextRole.headingSmall),
        bodyMedium: typography.style(BaseTextRole.paragraphMedium),
        labelLarge: typography.style(BaseTextRole.labelLarge),
      ),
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

final class BaseInheritedThemeWidget extends InheritedTheme {
  const BaseInheritedThemeWidget({
    super.key,
    required this.data,
    required super.child,
  });

  final BaseThemeData data;

  @override
  bool updateShouldNotify(BaseInheritedThemeWidget oldWidget) =>
      data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BaseThemeWidget(data: data, child: child);
}

final class BaseThemeWidget extends StatelessWidget {
  const BaseThemeWidget({super.key, required this.data, required this.child});

  final BaseThemeData data;
  final Widget child;

  static BaseThemeData of(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<BaseInheritedThemeWidget>();
    return inherited?.data ?? BaseThemeData.fallback(context);
  }

  @override
  Widget build(BuildContext context) =>
      BaseInheritedThemeWidget(data: data, child: child);
}

final class BaseThemeDataTween extends Tween<BaseThemeData> {
  BaseThemeDataTween({super.begin, super.end});

  @override
  BaseThemeData lerp(double t) => BaseThemeData.interpolate(begin!, end!, t);
}

final class BaseAnimatedThemeWidget extends ImplicitlyAnimatedWidget {
  const BaseAnimatedThemeWidget({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = BaseStandardMotion.timing,
    super.onEnd,
  });

  final BaseThemeData data;
  final Widget child;

  @override
  AnimatedWidgetBaseState<BaseAnimatedThemeWidget> createState() =>
      _BaseAnimatedThemeWidgetState();
}

final class _BaseAnimatedThemeWidgetState
    extends AnimatedWidgetBaseState<BaseAnimatedThemeWidget> {
  BaseThemeDataTween? _theme;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    final tween = visitor(
      _theme,
      widget.data,
      (dynamic value) => BaseThemeDataTween(
        begin: switch (value) {
          final BaseThemeData data => data,
          _ => widget.data,
        },
      ),
    );
    if (tween is BaseThemeDataTween) _theme = tween;
  }

  @override
  Widget build(BuildContext context) => BaseThemeWidget(
    data: MediaQuery.maybeOf(context)?.disableAnimations == true
        ? widget.data
        : _theme?.evaluate(animation) ?? widget.data,
    child: widget.child,
  );
}
