import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseTextFieldWidget extends StatelessWidget {
  const BaseTextFieldWidget({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.validator,
    this.leadingIcon,
    this.trailing,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final IconData? leadingIcon;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: BaseTextWidget(label, role: BaseTextRole.labelSmall),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            initialValue: initialValue,
            enabled: enabled,
            readOnly: readOnly,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            validator: validator,
            style: theme.typography
                .style(BaseTextRole.paragraphMedium)
                .copyWith(
                  color: enabled
                      ? colors.contentPrimary
                      : colors.contentDisabled,
                ),
            cursorColor: colors.contentPrimary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: theme.typography
                  .style(BaseTextRole.paragraphMedium)
                  .copyWith(color: colors.contentSecondary),
              helperText: helperText,
              errorText: errorText,
              prefixIcon: leadingIcon == null
                  ? null
                  : Icon(leadingIcon, color: colors.contentSecondary),
              suffixIcon: trailing,
              filled: true,
              fillColor: enabled
                  ? colors.backgroundSecondary
                  : colors.backgroundDisabled,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: const OutlineInputBorder(
                borderRadius: BaseLargeRadius.border,
                borderSide: BorderSide.none,
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: BaseLargeRadius.border,
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BaseLargeRadius.border,
                borderSide: BorderSide(color: colors.borderSelected, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BaseLargeRadius.border,
                borderSide: BorderSide(color: colors.negative, width: 2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BaseLargeRadius.border,
                borderSide: BorderSide(color: colors.negative, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
