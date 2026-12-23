import 'package:flutter/material.dart';
import '../theme/exports.dart';

final class BaseActionDockWidget extends StatelessWidget {
  const BaseActionDockWidget({
    super.key,
    required this.actions,
    this.showDivider = true,
  });
  final List<Widget> actions;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundPrimary,
        border: showDivider
            ? Border(top: BorderSide(color: colors.borderOpaque))
            : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(BaseSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < actions.length; index++) ...[
                if (index > 0) const SizedBox(height: 8),
                actions[index],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
