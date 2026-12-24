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
  }) {
    FocusScope.of(context).unfocus();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (Theme.of(context).platform == TargetPlatform.iOS && !reduced) {
      return Navigator.of(context, rootNavigator: true).push<T>(
        CupertinoSheetRoute<T>(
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
