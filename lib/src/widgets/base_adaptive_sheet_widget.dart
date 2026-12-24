import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

final class BaseAdaptiveSheetWidget extends StatelessWidget {
  const BaseAdaptiveSheetWidget({
    super.key,
    required this.child,
    required this.controller,
    this.padding,
    this.usePrimarySurface = false,
  });
  final Widget child;
  final EdgeInsets? padding;
  final bool usePrimarySurface;
  final ScrollController? controller;
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    double? topGap,
    double? preferredHeight,
    bool useRootNavigator = true,
    Widget? materialHandle,
    Color? barrierColor,
    Color? cupertinoBarrierColor,
    EdgeInsets? padding,
    bool usePrimarySurface = false,
  }) {
    FocusScope.of(context).unfocus();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (Theme.of(context).platform == TargetPlatform.iOS && !reduced) {
      return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
        _AdaptiveSheetRoute<T>(
          preferredHeight: preferredHeight,
          tint: cupertinoBarrierColor,
          topGap: topGap,
          showDragHandle: true,
          scrollableBuilder: (context, controller) => BaseAdaptiveSheetWidget(
            padding: padding,
            usePrimarySurface: usePrimarySurface,
            controller: controller,
            child: child,
          ),
        ),
      );
    }
    final content = BaseAdaptiveSheetWidget(
      padding: padding,
      usePrimarySurface: usePrimarySurface,
      controller: null,
      child: child,
    );
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      useSafeArea: true,
      isScrollControlled: true,
      barrierColor: barrierColor,
      showDragHandle: materialHandle == null,
      sheetAnimationStyle: reduced ? AnimationStyle.noAnimation : null,
      builder: (context) => materialHandle == null
          ? content
          : Stack(
              children: [
                content,
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: materialHandle,
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Material(
    color: usePrimarySurface
        ? Theme.of(context).scaffoldBackgroundColor
        : Theme.of(context).colorScheme.surfaceContainer,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: SingleChildScrollView(
          controller: controller,
          padding: padding ?? const EdgeInsets.fromLTRB(20, 32, 20, 20),
          child: child,
        ),
      ),
    ),
  );
}

final class _AdaptiveSheetRoute<T> extends CupertinoSheetRoute<T> {
  _AdaptiveSheetRoute({
    required this.preferredHeight,
    required this.tint,
    required super.scrollableBuilder,
    required super.showDragHandle,
    required double? topGap,
  }) : assert(preferredHeight == null || preferredHeight > 0),
       super(topGap: preferredHeight == null ? topGap : 0.08);
  final Color? tint;
  @override
  Color? get barrierColor => tint ?? super.barrierColor;
  final double? preferredHeight;
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final sheet = super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
    final height = preferredHeight;
    if (height == null) return sheet;
    final media = MediaQuery.of(context);
    final available = media.size.height * (1 - topGap);
    final target =
        height * (media.textScaler.scale(16) / 16).clamp(1.0, 2.0) +
        media.viewInsets.bottom +
        media.padding.bottom;
    final safe = (media.viewPadding.top - media.size.height * topGap).clamp(
      0.0,
      available,
    );
    return Padding(
      padding: EdgeInsets.only(
        top: (available - target).clamp(safe, available),
      ),
      child: sheet,
    );
  }
}
