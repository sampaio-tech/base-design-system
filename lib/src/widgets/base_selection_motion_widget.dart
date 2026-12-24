import 'package:flutter/material.dart';
import '../theme/exports.dart';

final class BaseSelectionMotionWidget extends StatelessWidget {
  const BaseSelectionMotionWidget({
    super.key,
    required this.selected,
    required this.child,
    this.enabled = true,
    this.alwaysVisible = false,
  });
  final bool selected, enabled, alwaysVisible;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final duration = !enabled || MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    return ExcludeSemantics(
      excluding: !selected && !alwaysVisible,
      child: AnimatedOpacity(
        opacity: selected || alwaysVisible ? 1 : 0,
        duration: duration,
        curve: Curves.easeOut,
        child: AnimatedScale(
          scale: selected
              ? 1
              : alwaysVisible
              ? 0.94
              : 0.74,
          duration: duration,
          curve: Curves.easeOut,
          child: child,
        ),
      ),
    );
  }
}
