import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

final class BaseAdaptiveSheetWidget extends StatelessWidget {
  const BaseAdaptiveSheetWidget({
    super.key,
    required this.child,
    required this.controller,
  });
  final Widget child;
  final ScrollController? controller;
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    double? topGap,
    double? preferredHeight,
  }) {
    FocusScope.of(context).unfocus();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (Theme.of(context).platform == TargetPlatform.iOS && !reduced) {
      return Navigator.of(context, rootNavigator: true).push<T>(
        _AdaptiveSheetRoute<T>(
          preferredHeight: preferredHeight,
          topGap: topGap,
          showDragHandle: true,
          scrollableBuilder: (context, controller) =>
              BaseAdaptiveSheetWidget(controller: controller, child: child),
        ),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      sheetAnimationStyle: reduced ? AnimationStyle.noAnimation : null,
      builder: (context) =>
          BaseAdaptiveSheetWidget(controller: null, child: child),
    );
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
          child: child,
        ),
      ),
    ),
  );
}

final class _AdaptiveSheetRoute<T> extends CupertinoSheetRoute<T> {
  _AdaptiveSheetRoute({
    required this.preferredHeight,
    required super.scrollableBuilder,
    required super.showDragHandle,
    required double? topGap,
  }) : assert(preferredHeight == null || preferredHeight > 0),
       super(topGap: preferredHeight == null ? topGap : 0.08);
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
