import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
sealed class BaseButtonKind {
  const BaseButtonKind();
  static const primary = BasePrimaryButtonKind();
  static const secondary = BaseSecondaryButtonKind();
  static const tertiary = BaseTertiaryButtonKind();
  static const destructive = BaseDestructiveButtonKind();
}

final class BasePrimaryButtonKind extends BaseButtonKind {
  const BasePrimaryButtonKind();
}

final class BaseSecondaryButtonKind extends BaseButtonKind {
  const BaseSecondaryButtonKind();
}

final class BaseTertiaryButtonKind extends BaseButtonKind {
  const BaseTertiaryButtonKind();
}

final class BaseDestructiveButtonKind extends BaseButtonKind {
  const BaseDestructiveButtonKind();
}

@immutable
sealed class BaseButtonSize {
  const BaseButtonSize(this.height);
  final double height;
  static const compact = BaseCompactButtonSize();
  static const medium = BaseMediumButtonSize();
  static const large = BaseLargeButtonSize();
}

final class BaseCompactButtonSize extends BaseButtonSize {
  const BaseCompactButtonSize() : super(48);
}

final class BaseMediumButtonSize extends BaseButtonSize {
  const BaseMediumButtonSize() : super(52);
}

final class BaseLargeButtonSize extends BaseButtonSize {
  const BaseLargeButtonSize() : super(56);
}

final class BaseButtonWidget extends StatelessWidget {
  const BaseButtonWidget.label({
    super.key,
    required String this.label,
    this.icon,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.kind = BaseButtonKind.primary,
    this.size = BaseButtonSize.medium,
    this.isLoading = false,
    this.expand = false,
  }) : semanticLabel = null,
       isIconOnly = false;

  const BaseButtonWidget.icon({
    super.key,
    required IconData this.icon,
    required String this.semanticLabel,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.kind = BaseButtonKind.secondary,
    this.size = BaseButtonSize.medium,
    this.isLoading = false,
  }) : label = null,
       isIconOnly = true,
       expand = false;

  final String? label;
  final String? semanticLabel;
  final IconData? icon;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final bool autofocus;
  final BaseButtonKind kind;
  final BaseButtonSize size;
  final bool isLoading;
  final bool expand;
  final bool isIconOnly;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    final (background, foreground) = switch (kind) {
      BasePrimaryButtonKind() => (
        colors.backgroundInverse,
        colors.contentInverse,
      ),
      BaseSecondaryButtonKind() => (
        colors.backgroundSecondary,
        colors.contentPrimary,
      ),
      BaseTertiaryButtonKind() => (Colors.transparent, colors.contentPrimary),
      BaseDestructiveButtonKind() => (
        colors.negative,
        ThemeData.estimateBrightnessForColor(colors.negative) == Brightness.dark
            ? Colors.white
            : Colors.black,
      ),
    };
    final height = size.height;
    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(isIconOnly ? height : 48, height),
        ),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: WidgetStatePropertyAll(
          isIconOnly
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: isIconOnly
                ? BaseRoundRadius.border
                : BaseLargeRadius.border,
          ),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) && !isLoading
              ? colors.contentDisabled
              : foreground,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) && !isLoading
              ? colors.backgroundDisabled
              : background,
        ),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.hovered)
              ? foreground.withValues(alpha: 0.12)
              : Colors.transparent,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: colors.focus, width: 2)
              : BorderSide.none,
        ),
        textStyle: WidgetStatePropertyAll(
          theme.typography.style(BaseTextRole.labelMedium),
        ),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
                semanticsLabel: semanticLabel ?? label,
              ),
            )
          : isIconOnly
          ? Icon(icon, size: 24, semanticLabel: semanticLabel)
          : Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.center,
              children: [
                if (icon != null) Icon(icon, size: 20),
                Text(label!, textAlign: TextAlign.center),
              ],
            ),
    );
    return SizedBox(
      width: expand ? double.infinity : (isIconOnly ? height : null),
      child: button,
    );
  }
}
