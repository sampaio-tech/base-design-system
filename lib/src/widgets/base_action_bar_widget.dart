import 'package:flutter/material.dart';
import '../theme/exports.dart';

final class BaseActionBarWidget extends StatelessWidget {
  const BaseActionBarWidget({
    super.key,
    required this.children,
    this.alignActions = true,
  });
  final List<Widget> children;
  final bool alignActions;
  @override
  Widget build(BuildContext context) {
    final row = Row(children: children);
    if (!alignActions) return row;
    final direction = Directionality.of(context) == TextDirection.ltr
        ? 1.0
        : -1.0;
    final color = BaseThemeWidget.of(context).colors.contentPrimary;
    return Theme(
      data: Theme.of(context).copyWith(
        actionIconTheme: ActionIconThemeData(
          backButtonIconBuilder: (context) => Transform.translate(
            offset: Offset(-13 * direction, 0),
            child: Icon(Icons.arrow_back, color: color, size: 24),
          ),
          closeButtonIconBuilder: (context) => Transform.translate(
            offset: Offset(13 * direction, 0),
            child: Icon(Icons.close, color: color, size: 24),
          ),
        ),
      ),
      child: row,
    );
  }
}
