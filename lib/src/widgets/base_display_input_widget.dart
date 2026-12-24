import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseDisplayInputWidget extends StatelessWidget {
  const BaseDisplayInputWidget({
    super.key,
    this.controller,
    this.autofocus = false,
    this.focusNode,
    this.style,
    this.hint,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.errorText,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final bool autofocus, enabled;
  final TextStyle? style;
  final String? hint, errorText;
  final ValueChanged<String>? onSubmitted, onChanged;
  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    final border = UnderlineInputBorder(
      borderSide: BorderSide(color: colors.contentPrimary, width: 2),
    );
    return TextField(
      controller: controller,
      autofocus: autofocus,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: keyboardType,
      style:
          style ??
          theme.typography
              .style(BaseTextRole.display)
              .copyWith(fontSize: 38, color: colors.contentPrimary),
      cursorColor: colors.accent,
      cursorHeight: 36,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.only(top: 5, bottom: 11),
        hintText: hint,
        errorText: errorText,
        enabledBorder: border,
        focusedBorder: border,
      ),
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
    );
  }
}
