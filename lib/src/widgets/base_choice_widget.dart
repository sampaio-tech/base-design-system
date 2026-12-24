import 'base_selection_motion_widget.dart';
import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseChoiceTileWidget extends StatelessWidget {
  const BaseChoiceTileWidget({
    super.key,
    this.multiple = false,
    required this.title,
    required this.leading,
    required this.selected,
    required this.onTap,
    this.detail,
  });
  final Widget title;
  final Widget leading;
  final Widget? detail;
  final bool selected, multiple;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final radius = BorderRadius.circular(14);
    return Semantics(
      enabled: onTap != null,
      container: true,
      selected: multiple ? null : selected,
      checked: selected,
      inMutuallyExclusiveGroup: !multiple,
      child: Material(
        animateColor: true,
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BaseMotion.short.duration,
        color: selected ? colors.backgroundPrimary : colors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(width: 2, color: colors.contentPrimary)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, ?detail],
                  ),
                ),
                const SizedBox(width: 12),
                BaseChoiceMarkWidget(selected: selected, multiple: multiple),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
sealed class BaseChoice<T extends Object> {
  const BaseChoice({
    required this.value,
    required this.label,
    required this.leading,
  });
  final T value;
  final Widget label, leading;
}

final class BaseIconChoice<T extends Object> extends BaseChoice<T> {
  const BaseIconChoice({
    required super.value,
    required super.label,
    required super.leading,
  });
}

final class BaseChoiceGridWidget<T extends Object> extends StatelessWidget {
  const BaseChoiceGridWidget({
    super.key,
    required this.choices,
    required this.selected,

    required this.onChange,
    required this.multiple,
  });
  final List<BaseChoice<T>> choices;
  final Set<T> selected;
  final ValueChanged<T> onChange;
  final bool multiple;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      children: [
        for (int row = 0; row * 2 < choices.length; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (final index in [row * 2, row * 2 + 1]) ...[
                  if (index.isOdd) const SizedBox(width: 12),
                  if (index >= choices.length)
                    const Spacer()
                  else
                    Expanded(
                      child: Semantics(
                        container: true,
                        selected: multiple
                            ? null
                            : selected.contains(choices[index].value),
                        checked: selected.contains(choices[index].value),
                        inMutuallyExclusiveGroup: !multiple,
                        child: Material(
                          animateColor: true,
                          animationDuration:
                              MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : BaseMotion.short.duration,
                          color: selected.contains(choices[index].value)
                              ? colors.backgroundPrimary
                              : colors.backgroundSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: selected.contains(choices[index].value)
                                ? BorderSide(
                                    width: 2,
                                    color: colors.contentPrimary,
                                  )
                                : BorderSide.none,
                          ),
                          child: InkWell(
                            onTap: () => onChange(choices[index].value),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                14,
                                20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: choices[index].leading,
                                        ),
                                      ),
                                      BaseChoiceMarkWidget(
                                        selected: selected.contains(
                                          choices[index].value,
                                        ),
                                        multiple: multiple,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  choices[index].label,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

final class BaseChoiceMarkWidget extends StatelessWidget {
  const BaseChoiceMarkWidget({
    super.key,
    required this.selected,
    required this.multiple,
  });
  final bool selected, multiple;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : BaseMotion.short.duration,
      curve: Curves.easeOut,
      width: 21,
      height: 21,
      decoration: BoxDecoration(
        shape: multiple ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: multiple ? BorderRadius.circular(4) : null,
        color: multiple && selected ? colors.contentPrimary : null,
        border: Border.all(
          width: selected && !multiple ? 6 : 2,
          color: selected ? colors.contentPrimary : colors.contentSecondary,
        ),
      ),
      child: multiple
          ? BaseSelectionMotionWidget(
              selected: selected,
              child: Icon(Icons.check, size: 14, color: colors.contentInverse),
            )
          : null,
    );
  }
}
