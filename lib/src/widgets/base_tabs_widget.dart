import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
final class BaseTab<Value> {
  const BaseTab({
    required this.value,
    required this.label,
    this.enabled = true,
  });
  final Value value;
  final String label;
  final bool enabled;
}

final class BaseTabsWidget<Value> extends StatelessWidget {
  const BaseTabsWidget({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.isScrollable = true,
  });

  final List<BaseTab<Value>> tabs;
  final Value value;
  final ValueChanged<Value>? onChanged;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final available = tabs.isNotEmpty;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.borderOpaque)),
        ),
        child: !available
            ? const SizedBox.shrink()
            : isScrollable
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final tab in tabs)
                      BaseTabButtonWidget(
                        label: tab.label,
                        selected: value == tab.value,
                        onPressed: onChanged != null && tab.enabled
                            ? () => onChanged!(tab.value)
                            : null,
                      ),
                  ],
                ),
              )
            : Row(
                children: [
                  for (final tab in tabs)
                    Expanded(
                      child: BaseTabButtonWidget(
                        label: tab.label,
                        selected: value == tab.value,
                        onPressed: onChanged != null && tab.enabled
                            ? () => onChanged!(tab.value)
                            : null,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

final class BaseTabButtonWidget extends StatelessWidget {
  const BaseTabButtonWidget({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    return Semantics(
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colors.borderSelected : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: TextButton(
          onPressed: onPressed,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? colors.contentDisabled
                  : selected
                  ? colors.contentPrimary
                  : colors.contentSecondary,
            ),
            shape: const WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BaseLargeRadius.border),
            ),
            overlayColor: WidgetStatePropertyAll(colors.overlay),
            side: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.focused)
                  ? BorderSide(color: colors.focus, width: 2)
                  : BorderSide.none,
            ),
            textStyle: WidgetStatePropertyAll(
              theme.typography.style(BaseTextRole.labelMedium),
            ),
          ),
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
