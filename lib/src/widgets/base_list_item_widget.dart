import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseListItemWidget extends StatelessWidget {
  const BaseListItemWidget({
    super.key,
    required this.title,
    this.titleRole = BaseTextRole.labelMedium,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onPressed,
    this.showDivider = false,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String title;
  final BaseTextRole titleRole;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final bool showDivider;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: padding,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 280 ||
                        MediaQuery.textScalerOf(context).scale(16) > 26;
                    final titleContent = Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseTextWidget(title, role: titleRole),
                        if (subtitle != null)
                          BaseTextWidget(
                            subtitle!,
                            role: BaseTextRole.paragraphSmall,
                            tone: BaseTextTone.secondary,
                          ),
                      ],
                    );
                    if (compact && trailing != null) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (leading != null) ...[
                                leading!,
                                const SizedBox(width: 12),
                              ],
                              Expanded(child: titleContent),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: trailing!,
                          ),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: 12),
                        ],
                        Expanded(child: titleContent),
                        if (trailing != null) ...[
                          const SizedBox(width: 12),
                          trailing!,
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: colors.borderOpaque),
      ],
    );
  }
}
