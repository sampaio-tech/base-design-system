import 'base_selection_motion_widget.dart';
import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_icon_widget.dart';
import 'base_text_widget.dart';

@immutable
sealed class BaseSelectionKind {
  const BaseSelectionKind();
  static const checkbox = BaseCheckboxSelectionKind();
  static const radio = BaseRadioSelectionKind();
  static const toggle = BaseToggleSelectionKind();
}

final class BaseCheckboxSelectionKind extends BaseSelectionKind {
  const BaseCheckboxSelectionKind();
}

final class BaseRadioSelectionKind extends BaseSelectionKind {
  const BaseRadioSelectionKind();
}

final class BaseToggleSelectionKind extends BaseSelectionKind {
  const BaseToggleSelectionKind();
}

final class BaseSelectionWidget extends StatelessWidget {
  const BaseSelectionWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.kind = BaseSelectionKind.checkbox,
    this.subtitle,
    this.leading,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final BaseSelectionKind kind;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final enabled = onChanged != null;
    final fill = value ? colors.backgroundInverse : colors.backgroundSecondary;
    final icon = value ? colors.contentInverse : colors.contentSecondary;
    return Semantics(
      checked: kind == BaseSelectionKind.toggle ? null : value,
      toggled: kind == BaseSelectionKind.toggle ? value : null,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? () => onChanged!(!value) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseTextWidget(
                          label,
                          role: BaseTextRole.labelMedium,
                          tone: enabled
                              ? BaseTextTone.primary
                              : BaseTextTone.disabled,
                        ),
                        if (subtitle != null)
                          BaseTextWidget(
                            subtitle!,
                            role: BaseTextRole.paragraphSmall,
                            tone: BaseTextTone.secondary,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (kind == BaseSelectionKind.toggle)
                    SizedBox(
                      width: 48,
                      height: 28,
                      child: AnimatedContainer(
                        duration: !enabled
                            ? Duration.zero
                            : MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : BaseMotion.short.duration,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: enabled ? fill : colors.backgroundDisabled,
                          borderRadius: BaseRoundRadius.border,
                          border: Border.all(color: colors.contentSecondary),
                        ),
                        alignment: value
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: SizedBox.square(
                          dimension: 20,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: value
                                  ? colors.contentInverse
                                  : colors.contentPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    AnimatedContainer(
                      duration: !enabled
                          ? Duration.zero
                          : MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : BaseMotion.short.duration,
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: enabled ? fill : colors.backgroundDisabled,
                        shape: kind == BaseSelectionKind.radio
                            ? BoxShape.circle
                            : BoxShape.rectangle,
                        borderRadius: kind == BaseSelectionKind.checkbox
                            ? BorderRadius.circular(4)
                            : null,
                        border: Border.all(
                          color: value
                              ? colors.borderSelected
                              : colors.contentSecondary,
                          width: 1.5,
                        ),
                      ),
                      child: BaseSelectionMotionWidget(
                        selected: value,
                        enabled: enabled,
                        child: Center(
                          child: kind == BaseSelectionKind.radio
                              ? SizedBox.square(
                                  dimension: 10,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: icon,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                              : BaseIconWidget(
                                  BaseIconData.check,
                                  size: 18,
                                  color: icon,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
