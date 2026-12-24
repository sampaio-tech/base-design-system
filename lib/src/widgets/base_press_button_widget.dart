import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import '../theme/exports.dart';

final class BasePressButtonWidget extends StatefulWidget {
  const BasePressButtonWidget({
    super.key,
    required this.child,
    required this.onPressed,
    this.onLongPress,
    this.style,
    this.focusNode,
  });
  final Widget child;
  final VoidCallback? onPressed, onLongPress;
  final ButtonStyle? style;
  final FocusNode? focusNode;
  @override
  State<BasePressButtonWidget> createState() => _BasePressButtonWidgetState();
}

final class _BasePressButtonWidgetState extends State<BasePressButtonWidget> {
  final states = WidgetStatesController();
  final pressed = ValueNotifier(false);
  @override
  void initState() {
    super.initState();
    states.addListener(updatePress);
  }

  void updatePress() {
    final active = states.value.contains(WidgetState.pressed);
    if (active == pressed.value) return;
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) updatePress();
      });
    } else {
      pressed.value = active;
    }
  }

  @override
  void dispose() {
    states.dispose();
    pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder<bool>(
      valueListenable: pressed,
      child: FilledButton(
        statesController: states,
        focusNode: widget.focusNode,
        style: (widget.style ?? const ButtonStyle())
            .merge(FilledButton.styleFrom(minimumSize: const Size(48, 48)))
            .copyWith(splashFactory: NoSplash.splashFactory),
        onPressed: widget.onPressed,
        onLongPress: widget.onPressed == null ? null : widget.onLongPress,
        child: widget.child,
      ),
      builder: (context, value, child) {
        final pressed = widget.onPressed != null && value;
        return AnimatedOpacity(
          opacity: pressed ? 0.68 : 1,
          duration: reduced ? Duration.zero : BaseMotion.short.duration,
          curve: Curves.easeOut,
          child: child,
        );
      },
    );
  }
}
