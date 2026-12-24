import 'package:flutter/material.dart';

import '../theme/exports.dart';

@immutable
sealed class BaseReviewAction {
  const BaseReviewAction();
}

final class BaseReviewEdit extends BaseReviewAction {
  const BaseReviewEdit(this.onEdit);
  final VoidCallback onEdit;
}

final class BaseReviewToggle extends BaseReviewAction {
  const BaseReviewToggle(this.value, this.onChanged, {this.padding});
  final EdgeInsetsGeometry? padding;
  final bool value;
  final ValueChanged<bool> onChanged;
}

final class BaseReviewRowWidget extends StatelessWidget {
  const BaseReviewRowWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.action,
    required this.leading,
  });
  final Widget title, detail, leading;
  final BaseReviewAction action;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final active = switch (action) {
      BaseReviewToggle(:final value) => value,
      BaseReviewEdit() => null,
    };
    final onTap = switch (action) {
      BaseReviewToggle(:final value, :final onChanged) => () => onChanged(
        !value,
      ),
      BaseReviewEdit(:final onEdit) => onEdit,
    };
    final control = active == null
        ? Icon(Icons.edit_outlined, size: 18, color: colors.contentPrimary)
        : ExcludeFocus(
            child: Switch.adaptive(
              padding: (action as BaseReviewToggle).padding,
              value: active,
              activeTrackColor: colors.contentPrimary,
              inactiveTrackColor: colors.backgroundTertiary,
              inactiveThumbColor:
                  colors.backgroundPrimary.computeLuminance() < .5
                  ? colors.contentPrimary
                  : colors.backgroundPrimary,
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              activeThumbColor: colors.contentInverse,
              onChanged: (action as BaseReviewToggle).onChanged,
            ),
          );
    return MergeSemantics(
      child: Semantics(
        toggled: active,
        button: active == null,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.backgroundTertiary),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, space) {
                final stacked =
                    MediaQuery.textScalerOf(context).scale(16) * 14 >
                    space.maxWidth;
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: stacked ? 10 : 0),
                  child: Row(
                    children: [
                      leading,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            title,
                            detail,
                            if (stacked)
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: control,
                              ),
                          ],
                        ),
                      ),
                      if (!stacked) control,
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
