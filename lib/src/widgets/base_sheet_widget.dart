import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_icon_widget.dart';
import 'base_button_widget.dart';
import 'base_section_header_widget.dart';

final class BaseSheetWidget extends StatelessWidget {
  const BaseSheetWidget({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.child,
    this.actions = const [],
  });
  final String title;
  final String closeLabel;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Material(
      color: colors.backgroundPrimary,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(BaseSheetRadius.points),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BaseSectionHeaderWidget(
                  title: title,
                  trailing: BaseButtonWidget.assetIcon(
                    icon: BaseIconData.delete,
                    semanticLabel: closeLabel,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(child: SingleChildScrollView(child: child)),
                for (final action in actions) ...[
                  const SizedBox(height: 8),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
