import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_press_button_widget.dart';

final class BaseActionGroupWidget extends StatelessWidget {
  const BaseActionGroupWidget({super.key, required this.actions, this.style});
  final List<({String label, VoidCallback? onPressed, bool prominent})> actions;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          top: 2,
          bottom: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              for (final action in actions)
                Expanded(
                  child: BasePressButtonWidget(
                    style: FilledButton.styleFrom(
                      backgroundColor: action.prominent
                          ? colors.contentPrimary
                          : Colors.transparent,
                      foregroundColor: action.prominent
                          ? colors.contentInverse
                          : colors.contentPrimary,
                      minimumSize: const Size(48, 36),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      textStyle: style,
                      animationDuration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : BaseMotion.short.duration,
                    ),
                    onPressed: action.onPressed,
                    child: Text(action.label, textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
