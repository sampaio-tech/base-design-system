import 'package:flutter/material.dart';
import '../theme/exports.dart';

@immutable
sealed class BaseCardStyle {
  const BaseCardStyle();
  static const soft = BaseSoftCardStyle();
  static const outlined = BaseOutlinedCardStyle();
  static const elevated = BaseElevatedCardStyle();
}

final class BaseSoftCardStyle extends BaseCardStyle {
  const BaseSoftCardStyle();
}

final class BaseOutlinedCardStyle extends BaseCardStyle {
  const BaseOutlinedCardStyle();
}

final class BaseElevatedCardStyle extends BaseCardStyle {
  const BaseElevatedCardStyle();
}

final class BaseCardWidget extends StatelessWidget {
  const BaseCardWidget({
    super.key,
    required this.child,
    this.style = BaseCardStyle.soft,
    this.padding = BaseLargeSpacing.all,
    this.isSelected = false,
    this.onPressed,
  });

  final Widget child;
  final BaseCardStyle style;
  final EdgeInsetsGeometry padding;
  final bool isSelected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    return Material(
      color: style == BaseCardStyle.soft
          ? colors.backgroundSecondary
          : colors.backgroundPrimary,
      elevation:
          style == BaseCardStyle.elevated &&
              theme.brightness == Brightness.light
          ? 2
          : 0,
      shadowColor: colors.contentPrimary.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BaseExtraLargeRadius.border,
        side: isSelected
            ? BorderSide(color: colors.borderSelected, width: 2)
            : style == BaseCardStyle.soft
            ? BorderSide.none
            : BorderSide(color: colors.borderOpaque),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        selected: isSelected,
        button: onPressed != null,
        child: InkWell(
          onTap: onPressed,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
