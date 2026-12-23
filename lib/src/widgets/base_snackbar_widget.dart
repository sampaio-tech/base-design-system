import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_icon_widget.dart';

final class BaseSnackbarWidget extends StatelessWidget {
  const BaseSnackbarWidget({
    super.key,
    required this.message,
    this.leadingIcon,
    this.leadingAsset,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null)),
       assert(leadingIcon == null || leadingAsset == null);

  final String message;
  final IconData? leadingIcon;
  final BaseIconData? leadingAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    final textStyle = theme.typography
        .style(BaseTextRole.paragraphMedium)
        .copyWith(color: colors.contentInverse);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: colors.backgroundInverse,
        borderRadius: BaseLargeRadius.border,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(16) > 24;
              final messageContent = Text(message, style: textStyle);
              final action = actionLabel == null
                  ? null
                  : TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: colors.contentInverse,
                        textStyle: theme.typography.style(
                          BaseTextRole.labelMedium,
                        ),
                      ),
                      child: Text(actionLabel!, textAlign: TextAlign.center),
                    );
              return Flex(
                direction: compact ? Axis.vertical : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leadingIcon != null || leadingAsset != null) ...[
                    if (leadingAsset != null)
                      BaseIconWidget(
                        leadingAsset!,
                        color: colors.contentInverse,
                      )
                    else
                      Icon(leadingIcon, color: colors.contentInverse, size: 24),
                    const SizedBox(width: 12, height: 4),
                  ],
                  if (compact)
                    messageContent
                  else
                    Expanded(flex: 2, child: messageContent),
                  if (action != null) ...[
                    const SizedBox(width: 8, height: 4),
                    if (compact) action else Flexible(child: action),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
