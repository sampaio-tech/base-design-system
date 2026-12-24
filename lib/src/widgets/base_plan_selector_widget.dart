import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
sealed class BasePlanOption<T extends Object> {
  const BasePlanOption({
    required this.value,
    required this.title,
    required this.amount,
    required this.detail,
    this.enabled = true,
    this.focusNode,
  });
  final T value;
  final Widget title, amount, detail;
  final bool enabled;
  final FocusNode? focusNode;
}

final class BasePlanChoice<T extends Object> extends BasePlanOption<T> {
  const BasePlanChoice({
    required super.value,
    required super.title,
    required super.amount,
    required super.detail,
    super.enabled,
    super.focusNode,
  });
}

final class BasePlanSelectorWidget<T extends Object> extends StatelessWidget {
  const BasePlanSelectorWidget({
    super.key,
    required this.first,
    required this.second,
    required this.selected,
    required this.onChanged,
  });
  final BasePlanOption<T> first, second;
  final T selected;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    assert(first.value != second.value);
    assert(first.value == selected || second.value == selected);
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(16) > 20;
        final cards = [
          for (final option in [first, second])
            BasePlanCardWidget<T>(
              key: ValueKey(option.value),
              option: option,
              selected: option.value == selected,
              onChanged: onChanged,
            ),
        ];
        return FocusTraversalGroup(
          child: vertical
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: cards,
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
        );
      },
    );
  }
}

final class BasePlanCardWidget<T extends Object> extends StatelessWidget {
  const BasePlanCardWidget({
    super.key,
    required this.option,
    required this.selected,
    required this.onChanged,
  });
  final BasePlanOption<T> option;
  final bool selected;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final enabled = option.enabled && onChanged != null;
    final radius = BaseRadius.card.borderRadius;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        selected: selected,
        enabled: enabled,
        inMutuallyExclusiveGroup: true,
        child: Material(
          animateColor: true,
          animationDuration: MediaQuery.disableAnimationsOf(context) || !enabled
              ? Duration.zero
              : BaseMotion.short.duration,
          color: selected
              ? colors.backgroundSecondary
              : colors.backgroundPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              width: selected ? 2 : 1,
              color: selected ? colors.contentPrimary : colors.borderOpaque,
            ),
          ),
          child: InkWell(
            focusNode: option.focusNode,
            canRequestFocus: enabled,
            focusColor: colors.focus.withValues(alpha: .18),
            borderRadius: radius,
            onTap: enabled
                ? () {
                    if (!selected) {
                      onChanged!(option.value);
                    }
                  }
                : null,
            child: Opacity(
              opacity: enabled ? 1 : .5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 19, 13, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: option.title),
                        AnimatedContainer(
                          duration:
                              MediaQuery.disableAnimationsOf(context) ||
                                  !enabled
                              ? Duration.zero
                              : BaseMotion.short.duration,
                          curve: Curves.easeOut,
                          width: 19,
                          height: 19,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.contentPrimary,
                              width: selected ? 6 : 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: BaseMediumSpacing.points),
                    option.amount,
                    option.detail,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
