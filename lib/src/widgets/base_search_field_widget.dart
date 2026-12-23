import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_icon_widget.dart';

final class BaseSearchFieldWidget extends StatelessWidget {
  const BaseSearchFieldWidget({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) => TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: theme.typography
            .style(BaseTextRole.paragraphMedium)
            .copyWith(color: colors.contentPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: theme.typography
              .style(BaseTextRole.paragraphMedium)
              .copyWith(color: colors.contentSecondary),
          prefixIcon: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: BaseIconWidget(
              BaseIconData.search,
              color: colors.contentSecondary,
            ),
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: clearLabel,
                  icon: const BaseIconWidget(BaseIconData.delete),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
          filled: true,
          fillColor: colors.backgroundSecondary,
          border: const OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BaseRoundRadius.border,
          ),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BaseRoundRadius.border,
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.borderSelected, width: 2),
            borderRadius: BaseRoundRadius.border,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 12,
          ),
        ),
      ),
    );
  }
}
